local Rhythm = {}
local bxor, rshift = bit.bxor, bit.rshift
local floor = math.floor

-- Scatter an actor, a channel and a count over 0..1. The same three always give the same share, on every computer.
function Rhythm.noise(id, channel, count)
    local n = bxor((id * 7919 + channel * 104729 + count * 1299709) % 2^31, 0x5bd1e995)
    for _ = 1, 2 do
        n = bxor(n, rshift(n, 15)) % 2^20 * 1274126177 % 2^31
    end
    return n / 2^31
end

-- Return the number of the latest event and the seconds since then. Events follow each other after 0.4 to 1.6
-- periods. They depend on the clock alone, so neither a late start nor the frame rate moves them.
function Rhythm.latest(id, channel, time, period)
    local place = time / period
    local count = floor(place)
    local start = count + 0.6 * Rhythm.noise(id, channel, count)
    if place < start then
        count = count - 1
        start = count + 0.6 * Rhythm.noise(id, channel, count)
    end
    return count, (place - start) * period
end

return Rhythm
