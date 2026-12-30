-- The moon follows from the date: the same phase for everybody, lit from where the sun stands. The Milky Way needs a
-- dark place and a dark night.
local Calendar = require("games.linden.environment.calendar")
local Environment = require("games.linden.environment")
local Night = require("games.linden.environment.night")
local day = 86400

local function dot(a, b) return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] end

-- Phases of real nights, with the difference between the mean and the true month.
local function apart(a, b) return math.abs((a - b + 0.5) % 1 - 0.5) end
for _, known in ipairs({{947181600, 0, "6 January 2000"},
                        {1712599200, 0, "8 April 2024"},
                        {1741935600, 0.5, "14 March 2025"},
                        {1796778000, 0, "9 December 2026"},
                        {1798074000, 0.5, "24 December 2026"}}) do
    assert(apart(Calendar.phase(known[1]), known[2]) < 0.04, "Wrong phase on " .. known[3])
end

-- The lit share of the disc grows and shrinks once a month, and nothing in the sky jumps.
local last
for stamp = 0, 60 * day, 120 do
    local phase = Calendar.phase(stamp)
    local sun, moon = Calendar.sun(stamp), Calendar.moon(stamp, phase)
    assert(math.abs(dot(moon, moon) - 1) < 1e-6)
    assert(math.abs(dot(sun, moon) - math.cos(2 * math.pi * phase)) < 0.07, "The phase does not fit the place")
    assert(not last or dot(last, moon) > 0.99995, "The moon jumps")
    last = moon
end
local function height(hour, phase) return Calendar.moon(hour * 3600, phase)[2] end
assert(height(18, 0.25) > 0.75 and height(24, 0.25) < 0.15 and height(6, 0.25) < 0, "The first half moon sets at midnight")
assert(height(6, 0.75) > 0.75 and height(18, 0.75) < 0, "The last half moon rises at midnight")
local sun, moon = Calendar.sun(82800), Calendar.moon(82800, 0.5)
assert(dot(sun, moon) < -1 + 1e-6, "The full moon does not stand opposite the sun")

-- Somebody who joins later sees the same moon.
local server = Environment.new()
local early = assert(Environment.decode(server:packet(), nil, 10))
server.origin = server.origin - 3000
local packet = server:packet()
local kept, late = assert(Environment.decode(packet, early, 3010)), assert(Environment.decode(packet, nil, 7))
local one, two = kept:at(3015, {x = 0, z = 0}), late:at(12, {x = 0, z = 0})
assert(dot(one.moon, two.moon) > 1 - 1e-6 and math.abs(one.moonlight - two.moonlight) < 1e-6)

-- The light comes from the brighter one of the two, and the direction changes while the sun touches the horizon.
for _, phase in ipairs({0, 0.2, 0.5, 0.8}) do
    local before
    for hour = 0, 24, 1 / 60 do
        local now = Environment.preview(hour, 0, nil, phase)
        assert(now.light[2] >= 0.08 and now.moonlight >= 0 and now.moonlight <= 1)
        local along = before and dot(before.light, now.light)
            / math.sqrt(dot(before.light, before.light) * dot(now.light, now.light))
        if before and along < 0.99 then
            assert(math.abs(now.sun[2]) < 0.02, "The shadows turn at " .. hour)
        end
        before = now
    end
end
assert(Environment.preview(24, 0, nil, 0.5).moonlight == 1 and Environment.preview(24, 0, nil, 0).moonlight == 0)

local clear = {0.17, 0, 0.035, 0, 0}
local function milky(hour, phase, x, z, weather)
    return Night.milkyWay(Environment.preview(hour, 0, weather or clear, phase), x, z)
end
assert(milky(24, 0, -914, -4001) > 0.9 and milky(12, 0, -914, -4001) == 0 and milky(19, 0, -914, -4001) < 0.5)
assert(milky(24, 0.5, -914, -4001) < 0.1 and milky(24, 0, 0, 0) == 0 and milky(24, 0, 400, 12000) == 0)
assert(milky(24, 0, -914, -4001, {0.72, 0, 1, 0.64, 0}) == 0, "The Milky Way shines through fog")
local before = milky(24, 0, 0, 0)
for x = 0, 1500, 10 do
    local now = milky(24, 0, x, 0)
    assert(now >= before and now - before < 0.04, "The Milky Way appears at once")
    before = now
end
print("Phases of real nights, path of the moon and dark places passed")
