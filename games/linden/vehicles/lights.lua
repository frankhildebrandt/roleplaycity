local Chassis = require("games.linden.vehicles.chassis")
local Route = require("games.linden.klint.expressway.route")
local Zones = require("games.linden.vehicles.damage.zones")
local Lights = {}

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

-- The metres to the first wall ahead of a lamp or, with a negative range, behind it. Look above the road, so a rise does
-- not count as one.
local function clearance(world, car, lamps, range)
    local x, z = Chassis.point(car, 0, lamps.z - range)
    local level = Route.layer(car.x, car.y, car.z)
    local y = level ~= 0 and Route.deck(x, z, level) or Route.surface(world, car, x, z)
    local from = {}
    from.x, from.y, from.z = Chassis.mount(car, lamps.pitch, lamps.roll, 0, lamps.y + 0.06, lamps.z)
    return math.abs(range) * world:trace(from, {x = x, y = y + 1.12, z = z}, 0.1)
end

-- Two working lamps shine from the middle between them, a single one from its own place.
local function mount(car, lamps)
    local both = #lamps.sides == 2
    local x, y, z = Chassis.mount(car, lamps.pitch, lamps.roll, both and 0 or lamps.sides[1]*lamps.x, lamps.y, lamps.z)
    return x, y, z, both and lamps.x or 0
end

-- Both headlights of a car count as one lamp with two beams and share a shadow. The lamp of a cycle turns with its
-- handlebar.
local function ahead(renderer, world, car, spec, pitch, roll, power)
    local sides, bright = Zones.lamps(car.dents or 0, Zones.front)
    if spec.cycle then sides, bright = {-1}, 0.6 end
    local lamps = {sides = sides, x = spec.lightX, y = spec.lightY, z = spec.lightZ, pitch = pitch, roll = roll,
                   yaw = spec.cycle and car.yaw - (car.steer or 0) or car.yaw}
    local range = spec.cycle and 24 or 46
    local stop = clearance(world, car, lamps, range)
    power = power * bright
    cones(renderer, car, lamps, math.min(stop, 13 + math.max(car.speed, 0)*0.3), power)
    local x, y, z, twin = mount(car, lamps)
    local level = math.cos(pitch)
    renderer:spotLight(x, y, z, -math.sin(lamps.yaw)*level, math.sin(pitch), -math.cos(lamps.yaw)*level,
                       range, 0.62, 0xffedcd, 22*power, {lift = -0.012, twin = twin, stop = stop})
end

-- Tail lamps throw a small red glow on the road and on the nose of the next car. Braking makes it stronger. It leaves
-- the shadows to the headlights.
local function behind(renderer, world, car, spec, pitch, roll, power)
    local sides, bright = Zones.lamps(car.dents or 0, Zones.rear)
    if spec.cycle then sides, bright = {-1}, 0.6 end
    local lamps = {sides = sides, x = spec.tailX, y = spec.tailY, z = spec.tailZ, pitch = pitch, roll = roll}
    local x, y, z, twin = mount(car, lamps)
    local down = pitch + 0.8
    local level = math.cos(down)
    renderer:spotLight(x, y, z, math.sin(car.yaw)*level, -math.sin(down), math.cos(car.yaw)*level, 5.5, 1.7, 0xff1a0c,
                       (car.braking and 4 or 1.1) * bright * power,
                       {twin = twin, stop = clearance(world, car, lamps, -5.5), faint = true})
end

-- By day neither lamp reaches the road visibly.
function Lights.road(renderer, world, car)
    local power = world.environment and world.environment.lamps or 0
    if power <= 0 then return end
    local spec, ride = car.spec or Chassis, car.tumbling and car or car.suspension
    local pitch, roll = ride and ride.pitch or 0, ride and ride.roll or 0
    ahead(renderer, world, car, spec, pitch, roll, power)
    behind(renderer, world, car, spec, pitch, roll, power)
end

-- Burning nitrous oxide throws its blue light on the road behind the car.
function Lights.flame(renderer, car)
    local spec = car.spec or Chassis
    local x, y, z = Chassis.mount(car, 0, 0, 0, 0.3, spec.halfLength + 0.45)
    renderer:movingLight(x, y, z, 4.5, 0x5a9cff, 3 + 0.8 * math.sin(clock.now() * 90))
end

return Lights
