local Chassis = require("games.linden.vehicles.chassis")
local Shift = require("games.linden.jobs.shift")
local Locks = {}
local reach = 5

-- A private car opens with its own key, which `player.keys` lists by the plate. A rented car has one key, a car of a pool
-- opens for the whole shift. Any other belongs to whoever drove it last.
function Locks.holds(car, player)
    if car.plate then return player.keys ~= nil and player.keys[car.plate] == true end
    if car.job or car.station then return Shift.drives(car, player) end
    return (car.keeper or car.holder) == player
end

-- Open the car a player leaves behind for good, so that nobody can keep several from the others.
function Locks.drop(player)
    local car = player.keyed
    if car and car.holder == player then car.holder, car.locked = nil, car.impound ~= nil end
    player.keyed = nil
end

-- Taking the wheel passes the key on, except that of a private car.
function Locks.take(car, player)
    if player.keyed ~= car then Locks.drop(player) end
    if car.plate then return end
    car.holder, player.keyed = player, car
end

-- The own seat comes first, then the closest car whose key the player holds.
local function choose(fleet, player)
    if player.state.car then
        local car = fleet.list[player.state.car]
        return car and car.driver == player.id and car
    end
    local nearest, best = nil, math.huge
    for _, car in pairs(fleet.list) do
        local distance = math.sqrt((car.x - player.x)^2 + (car.z - player.z)^2) - (car.spec or Chassis).halfLength
        if distance < math.min(best, reach) and math.abs(fleet.world:height(player.x, player.z) - car.y) < 3
            and Locks.holds(car, player) then nearest, best = car, distance end
    end
    return nearest
end

-- A locked car lets its people out but nobody in.
function Locks.toggle(world, player)
    local car = world.vehicles and choose(world.vehicles, player)
    if not car or car.impound then return false end
    car.locked = not car.locked
    return true
end

return Locks
