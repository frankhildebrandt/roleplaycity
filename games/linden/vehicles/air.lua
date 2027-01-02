local Cells = require("games.linden.environment.cells")
local Wind = require("games.linden.environment.wind")
local abs, min, sqrt, cos, sin = math.abs, math.min, math.sqrt, math.cos, math.sin
local Air = {}

-- Effective drag areas in square metres, indexed by the stable chassis IDs.
local area = {0.66, 0.63, 0.55, 0.69, 0.83, 1.02, 0.91, 4.65, 5.15, 0.59, 0.70, 0.48, 0.58, 0.55, 0.53, 0.62, 3.05, 0.64, 0.58, 0.72}

-- An open roof catches the wind.
function Air.area(car)
    return area[car.kind or 1] + (car.roof or 0) * 0.09
end

-- Use the same gusts and direction as the tree canopy. Return signed forces in newtons.
function Air.forces(car, climate, front)
    local breeze = 0
    if climate and climate.weather then
        breeze = 18 * Wind.speed(car.x, car.z, climate.seconds or 0, Cells.at(climate, car.x, car.z))
    end
    local c, s = cos(car.yaw), sin(car.yaw)
    local head = car.speed - breeze * (0.96*s - 0.28*c)
    local cross = breeze * (-0.96*c - 0.28*s)
    local dynamic = 0.5 * 1.225 * sqrt(head*head + cross*cross)
    local body = car.spec
    local side = body.cycle and 0.75 or 1.27 * body.height * body.halfLength
    return -dynamic * head * (front or Air.area(car)), dynamic * cross * side
end

-- How far the wind pushes a cycle aside. Lateral tyre grip builds with slip, and a standing one never drifts away.
function Air.slip(car, dt, force, mass)
    local speed = abs(car.speed)
    local grip = min(1, speed / 6)
    local target = math.max(-1.3, min(1.3, force / mass)) * grip * 0.32
    car.slip = target + ((car.slip or 0) - target) * math.exp(-dt * 5)
    return car.slip * min(1, speed)
end

return Air
