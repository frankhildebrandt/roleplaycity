-- The cars of the jobs. The server team sets which models a job has and on which bays they appear. Whoever takes a car
-- brings it back to a bay, and everybody of the job with the right may drive it.
local Fleet = require("games.linden.admin.fleet")
local Impound = require("games.linden.police.impound")
local Shift = require("games.linden.jobs.shift")
local Pool = {reach = 40, most = 100}
Pool.__index = Pool

function Pool.new(world, jobs)
    return setmetatable({world = world, jobs = jobs, cars = {}, places = {}, serial = 0}, Pool)
end

function Pool:load(database)
    for _, row in ipairs(database:read("SELECT job, kind, lowest FROM job_cars")) do
        table.insert(self.cars, {job = tonumber(row[1]), kind = tonumber(row[2]), lowest = tonumber(row[3])})
    end
    for _, row in ipairs(database:read("SELECT id, job, x, z, yaw, name FROM job_bays ORDER BY id")) do
        local id = tonumber(row[1])
        self.serial = math.max(self.serial, id)
        table.insert(self.places, {id = id, job = tonumber(row[2]), x = tonumber(row[3]), z = tonumber(row[4]),
                                   yaw = tonumber(row[5]), name = row[6]})
    end
end

local function of(list, job)
    local found = {}
    for _, item in ipairs(list) do if item.job == job.id then found[#found + 1] = item end end
    return found
end

function Pool:models(job)
    local list = of(self.cars, job)
    table.sort(list, function(a, b) return a.kind < b.kind end)
    return list
end

function Pool:bays(job) return of(self.places, job) end

function Pool:model(job, kind)
    for _, car in ipairs(self.cars) do if car.job == job.id and car.kind == kind then return car end end
end

function Pool:keep(car)
    if not self:model({id = car.job}, car.kind) then table.insert(self.cars, car) end
    self.jobs:write([[INSERT INTO job_cars (job, kind, lowest) VALUES ($1, $2, $3)
        ON CONFLICT (job, kind) DO UPDATE SET lowest = excluded.lowest]], car.job, car.kind, car.lowest)
end

local function drop(list, item)
    for i, other in ipairs(list) do if other == item then return table.remove(list, i) end end
end

function Pool:cut(car)
    drop(self.cars, car)
    self.jobs:write("DELETE FROM job_cars WHERE job = $1 AND kind = $2", car.job, car.kind)
end

function Pool:open(job, spot)
    self.serial = self.serial + 1
    local bay = {id = self.serial, job = job.id, x = spot.x, z = spot.z, yaw = spot.yaw, name = spot.name}
    table.insert(self.places, bay)
    self.jobs:write("INSERT INTO job_bays (id, job, x, z, yaw, name) VALUES ($1, $2, $3, $4, $5, $6) ON CONFLICT DO NOTHING",
        bay.id, bay.job, bay.x, bay.z, bay.yaw, bay.name)
    return bay
end

function Pool:close(bay)
    drop(self.places, bay)
    self.jobs:write("DELETE FROM job_bays WHERE id = $1", bay.id)
end

-- Cars that asked for a deleted rank now ask for another one.
function Pool:pass(rank, heir)
    for _, car in ipairs(self.cars) do
        if car.lowest == rank then
            car.lowest = heir
            self:keep(car)
        end
    end
end

-- What belonged to a job that no longer exists. The database already removed it.
function Pool:purge(job)
    for _, list in ipairs({self.cars, self.places}) do
        for i = #list, 1, -1 do if list[i].job == job.id then table.remove(list, i) end end
    end
end

local function near(bay, spot)
    return (bay.x - spot.x)^2 + (bay.z - spot.z)^2 < Pool.reach^2
end

-- Whether a bay of the own job is close enough to take or return a car.
function Pool:at(player, spot)
    if (player.state.floor or 0) ~= 0 then return false end
    for _, bay in ipairs(self:bays(player.rank.job)) do if near(bay, spot or player) then return true end end
    return false
end

-- Put a car on the first free bay nearby. Returns a reason if that is not possible.
function Pool:take(player, kind)
    local rank = player.rank
    local model = rank and rank:may("cars") and self:model(rank.job, kind)
    if not model or not rank:reaches(model.lowest) then return "rights" end
    if player.jobCar then return "active" end
    if not self:at(player) then return "far" end
    local fleet = self.world.vehicles
    local id = Fleet.available(fleet, nil, kind)
    if not id then return "sold" end
    for _, bay in ipairs(self:bays(rank.job)) do
        if near(bay, player) and Fleet.clear(self.world, kind, bay) then
            local car = Fleet.add(fleet, id, bay)
            car.job, car.taker, player.jobCar, fleet.changed = rank.job.id, player, car, true
            return
        end
    end
    return "full"
end

local function remove(self, player)
    local car = player.jobCar
    player.jobCar = nil
    if Impound.detach(car) then return end
    self.world.vehicles:clear(car)
    Fleet.remove(self.world.vehicles, car)
    self.world.vehicles.changed = true
end

function Pool:back(player)
    local car = player.jobCar
    if not car then return "gone" end
    if car.driver or math.abs(car.speed) > 0 then return "park" end
    if not player.rank or not self:at(player, car) then return "far" end
    remove(self, player)
end

-- Whoever leaves the game or the job hands the car to the colleague at the wheel. Otherwise it returns to the pool.
function Pool:leave(player)
    local car = player.jobCar
    if not car then return end
    local driver = car.driver ~= player.id and self.world.players[car.driver]
    if driver and not driver.jobCar and Shift.drives(car, driver) then
        player.jobCar, driver.jobCar, car.taker = nil, car, driver
    else remove(self, player) end
end

-- A member can drive a colleague's car while another car is checked out in their own name.
function Pool:check(player)
    if player.jobCar and not Shift.drives(player.jobCar, player) then self:leave(player) end
    local fleet = self.world.vehicles
    local car = player.state.car and fleet.list[player.state.car]
    if car and car.job and car.driver == player.id and not Shift.drives(car, player) then fleet:leave(player) end
end

return Pool
