-- Towed cars stand locked in a yard until the police releases them: in Klint behind the fence of Hookline Recovery, in
-- Lindenholm on the strip beside the dealer. They wait there without an officer and after a restart. Private cars never come
-- here, they have a yard and a fee of their own in games.linden.ownership.impound.
local Fleet = require("games.linden.admin.fleet")
local Reach = require("games.linden.garage.reach")
local Shift = require("games.linden.jobs.shift")
local Sites = require("games.linden.klint.motors.sites")
local Tuning = require("games.linden.vehicles.tuning")
local Impound = {}
Impound.__index = Impound

local function klint()
    local site = Sites[2]
    local yard = {name = site.name, bays = {}}
    -- The fence on the other side belongs to the private cars.
    for i = 0, 5 do
        local x, z = Sites.point(site, -31, -10.9 - 3.95 * i)
        yard.bays[i + 1] = {x = x, z = z, yaw = site.yaw + math.pi / 2}
    end
    return yard
end

local function lindenholm()
    local yard = {name = "Hof am Autohaus", bays = {}}
    for i = 0, 4 do yard.bays[i + 1] = {x = 277.6, z = -18.4 + 3.4 * i, yaw = math.pi / 2} end
    return yard
end

Impound.yards = {lindenholm(), klint()}

function Impound.yard(z)
    return Impound.yards[z > 10000 and 2 or 1]
end

-- Whether a car stands in a bay. A client sees no more of a towed car than that and its lock.
function Impound.parked(car)
    if not car.locked or car.plate then return false end
    for _, bay in ipairs(Impound.yard(car.z).bays) do
        if (car.x - bay.x)^2 + (car.z - bay.z)^2 < 1 then return true end
    end
    return false
end

-- A parked car returns to its yard if the bay still holds the same model. A rented one or one of a job is built again.
local function restore(world, row)
    local fleet, id, kind = world.vehicles, tonumber(row[1]), tonumber(row[2])
    local pose = {x = tonumber(row[4]), z = tonumber(row[5]), yaw = tonumber(row[6])}
    local car = fleet.list[id]
    if row[9] == "" then
        if not car or car.temporary or car.kind ~= kind then return end
        car.x, car.z, car.yaw, car.y = pose.x, pose.z, pose.yaw, world:height(pose.x, pose.z)
    else
        if car or not Fleet.extra(id) or Fleet.kind(id) ~= kind then return end
        car = Fleet.add(fleet, id, pose)
        car.job = row[11] ~= "0" and world.jobs.list[tonumber(row[11])] and tonumber(row[11]) or nil
        if Tuning.decode(car.spec, row[3]) then Tuning.apply(car, row[3]) end
        fleet.changed = true
    end
    car.locked = true
    car.impound = {yard = row[7], officer = row[8], role = row[9], owner = row[10], at = tonumber(row[12])}
end

function Impound.new(sim, database)
    for _, row in ipairs(database and database:read([[SELECT car, kind, code, x, z, yaw, yard, officer, role, owner, job,
        extract(epoch FROM at) FROM towed_cars ORDER BY car]]) or {}) do restore(sim.world, row) end
    return setmetatable({sim = sim, database = database}, Impound)
end

-- The closest car that this officer can have towed, or a reason why not.
function Impound:choose(player)
    if not Shift.may(player, "tow") then return nil, "rights" end
    local car = not player.state.car and Reach.list(self.sim.world, player)[1]
    if not car then return nil, "far" end
    if car.impound then return car end
    if car.riders and next(car.riders) then return nil, "occupied" end
    if not Reach.still(car) then return nil, "moving" end
    local litters = self.sim.world.litters
    if litters and litters:of(car) then return nil, "litter" end
    return car
end

local function move(world, car, pose)
    car.x, car.y, car.z, car.yaw = pose.x, pose.y, pose.z, pose.yaw
    car.speed, car.vx, car.vz, car.turn, car.steer = 0, nil, nil, nil, 0
    world.vehicles.loose[car] = nil
end

-- Who a temporary car goes back to. Parked cars belong to nobody.
local function owner(car)
    if car.job then return "job", car.taker end
    return car.temporary and "rent" or "", car.keeper
end

local function keep(self, car)
    if not self.database then return end
    local held = car.impound
    self.database:write([[INSERT INTO towed_cars (car, kind, code, x, z, yaw, yard, officer, role, owner, job, at)
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, to_timestamp($12)) ON CONFLICT (car) DO UPDATE SET
        kind = excluded.kind, code = excluded.code, x = excluded.x, z = excluded.z, yaw = excluded.yaw, yard = excluded.yard,
        officer = excluded.officer, role = excluded.role, owner = excluded.owner, job = excluded.job, at = excluded.at]],
        car.id, car.kind, car.code, ("%.3f"):format(car.x), ("%.3f"):format(car.z), ("%.4f"):format(car.yaw), held.yard,
        held.officer, held.role, held.owner, car.job or 0, ("%.0f"):format(held.at))
end

function Impound:tow(car, officer)
    local world, yard = self.sim.world, Impound.yard(car.z)
    for _, bay in ipairs(yard.bays) do
        local pose = Fleet.clear(world, car.kind, bay)
        if pose then
            move(world, car, pose)
            local role, person = owner(car)
            car.locked = true
            car.impound = {at = clock.unix(), officer = officer, yard = yard.name, role = role, owner = person and person.number or ""}
            keep(self, car)
            return yard
        end
    end
end

-- A temporary car whose owner is away leaves the yard for good. The tenant or the job gets another one.
function Impound:free(car)
    car.impound, car.locked = nil, false
    if self.database then self.database:write("DELETE FROM towed_cars WHERE car = $1", car.id) end
    if not car.temporary or car.keeper or car.taker then return end
    self.sim.world.vehicles:clear(car)
    Fleet.remove(self.sim.world.vehicles, car)
    self.sim.world.vehicles.changed = true
end

-- Whoever leaves the game leaves a towed car in the yard. Returns whether it stays.
function Impound.detach(car)
    if not car.impound then return false end
    car.keeper, car.taker, car.holder = nil, nil, nil
    return true
end

-- The owner is back. Their car is still in the yard and still counts as theirs.
function Impound:join(player)
    for _, car in pairs(self.sim.world.vehicles.list) do
        local held = car.impound
        if held and held.owner == player.number and car.temporary and not car.keeper and not car.taker then
            if held.role == "job" then
                if not player.jobCar and Shift.drives(car, player) then player.jobCar, car.taker = car, player end
            elseif not player.rental and player.economy.lease and player.economy.lease.kind == car.kind then
                player.rental, car.keeper = car, player
            end
        end
    end
end

return Impound
