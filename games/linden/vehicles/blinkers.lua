local Blinkers = {left = 1, right = 2, hazard = 3}
local beat = 0.7

-- Only the driver switches the indicators. The same choice again turns them off.
function Blinkers.toggle(world, player, choice)
    local car = world.vehicles and world.vehicles.list[player.state.car]
    if not car or car.driver ~= player.id or not car.spec.indicators then return end
    car.signal = car.signal ~= choice and choice or 0
end

-- The shared island clock gives the indicators of all vehicles the same beat for every player.
function Blinkers.lit(climate)
    return climate ~= nil and climate.seconds % beat < beat / 2
end

return Blinkers
