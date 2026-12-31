local Chassis = require("games.linden.vehicles.chassis")
local slope = require("games.linden.vehicles.slope")
local Underfoot = require("games.linden.island.underfoot")
local Cells = require("games.linden.environment.cells")
local Winter = require("games.linden.environment.winter")
local Decks = require("games.linden.klint.parking.decks")
local Ramp = require("games.linden.klint.kcpd.ramp")
local Rain = require("games.linden.scenery.rain")
local groundedHub = require("games.linden.scenery.wake.hub")
local Kinds = require("games.linden.scenery.wake.kinds")
local puff = require("games.linden.scenery.wake.puff")
local abs, max, min, random, sqrt = math.abs, math.max, math.min, math.random, math.sqrt

local function ramp(low, high, value)
    return max(0, min(1, (value - low) / (high - low)))
end

-- The basement ramp is open even below street level. Check stacked decks
-- before looking for a roof in the collision grid.
local function covered(world, x, y, z)
    if Ramp.entry(x, z) then return false end
    if Ramp.layer(x, y, z) then return true end
    local level = Decks.layer(x, y, z)
    if level and Decks.height(level + 1, x, z) then return true end
    return world and world.grid and Rain.surface(world, x, z) > y + 1.2
end

-- Each tyre samples the same wetness as the road. Loose snow takes over in winter.
local function stuff(world, x, y, z, speed, climate, shared)
    local snow = climate.snow or 0
    if snow > 0.2 then
        if covered(world, x, y, z) then return end
        return Kinds.snow, snow * ramp(4, 20, speed) * (Underfoot.snowy(x, z, y) and 1 or 0.35)
    end
    if snow > 0 and Winter.cold(climate) == 1 then return end
    local moisture = (shared or Cells.at(climate, x, z))[4] or 0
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

-- Spray keeps the contact point for the shader's puddle and shelter samples.
-- Dust and snow already rise a little behind the tyre.
return function(track, renderer, fleet, car, climate, shared, lamps, dt)
    local spec, speed = car.spec or Chassis, abs(car.speed)
    track.way = (track.way or 0) + speed * dt
    local gap = max(0.75, speed * 0.05)
    if speed < 2 or track.way < gap then return end
    track.way = track.way % gap
    local pitch, bank = slope(fleet, car)
    local ahead = car.speed < 0 and -1 or 1
    local dx, dz = -math.sin(car.yaw) * ahead, -math.cos(car.yaw) * ahead
    for side = spec.cycle and 1 or -1, 1, 2 do
        local x, y, z = groundedHub(car, pitch, bank, spec.cycle and 0 or side * spec.track, spec.axle * ahead)
        local kind, amount
        if x then
            y = y - spec.radius
            kind, amount = stuff(fleet.world, x, y, z, speed, climate, shared)
        end
        if kind and amount > 0.01 then
            local size = sqrt(spec.radius / 0.33) * (spec.cycle and 0.55 or 1) * (0.65 + 0.6 * amount)
            if kind ~= Kinds.spray then
                local back = spec.radius * 0.9
                x, y, z = x - dx * back, y + 0.16 * size, z - dz * back
            end
            local along = 0.35 * speed
            puff(renderer, kind, {
                x = x, y = y, z = z,
                dx = dx * along + (random() - 0.5) * 0.9, dy = 0.5 + 0.16 * speed * random(),
                dz = dz * along + (random() - 0.5) * 0.9,
            }, amount, size, lamps * (ahead > 0 and 1 or 0))
        end
    end
end
