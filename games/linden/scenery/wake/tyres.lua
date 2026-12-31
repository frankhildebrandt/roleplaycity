local Slide = require("games.linden.vehicles.slide")
local slope = require("games.linden.vehicles.slope")
local Underfoot = require("games.linden.island.underfoot")
local groundedHub = require("games.linden.scenery.wake.hub")
local Kinds = require("games.linden.scenery.wake.kinds")
local puff = require("games.linden.scenery.wake.puff")
local max, min, random = math.max, math.min, math.random

-- Rubber burns into white smoke while the rear wheels slide or spin on dry, hard ground. It hangs over the road.
return function(track, renderer, fleet, car, moisture, lamps, dt)
    local slide = Slide.amount(car)
    if slide < 0.3 or moisture > 0.35 then
        track.heat = max(0, (track.heat or 0) - dt)
        return
    end
    track.heat = min(1, (track.heat or 0) + 3 * dt * slide)
    track.smoke = (track.smoke or 0) + dt
    if track.smoke < 0.055 then return end
    track.smoke = 0
    local spec, pitch, bank = car.spec, slope(fleet, car)
    local vx, vz = car.vx or 0, car.vz or 0
    for side = -1, 1, 2 do
        local x, y, z = groundedHub(car, pitch, bank, side * spec.track, spec.axle)
        if x and not Underfoot.soft(x, z, y) then
            puff(renderer, Kinds.smoke, {
                x = x, y = y - 0.6 * spec.radius, z = z, dx = 0.3 * vx + random() - 0.5, dy = 0.4 + 0.5 * random(),
                dz = 0.3 * vz + random() - 0.5,
            }, slide * track.heat, 0.7 + 0.5 * slide, lamps)
        end
    end
end
