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

-- Rise smoothly after one beat and fall again after another, in a loop of this length.
function Rhythm.between(beat, from, to, beats, rise)
    rise = rise or 0.5
    local t = (beat - from) % beats
    local function ease(x)
        x = math.max(0, math.min(1, x))
        return x * x * (3 - 2 * x)
    end
    return ease(t / rise) * (1 - ease((t - (to - from)) / rise))
end

-- Swing like "sway", but stay longer at both ends.
function Rhythm.rock(beat, beats, late)
    return math.tanh(1.65 * Rhythm.sway(beat, beats, late)) / 0.929
end

return Rhythm
