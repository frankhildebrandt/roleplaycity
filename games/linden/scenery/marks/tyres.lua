local Chassis = require("games.linden.vehicles.chassis")
local Slide = require("games.linden.vehicles.slide")
local slope = require("games.linden.vehicles.slope")
local Underfoot = require("games.linden.island.underfoot")
local exposure = require("games.linden.island.exposure")
local Kinds = require("games.linden.scenery.marks.kinds")
local soft = {sand = {strength = 0.9, life = 110}, earth = {strength = 0.6, life = 90}, lawn = {strength = 0.45, life = 40},
              snow = {strength = 1, life = 240}}
local abs, atan2, max, min, sqrt = math.abs, math.atan2, math.max, math.min, math.sqrt
local locked = 6.4   -- deceleration in m/s² at which tyres leave rubber, the same as in sound/cars.lua

-- Tyres leave rubber when they slide, spin or lock. Speeds arrive in steps, so compare them over a tenth of a second.
local function skids(track, car, time)
    local dt, speed = time - track.time, abs(car.speed)
    if dt >= 0.12 then
        track.skid = dt < 0.3 and abs(track.speed) - speed > dt * locked and not car.spec.crank
        track.speed, track.time = speed, time
    end
    return speed > 1 and (track.skid or Slide.amount(car) > 0.25)
end

-- What the wheel leaves here, or nothing on a hard road.
local function stuff(mark, skid, moisture, snow)
    local ground, above = Underfoot.soft(mark.x, mark.z, mark.y)
    if snow and Underfoot.snowy(mark.x, mark.z, mark.y) then ground, above = "snow", 9 end
    local kind = soft[ground]
    if kind then
        mark.matter, mark.strength, mark.life = Kinds.matter.dent, kind.strength, kind.life
        mark.above, mark.exposure = above, above < 1.2 and exposure(mark.x, mark.z) or 0
        return true
    end
    mark.matter, mark.strength, mark.life = Kinds.matter.rubber, 0.85, 160
    return skid and moisture < 0.5
end

local function roll(track, side, renderer, car, x, y, z, skid, moisture, snow)
    local last = track[side]
    if not last then
        track[side] = {x = x, y = y, z = z}
        return
    end
    local dx, dy, dz = x - last.x, y - last.y, z - last.z
    local way = sqrt(dx*dx + dz*dz)
    if way < max(0.5, min(2.5, abs(car.speed) * 0.07)) then return end
    track[side] = {x = x, y = y, z = z}
    if way > 6 then return end
    local mark = {x = (x + last.x) / 2, y = (y + last.y) / 2, z = (z + last.z) / 2, yaw = atan2(-dx, -dz), rise = dy / way,
                  length = way, width = car.spec.radius * (car.spec.cycle and 0.16 or 0.6), shape = Kinds.shape.tyre}
    if stuff(mark, skid, moisture, snow) then renderer:mark(mark) end
end

-- The rear wheels run over the marks of the front ones, so they alone draw the track. Fast cars draw longer pieces.
return function(track, renderer, fleet, car, moisture, snow, time)
    local spec, pitch, bank = car.spec or Chassis, slope(fleet, car)
    local skid = skids(track, car, time)
    for side = spec.cycle and 1 or -1, 1, 2 do
        local x, y, z = Chassis.hub(car, pitch, bank, spec.cycle and 0 or side * spec.track, spec.axle)
        roll(track, side, renderer, car, x, y - spec.radius, z, skid, moisture, snow)
    end
end
