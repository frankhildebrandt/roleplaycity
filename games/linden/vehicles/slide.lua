local Chassis = require("games.linden.vehicles.chassis")
local Dynamics = require("games.linden.vehicles.dynamics")
local abs, atan2, exp, max, min = math.abs, math.atan2, math.exp, math.max, math.min
local Slide = {}

-- How much the rear tyres slip, from 0 to 1, through a drift or because they turn faster than the road.
function Slide.amount(car)
    if not car.vx or not car.spec or car.spec.cycle or car.tumbling then return 0 end
    local ahead, aside = Dynamics.velocity(car)
    local tail = abs(aside + (car.turn or 0) * car.spec.axle)
    local pace = max(abs(ahead), tail)
    local drift = pace > 2.5 and (atan2(tail, abs(ahead) + 1) - 0.12) / 0.3 or 0
    return max(0, min(1, max(drift, ((car.spin or 0) - 1.5) / 5)))
end

-- Packets only tell where another car is and how fast it drives. Its slide shows in the places it passes.
function Slide.observe(car, dt)
    local last = car.passed
    if last and dt > 0 then
        local dx, dz = car.x - last.x, car.z - last.z
        if dx*dx + dz*dz < max(2, 130 * dt)^2 then
            local blend = 1 - exp(-14 * dt)
            car.vx = (car.vx or dx / dt) + (dx / dt - (car.vx or dx / dt)) * blend
            car.vz = (car.vz or dz / dt) + (dz / dt - (car.vz or dz / dt)) * blend
            car.turn = (car.turn or 0) + (Chassis.angle(car.yaw - last.yaw) / dt - (car.turn or 0)) * blend
        else
            Slide.forget(car)
        end
    end
    last = car.passed or {}
    last.x, last.z, last.yaw = car.x, car.z, car.yaw
    car.passed = last
end

function Slide.forget(car)
    car.vx, car.vz, car.turn, car.passed = nil, nil, nil, nil
end

return Slide
