local Chassis = require("games.linden.vehicles.chassis")
local Route = require("games.linden.klint.expressway.route")
local Lights = {}

-- Only occupied cars light their lenses. A reversing car also shows two white lamps.
function Lights.build(g, reverse, spec)
    if spec and spec.cycle then return spec.lights(g) end
    if spec and spec ~= Chassis then
        for side = -1, 1, 2 do
            local x, y, z = side*spec.lightX, spec.lightY, spec.lightZ - 0.002
            g:box(x,y,z, 0.18,0.052,0.004,0x18fff2d6)
            g:box(x,y+0.014,z-0.003, 0.156,0.009,0.003,0x01fffdf0)
            x, y, z = side*spec.tailX, spec.tailY, spec.tailZ + 0.002
            g:box(x,y,z, 0.16,0.06,0.004,0x18ec3225)
            if reverse then g:box(x,y-0.017,z+0.003, 0.13,0.021,0.004,0x01fffbde) end
        end
        return
    end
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
    local spec = car.spec or Chassis
    for side = -1, spec.cycle and -1 or 1, 2 do
        for axle = -1, 1, 2 do
            local u, v = side*spec.track, axle*spec.axle
            local wheel = Chassis.wheel(car, u, v)
            if not wheel or wheel.contact then
                local h = wheel and wheel.travel or 0
                local x, y, z = Chassis.mount(car, pitch, roll, u-0.085, h, v)
                renderer:contact(x, y, z, Chassis.mount(car, pitch, roll, u+0.085, h, v))
            end
        end
    end
end

-- Moist air shows the light of each lamp until the road or a wall ends it.
local function cones(renderer, car, range, power)
    local dx, dz = -math.sin(car.yaw), -math.cos(car.yaw)
    local spec, ride = car.spec or Chassis, car.suspension
    local pitch, roll = ride and ride.pitch or 0, ride and ride.roll or 0
    for side = -1, spec.cycle and -1 or 1, 2 do
        local x, y, z = Chassis.mount(car, pitch, roll, side*spec.lightX, spec.lightY, spec.lightZ)
        renderer:beam(x, y, z, dx, math.sin(pitch)-0.035, dz, range, 0.965, 0xffedcd, 0.8 * power, 0)
    end
end

-- Each pair shares one light. Keep it on this side of walls and let faster cars see farther.
function Lights.road(renderer, world, car)
    local power = world.environment and world.environment.lamps or 0
    if power <= 0 then return end
    local spec = car.spec or Chassis
    if spec.cycle then power = power * 0.6 end
    local range = 6.2 + math.max(0, -spec.lightZ - 2) + math.max(car.speed, 0)*0.18
    local x, z = Chassis.point(car, 0, -range)
    local from = {x = car.x, y = Chassis.bodyY(car)+spec.lightY+0.06, z = car.z}
    local level = Route.layer(car.x, car.y, car.z)
    local y = level ~= 0 and Route.deck(x, z, level) or Route.surface(world, car, x, z)
    local to = {x = x, y = y+1.12, z = z}
    local t = world:trace(from, to, 0.28)
    y = from.y + t*(to.y-from.y)
    cones(renderer, car, t < 1 and range*t or 1.9*range, power)
    renderer:movingLight(car.x+t*(x-car.x), y, car.z+t*(z-car.z), range*t+0.2, 0xffedcd, 3.2*power)
end

return Lights
