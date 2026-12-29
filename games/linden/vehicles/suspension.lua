local Chassis = require("games.linden.vehicles.chassis")
local Route = require("games.linden.klint.expressway.route")
local setup = require("games.linden.vehicles.suspension.setup")
local advance = require("games.linden.vehicles.suspension.dynamics")
local Suspension = {}

-- Keep the unsprung mass at each wheel. Preload holds the model's authored
-- ride height under its laden weight, without rescaling its springs with mass.
local function new(car, mass)
    local spec, wheels = car.spec or Chassis, {}
    local sides = spec.cycle and 0 or 1
    for side = -sides, sides, 2 do
        for front = 1, -1, -2 do
            wheels[#wheels+1] = {
                side = side, front = front, x = side*spec.track, z = -front*spec.axle,
                speed = 0, contact = true, load = mass*9.81/(spec.cycle and 2 or 4),
            }
        end
    end
    return {
        spec = spec, strut = setup[car.kind or 1], wheels = wheels, mass = mass,
        bodyMass = mass*0.88, wheelMass = mass*0.12/#wheels, preload = mass*0.88*9.81/#wheels,
        vertical = 0, noseSpeed = 0, bankSpeed = 0,
    }
end

-- Sample the actual contact patches once per movement. Substeps interpolate
-- the road, so a kerb does not become an instantaneous vertical velocity.
local function road(world, car, s, reset)
    local level, nose, bank = 0, 0, 0
    for _, w in ipairs(s.wheels) do
        local height = Route.surface(world, car, Chassis.point(car, w.x, w.z))
        w.start, w.ground = w.ground or height, height
        if reset then
            w.y = height
            level, nose, bank = level+height, nose+w.front*height, bank+w.side*height
        end
    end
    if reset then
        local n = #s.wheels
        s.y, s.nose, s.bank = level/n, nose/n, bank/n
    end
    s.x, s.z, s.yaw = car.x, car.z, car.yaw
end

-- Single-track vehicles bank into a turn. Keep crossfall separate from the
-- two struts, which have no lateral separation and therefore no roll moment.
local function lean(world, car, s, dt, sideways)
    local left = Route.surface(world, car, Chassis.point(car, -0.16, 0))
    local right = Route.surface(world, car, Chassis.point(car, 0.16, 0))
    local crossfall = math.max(-0.25, math.min(0.25, math.atan((right-left)/0.32)))
    local target = crossfall - 0.49*math.tanh(sideways*s.spec.axle/8)
    return target + ((s.roll or crossfall)-target)*math.exp(-dt*12)
end

-- Call once after movement, including braking to a stop. A snap to a distant
-- position reseats the suspension instead of applying the height as a bump.
function Suspension.step(world, car, dt, mass, acceleration, sideways)
    local s, spec = car.suspension, car.spec or Chassis
    dt = math.max(0, math.min(0.25, dt))
    local reset = not s or s.spec ~= spec or s.mass ~= mass
        or (s.x-car.x)^2+(s.z-car.z)^2 > math.max(2, 40*dt)^2
        or math.abs(Chassis.angle(car.yaw-s.yaw)) > 1
    if reset then
        s = new(car, mass)
        car.suspension = s
    elseif dt == 0 then return s end
    road(world, car, s, reset)
    advance(s, dt, acceleration or 0, sideways or 0)
    s.pitch = math.atan(s.nose/spec.axle)
    s.roll = spec.cycle and lean(world, car, s, dt, sideways or 0) or math.atan(s.bank/spec.track)
    return s
end

return Suspension
