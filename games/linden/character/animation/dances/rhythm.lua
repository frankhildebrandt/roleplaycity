local ease = require("games.linden.ease")
local Rhythm = {}
local cos, pi = math.cos, math.pi

-- Sway from 1 to -1 and back over a number of beats. A part that follows the body later takes a delay in beats.
function Rhythm.sway(beat, beats, late)
    return cos(2 * pi * (beat - (late or 0)) / beats)
end

-- Rise to 1 on every beat and fall to 0 between them. A higher power makes the accent shorter.
function Rhythm.hit(beat, late, power)
    return (0.5 + 0.5 * cos(2 * pi * (beat - (late or 0)))) ^ (power or 1)
end

-- The brows answer every second beat, so the face stays awake in a slow dance.
function Rhythm.awake(beat)
    return 0.06 * Rhythm.sway(beat, 2, 0.3)
end

-- Rise smoothly after one beat and fall again after another, in a loop of this length.
function Rhythm.between(beat, from, to, beats, rise)
    rise = rise or 0.5
    local t = (beat - from) % beats
    return ease(t / rise) * (1 - ease((t - (to - from)) / rise))
end

-- Swing like "sway", but stay longer at both ends.
function Rhythm.rock(beat, beats, late)
    return math.tanh(1.65 * Rhythm.sway(beat, beats, late)) / 0.929
end

-- A smooth loop through pairs of beat and value, for a part that follows neither the beat nor a plain swing. With a
-- gain the value goes on by this much in every round.
function Rhythm.curve(beats, points, gain)
    local count = #points / 2
    local function point(i)
        local round = math.floor((i - 1) / count)
        local k = 2 * (i - 1 - round * count) + 1
        return points[k] + round * beats, points[k + 1] + round * (gain or 0)
    end
    return function(beat)
        beat = (beat - points[1]) % beats + points[1]
        local i = count
        while i > 1 and points[2 * i - 1] > beat do i = i - 1 end
        local ta, a = point(i - 1)
        local tb, b = point(i)
        local tc, c = point(i + 1)
        local td, d = point(i + 2)
        local span = tc - tb
        local x = (beat - tb) / span
        local out, into = (c - a) / (tc - ta) * span, (d - b) / (td - tb) * span
        return b + x * (out + x * (3 * (c - b) - 2 * out - into + x * (2 * (b - c) + out + into)))
    end
end

return Rhythm
