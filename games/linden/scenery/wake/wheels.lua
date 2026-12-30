local Chassis = require("games.linden.vehicles.chassis")
local slope = require("games.linden.vehicles.slope")
local Underfoot = require("games.linden.island.underfoot")
local Kinds = require("games.linden.scenery.wake.kinds")
local puff = require("games.linden.scenery.wake.puff")
local abs, max, min, random, sqrt = math.abs, math.max, math.min, math.random, math.sqrt

local function ramp(low, high, value)
    return max(0, min(1, (value - low) / (high - low)))
end

-- What the wheel throws up here and how much of it. In winter it is loose snow, little of it on a road. A wet road sprays from walking pace on, loose ground has to be dry.
local function stuff(x, y, z, speed, moisture, snow)
    if snow > 0.2 then return Kinds.snow, snow * ramp(4, 20, speed) * (Underfoot.snowy(x, z, y) and 1 or 0.35) end
    local soft = Underfoot.soft(x, z, y)
    if not soft and moisture > 0.35 then
        return Kinds.spray, ramp(0.35, 0.8, moisture) * ramp(2.5, 20, speed)
    end
    if moisture > 0.3 or soft == "lawn" then return end
    local loose = soft or Underfoot.surface(x, z, moisture)
    if loose == "sand" or loose == "earth" or loose == "gravel" then
        return Kinds[loose], (1 - moisture / 0.3) * ramp(2, 13, speed)
    end
end

-- The rear wheels stand for all four. A cloud leaves the tyre low and is drawn along behind the car for a moment, so
-- the lamps at the tail light it at first.
return function(track, renderer, fleet, car, moisture, snow, lamps, dt)
    local spec, speed = car.spec or Chassis, abs(car.speed)
    track.way = (track.way or 0) + speed * dt
    local gap = max(0.75, speed * 0.05)
    if speed < 2 or track.way < gap then return end
    track.way = track.way % gap
    local pitch, bank = slope(fleet, car)
    local ahead = car.speed < 0 and -1 or 1
    local dx, dz = -math.sin(car.yaw) * ahead, -math.cos(car.yaw) * ahead
    for side = spec.cycle and 1 or -1, 1, 2 do
        local x, y, z = Chassis.hub(car, pitch, bank, spec.cycle and 0 or side * spec.track, spec.axle * ahead)
        y = y - spec.radius
        local kind, amount = stuff(x, y, z, speed, moisture, snow)
        if kind and amount > 0.01 then
            local size = sqrt(spec.radius / 0.33) * (spec.cycle and 0.55 or 1) * (0.65 + 0.6 * amount)
            local back, along = spec.radius * 0.9, 0.35 * speed
            puff(renderer, kind, {
                x = x - dx * back, y = y + 0.16 * size, z = z - dz * back,
                dx = dx * along + (random() - 0.5) * 0.9, dy = 0.5 + 0.16 * speed * random(),
                dz = dz * along + (random() - 0.5) * 0.9,
            }, amount, size, lamps * (ahead > 0 and 1 or 0))
        end
    end
end
