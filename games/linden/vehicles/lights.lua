local Chassis = require("games.linden.vehicles.chassis")
local Lights = {}

-- Only occupied cars light their lenses. A reversing car also shows two white lamps.
function Lights.build(g, reverse)
    for side = -1, 1, 2 do
        local x = side*0.612
        g:tube(x,0.636,-1.993, x,0.636,-1.998, 0.102,0.099,12,0x18fff0cd)
        g:box(x, 0.673, -2.0, 0.17, 0.012, 0.006, 0x01fffdf0)
        g:box(side*0.671, 0.702, 1.995, 0.222, 0.112, 0.009, 0x18d63729)
        g:box(side*0.671, 0.705, 2.003, 0.159, 0.024, 0.01, 0x18fe7451)
        if reverse then g:box(side*0.614, 0.606, 1.995, 0.1, 0.055, 0.01, 0x01fffbde) end
    end
end

-- Queue contact shadows before Renderer:begin consumes the next pass's lighting.
function Lights.contacts(renderer, car, pitch, roll)
    for side = -1, 1, 2 do
        for axle = -1, 1, 2 do
            local u, v = side*Chassis.track, axle*Chassis.axle
            local x, y, z = Chassis.mount(car, pitch, roll, u-0.085, 0, v)
            renderer:contact(x, y, z, Chassis.mount(car, pitch, roll, u+0.085, 0, v))
        end
    end
end

-- Moist air shows the light of each lamp until the road or a wall ends it.
local function cones(renderer, car, range, power)
    local dx, dz = -math.sin(car.yaw), -math.cos(car.yaw)
    for side = -1, 1, 2 do
        local x, z = Chassis.point(car, side * 0.612, -2)
        renderer:beam(x, car.y + 0.64, z, dx, -0.035, dz, range, 0.965, 0xffedcd, 0.8 * power, 0)
    end
end

-- Each pair shares one light. Keep it on this side of walls and let faster cars see farther.
function Lights.road(renderer, world, car)
    local power = world.environment and world.environment.lamps or 0
    if power <= 0 then return end
    local range = 6.2 + math.max(car.speed, 0)*0.18
    local x, z = Chassis.point(car, 0, -range)
    local from = {x = car.x, y = car.y+0.7, z = car.z}
    local to = {x = x, y = world:height(x, z)+1.12, z = z}
    local t = world:trace(from, to, 0.28)
    local y = from.y + t*(to.y-from.y)
    cones(renderer, car, t < 1 and range*t or 1.9*range, power)
    renderer:movingLight(car.x+t*(x-car.x), y, car.z+t*(z-car.z), range*t+0.2, 0xffedcd, 3.2*power)
end

return Lights
