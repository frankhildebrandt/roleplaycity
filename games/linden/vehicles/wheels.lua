local Chassis = require("games.linden.vehicles.chassis")
local Custom = require("games.linden.vehicles.custom")
local atan, pi, tan = math.atan, math.pi, math.tan
local Wheels = {}
local lean = 1.05    -- angle of the calipers from the top towards the middle of the car

-- Distant wheels share a single draw with the body.
function Wheels.fixed(g, car, level, tint)
    local spec, rim = car.spec, Custom.rim(car.kind, car.fit.rim+1)
    for side = -1, 1, 2 do
        for axle = -1, 1, 2 do
            Custom.wheel(g, rim, spec.radius, level, tint, side, side*spec.track, spec.radius, axle*spec.axle)
        end
    end
end

-- Both sides share a mesh whose outer face points along local +X. The inside wheel follows a tighter circle than the
-- outside wheel. Calipers follow the steering but not the rolling.
function Wheels.draw(renderer, mesh, caliper, car, pitch, roll)
    local spec, tangent = car.spec, tan(car.steer)
    for side = -1, 1, 2 do
        local u, turned = side*spec.track, side < 0 and pi or 0
        for axle = -1, 1, 2 do
            local steer = axle < 0 and atan(tangent / (1 - u*tangent/(2*spec.axle))) or 0
            local x, y, z = Chassis.hub(car, pitch, roll, u, axle*spec.axle)
            local function place(shape, spin)
                renderer:draw(shape, x, y, z, Chassis.swing(car.yaw - steer + turned, side*pitch, side*roll, side*spin))
            end
            place(mesh, car.wheel)
            if caliper then place(caliper, -axle*lean) end
        end
    end
end

return Wheels
