local profiles = require("games.linden.vehicles.power.profiles")
local Ignition = {}

-- A bicycle has no engine to start.
function Ignition.has(car)
    return profiles[car.kind or 1].kind ~= "pedal"
end

-- The engine starts as somebody takes the wheel. Only the driver turns the key after that.
function Ignition.toggle(world, player)
    local car = world.vehicles and world.vehicles.list[player.state.car]
    if not car or car.driver ~= player.id or not Ignition.has(car) then return false end
    car.off = not car.off
    return true
end

return Ignition
