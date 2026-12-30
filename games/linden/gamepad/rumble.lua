local Slide = require("games.linden.vehicles.slide")
local Rumble = {}
local max, min = math.max, math.min
local track = {time = 0}

-- What the hands feel: sliding tyres, the push of the nitrous oxide, and every blow the body takes.
local function strength(car, dt)
    local speed = math.abs(car.speed)
    local lost = track.car == car and max(0, track.speed - speed) or 0
    local hurt = track.car == car and max(0, car.damage - track.damage) or 0
    if lost > max(1.5, 24 * dt) or hurt > 0.004 then track.blow = min(1, 0.45 + lost / 12 + 5 * hurt) end
    track.car, track.speed, track.damage = car, speed, car.damage
    track.blow = max(0, (track.blow or 0) - 2.8 * dt)
    local slide = car.tumbling and 0 or Slide.amount(car)
    return max(track.blow, 0.28 * slide, car.burning and 0.2 or 0), max(0.7 * track.blow, 0.4 * slide, car.burning and 0.35 or 0)
end

-- Tell the pad at most every twentieth of a second. It stops by itself if nothing follows.
function Rumble.feel(pad, car, dt)
    if not car then
        if track.car then pad.rumble(0, 0, 0) end
        track.car, track.blow = nil, nil
        return
    end
    local low, high = strength(car, dt)
    track.time = track.time + dt
    if track.time < 0.05 then return end
    track.time = 0
    if low + high > 0.02 or track.loud then pad.rumble(low, high, 140) end
    track.loud = low + high > 0.02
end

return Rumble
