local Chassis = require("games.linden.vehicles.chassis")
local Mounts = require("games.linden.vehicles.custom.mounts")
local Power = require("games.linden.vehicles.power")
local slope = require("games.linden.vehicles.slope")
local Kinds = require("games.linden.scenery.wake.kinds")
local puff = require("games.linden.scenery.wake.puff")
local abs, cos, max, min, random, sin = math.abs, math.cos, math.max, math.min, math.random, math.sin

local Exhaust = {}

-- Fumes only show in cool or damp air: at night, early in the morning, in winter, in fog and in rain.
function Exhaust.chill(climate)
    local weather, height = climate.weather, climate.sun and climate.sun[2] or 1
    return max(0, min(1, max(12 * (climate.snow or 0), (0.30 - height) * 3, (weather[3] - 0.2) * 1.6, weather[2] * 0.7)))
end

-- A combustion engine with a driver, fuel, the ignition on and no total damage.
function Exhaust.running(car)
    return Kinds[Power.spec(car).kind] and car.driver and not Power.silent(car) and car.damage ~= 1
end

-- Where the left pipe ends.
function Exhaust.mouth(car, pitch, bank)
    local spec, mount = car.spec or Chassis, Mounts[car.kind]
    if mount then return Chassis.mount(car, pitch, bank, -mount.pipe[1], mount.pipe[2], mount.ends + 0.03) end
    local back = spec.tailZ + 0.03
    return Chassis.mount(car, pitch, bank, spec.cycle and 0.14 or -0.55 * spec.halfWidth, 0.86 * spec.radius, back)
end

-- An engine that runs, with the wheels standing or nearly so. Driving thins the fumes until they are gone.
function Exhaust.puff(track, renderer, fleet, car, chill, lamps, dt)
    local kind, speed = Kinds[Power.spec(car).kind], abs(car.speed)
    if not Exhaust.running(car) or chill <= 0 or speed > 7 then return end
    track.breath = (track.breath or 0) + dt
    if track.breath < 0.13 then return end
    track.breath = 0
    local cycle = (car.spec or Chassis).cycle
    local x, y, z = Exhaust.mouth(car, slope(fleet, car))
    local push, aside = 0.8 + 1.5 * random(), 0.5 * (random() - 0.5)
    puff(renderer, kind, {
        x = x, y = y, z = z, dx = sin(car.yaw) * push + cos(car.yaw) * aside, dy = 0.2 * random(),
        dz = cos(car.yaw) * push - sin(car.yaw) * aside,
    }, chill * (1 - speed / 7), cycle and 0.7 or 1, 0.4 * lamps)
end

return Exhaust
