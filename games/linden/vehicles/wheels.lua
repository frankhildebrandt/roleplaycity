local Chassis = require("games.linden.vehicles.chassis")
local quad = require("games.linden.vehicles.surfaces").quad
local sin, cos, pi = math.sin, math.cos, math.pi
local Wheels = {}

-- The outer face points along local +Z, so rolling never changes the axle's tilt.
function Wheels.build(g)
    local radius = Chassis.radius
    local profile = {
        {-0.104, 0.282}, {-0.072, radius, 0x303437}, {0.072, radius, 0x24282b},
        {0.104, 0.282, 0x343739}, {0.109, 0.217, 0x25282b}, {0.115, 0.204, 0xc3c5b9},
        {0.091, 0.187, 0x767d80},
    }
    local previous
    for i = 0, 20 do
        local angle = i*pi/10
        local row = {}
        for j, p in ipairs(profile) do
            row[j] = {p[2]*cos(angle), p[2]*sin(angle), p[1]}
            if previous and j > 1 then quad(g, previous[j-1], row[j-1], row[j], previous[j], p[3]) end
        end
        previous = row
    end
    g:tube(0,0,-0.104, 0,0,0.091, 0.282,0.187,20,0x353c3e)
    for i = 1, 6 do
        local a = i*pi/3
        g:box(0.125*cos(a), 0.125*sin(a), 0.1, 0.157, 0.043, 0.023, 0xd7d5c6, 0, 0, a + 0.17)
    end
    g:tube(0,0,0.092, 0,0,0.119, 0.078,0.062,12,0x9ca7a7)
    g:tube(0,0,0.119, 0,0,0.125, 0.039,0.039,10,0x283232)
    g:box(0, 0.025, 0.127, 0.026, 0.013, 0.005, 0xe7b164)
end

-- Distant wheels share a single draw with the body.
function Wheels.fixed(g, far, spec, tint)
    spec = spec or Chassis
    for side = -1, 1, 2 do
        for axle = -1, 1, 2 do
            local x, y, z = side*spec.track, spec.radius, axle*spec.axle
            local face = x + side*y*0.32
            g:tube(x-side*y*0.31,y,z, face,y,z, y,y,far and 6 or 10,0x272b2e)
            if not far then g:tube(face,y,z, face+side*0.012,y,z, y*0.61,y*0.58,10,tint or 0xb7bbb3) end
        end
    end
end

-- The inside wheel follows a tighter circle than the outside wheel.
function Wheels.draw(renderer, mesh, car, pitch, roll, custom)
    local spec, tangent = car.spec or Chassis, math.tan(car.steer)
    for side = -1, 1, 2 do
        local u = side*spec.track
        for axle = -1, 1, 2 do
            local steer = axle < 0 and math.atan(tangent / (1 - u*tangent/(2*spec.axle))) or 0
            local x, y, z = Chassis.hub(car, pitch, roll, u, axle*spec.axle)
            if custom then
                renderer:draw(mesh, x, y, z, Chassis.swing(car.yaw - steer, pitch, roll, car.wheel))
            else
                local tilt = roll*cos(steer) - pitch*sin(steer)
                renderer:draw(mesh, x, y, z, car.yaw + side*pi/2 - steer, -side*tilt, side*car.wheel)
            end
        end
    end
end

return Wheels
