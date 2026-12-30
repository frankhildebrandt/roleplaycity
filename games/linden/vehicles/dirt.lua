local Cells = require("games.linden.environment.cells")
local Underfoot = require("games.linden.island.underfoot")
local shelter = require("games.linden.vehicles.shelter")
-- The server keeps one number per vehicle, from 0 for clean to 1. A car wash only has to set it to zero.
local Dirt = {stubborn = 0.35, washing = 600}
local stride = 5

-- Metres on dry and on wet ground after which a clean vehicle is dirty all over.
local loose, road = {dry = 3000, wet = 1500}, {dry = 40000, wet = 8000}
local soft = {sand = true, earth = true, lawn = true, gravel = true}

local function weather(world, car)
    local climate = world.environment
    return climate and climate.weather and Cells.at(climate, car.x, car.z)
end

local function reach(world, car)
    local here = weather(world, car)
    local wet = here and here[4] or 0
    local ground = Underfoot.soft(car.x, car.z, car.y) or Underfoot.surface(car.x, car.z, wet)
    local kind = soft[ground] and loose or road
    return kind.dry + (kind.wet - kind.dry) * wet
end

-- Collect dirt with the way, whatever the length of a step.
function Dirt.drive(world, car, metres)
    car.way = (car.way or 0) + metres
    if car.way < stride then return end
    car.dirt = math.min(1, car.dirt + car.way / reach(world, car))
    car.way = 0
end

-- Strong rain takes the loose part off every vehicle in the open. The rest sticks until somebody washes it.
function Dirt.rinse(world, seconds)
    for _, car in pairs(world.vehicles.list) do
        if car.dirt > Dirt.stubborn then
            local here = weather(world, car)
            local rain = here and math.max(0, here[2] - 0.4) / 0.6 or 0
            if rain > 0 and not shelter(world, car) then
                car.dirt = math.max(Dirt.stubborn, car.dirt - rain * seconds / Dirt.washing)
            end
        end
    end
end

return Dirt
