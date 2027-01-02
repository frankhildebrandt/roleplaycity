-- The private car behind the door of a rented garage. While the door is down the car waits like in any other place, so it
-- also survives a restart there. It comes back the moment the door goes up. A car whose people lost the key to the garage
-- goes to the closest car park of Berth for free.
local Boxes = require("games.linden.tenancy.boxes")
local Fleet = require("games.linden.admin.fleet")
local Leases = require("games.linden.klint.homes.leases")
local Lots = require("games.linden.berth.lots")
local Ownership = require("games.linden.ownership.service")
local Register = require("games.linden.ownership.register")
local Road = require("games.linden.ownership.road")
local Roster = require("games.linden.jobs.roster")
local Shelter = {}
-- Where each car stood when the door went down. Nobody needs this after a restart.
local poses = setmetatable({}, {__mode = "k"})

local function witnessed(world, unit)
    for _, player in pairs(world.players) do
        if (player.state.floor or 0) == 0 and Boxes.holds(unit, player.x, player.z) then return true end
    end
    return false
end

-- The door went down. Nobody sees the car leave the road, and with somebody inside it stays where it is.
function Shelter.close(exchange, unit)
    local world, list = exchange.sim.world, {}
    for car, deed in pairs(world.deeds.road) do
        if Boxes.holds(unit, car.x, car.z) and car.speed == 0 then list[#list + 1] = deed end
    end
    local seen = witnessed(world, unit)
    for _, deed in ipairs(list) do
        local car = deed.car
        poses[deed] = {x = car.x, z = car.z, yaw = car.yaw}
        if seen then world.deeds:move(deed, unit.id) else Road.store(world, deed, unit.id) end
        Ownership.share(exchange, deed)
    end
end

-- The place of a car in the garage: where it stood, or the middle after a restart.
local function room(world, unit, deed)
    local pose = poses[deed]
    pose = pose and Boxes.holds(unit, pose.x, pose.z) and Fleet.clear(world, deed.kind, pose)
        or Fleet.clear(world, deed.kind, unit.bay)
    local id = pose and Fleet.available(world.vehicles, nil, deed.kind)
    return id and {id = id, pose = pose}
end

-- The door went up, and everything behind it stands there again. If there is not enough room, whoever opened the door gets
-- their own car, and the others wait for the next time.
function Shelter.open(exchange, unit, player)
    local world, figure, list = exchange.sim.world, Roster.figure(player), {}
    for _, deed in pairs(world.deeds.plates) do
        if deed.garage == unit.id and not deed.car then list[#list + 1] = deed end
    end
    table.sort(list, function(a, b)
        local mine = Register.opens(a, figure)
        if mine ~= Register.opens(b, figure) then return mine end
        return a.plate < b.plate
    end)
    for _, deed in ipairs(list) do
        local found = room(world, unit, deed)
        if found then
            Road.bring(world, deed, found)
            Ownership.share(exchange, deed)
        elseif Register.opens(deed, figure) then
            exchange.send(player.id, "cars stuck " .. deed.plate)
        end
    end
end

-- Whether anybody can open both the garage and the car.
local function reachable(lease, deed)
    if not lease then return false end
    if Leases.holds(lease, deed.owner) then return true end
    for figure in pairs(deed.keys) do if Leases.holds(lease, figure) then return true end end
    return false
end

local function closest(unit)
    local best, distance
    for _, lot in ipairs(Lots) do
        local d = (lot.x - unit.x)^2 + (lot.z - unit.z)^2
        if not best or d < distance then best, distance = lot, d end
    end
    return best
end

-- Whoever was inside may have left the game behind the door. Their cars then leave the road like all others.
local function tidy(exchange)
    local world = exchange.sim.world
    Boxes.each(function(unit)
        local lease = world.leases.units[unit.id]
        if lease and lease.locked and not witnessed(world, unit) then Shelter.close(exchange, unit) end
    end)
end

-- One look at every car covers the end of a contract, keys taken back, a sold car and the time the server was away. A car
-- on the road stays there and only gets another place to return to.
function Shelter.update(exchange)
    local world = exchange.sim.world
    tidy(exchange)
    for _, deed in pairs(world.deeds.plates) do
        local unit = Boxes.byId[deed.garage]
        if unit and not reachable(world.leases.units[unit.id], deed) then
            world.deeds:move(deed, closest(unit).id)
            Ownership.share(exchange, deed, not deed.car and "moved")
        end
    end
end

return Shelter
