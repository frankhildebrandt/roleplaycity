local Chassis = require("games.linden.vehicles.chassis")
local Route = require("games.linden.klint.expressway.route")
local Zones = require("games.linden.vehicles.damage.zones")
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
    if car.tumbling then return end
    local spec = car.spec or Chassis
    for side = -1, spec.cycle and -1 or 1, 2 do
        for axle = -1, 1, 2 do
            local u, v = side*spec.track, axle*spec.axle
            local wheel = Chassis.wheel(car, u, v)
            if not wheel or wheel.contact then
                local h = Chassis.tread(car, wheel)
                local x, y, z = Chassis.mount(car, pitch, roll, u-0.085, h, v)
                renderer:contact(x, y, z, Chassis.mount(car, pitch, roll, u+0.085, h, v))
            end
        end
    end
end

-- Moist air shows the light of each lamp until the road or a wall ends it.
local function cones(renderer, car, lamps, range, power)
    local dx, dz = -math.sin(lamps.yaw), -math.cos(lamps.yaw)
    for _, side in ipairs(lamps.sides) do
        local x, y, z = Chassis.mount(car, lamps.pitch, lamps.roll, side*lamps.x, lamps.y, lamps.z)
        renderer:beam(x, y, z, dx, math.sin(lamps.pitch)-0.035, dz, range, 0.965, 0xffedcd, 0.8 * power, 0)
    end
end

-- A dented front costs the left lamp first and dims the other one when it is crushed.
local function condition(car)
    local dent = Zones.read(car.dents or 0, Zones.front)
    if dent < 4 then return {-1, 1}, 1 end
    return {1}, dent >= 10 and 0.4 or 1
end

-- The metres to the first wall. Look above the road, so a rise does not count as one.
local function clearance(world, car, lamps, range)
    local x, z = Chassis.point(car, 0, lamps.z - range)
    local level = Route.layer(car.x, car.y, car.z)
    local y = level ~= 0 and Route.deck(x, z, level) or Route.surface(world, car, x, z)
    local from = {}
    from.x, from.y, from.z = Chassis.mount(car, lamps.pitch, lamps.roll, 0, lamps.y + 0.06, lamps.z)
    return range * world:trace(from, {x = x, y = y + 1.12, z = z}, 0.1)
end

-- Both headlights of a car count as one lamp with two beams and share a shadow. The lamp of a cycle turns with its
-- handlebar.
function Lights.road(renderer, world, car)
    local power = world.environment and world.environment.lamps or 0
    if power <= 0 then return end
    local spec, ride = car.spec or Chassis, car.tumbling and car or car.suspension
    local sides, bright = condition(car)
    if spec.cycle then sides, bright = {-1}, 0.6 end
    local lamps = {sides = sides, x = spec.lightX, y = spec.lightY, z = spec.lightZ,
                   yaw = spec.cycle and car.yaw - (car.steer or 0) or car.yaw,
                   pitch = ride and ride.pitch or 0, roll = ride and ride.roll or 0}
    local range = spec.cycle and 24 or 46
    local stop = clearance(world, car, lamps, range)
    power = power * bright
    cones(renderer, car, lamps, math.min(stop, 13 + math.max(car.speed, 0)*0.3), power)
    local both = #sides == 2
    local x, y, z = Chassis.mount(car, lamps.pitch, lamps.roll, both and 0 or sides[1]*lamps.x, lamps.y, lamps.z)
    local level = math.cos(lamps.pitch)
    renderer:spotLight(x, y, z, -math.sin(lamps.yaw)*level, math.sin(lamps.pitch), -math.cos(lamps.yaw)*level,
                       range, 0.62, 0xffedcd, 22*power, {lift = -0.012, twin = both and lamps.x or 0, stop = stop})
end

-- Burning nitrous oxide throws its blue light on the road behind the car.
function Lights.flame(renderer, car)
    local spec = car.spec or Chassis
    local x, y, z = Chassis.mount(car, 0, 0, 0, 0.3, spec.halfLength + 0.45)
    renderer:movingLight(x, y, z, 4.5, 0x5a9cff, 3 + 0.8 * math.sin(clock.now() * 90))
end

return Lights
