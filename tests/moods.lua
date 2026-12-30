-- Every day has its own light: the same for everybody, without a jump, and never the same evening twice in a row.
local Environment = require("games.linden.environment")
local Mood = require("games.linden.environment.mood")
local moods = require("games.linden.environment.moods")
local day = 86400

local function distance(a, b)
    local most = 0
    a, b = Mood.numbers({mood = a}), Mood.numbers({mood = b})
    for i = 1, 9 do most = math.max(most, math.abs(a[i] - b[i])) end
    return most
end

-- Somebody who joins later sees the same light. The clock in the packet is all it takes.
local server = Environment.new()
local early = assert(Environment.decode(server:packet(), nil, 10))
server.origin = server.origin - 3000
local packet = server:packet()
local kept, late = assert(Environment.decode(packet, early, 3010)), assert(Environment.decode(packet, nil, 7))
assert(distance(kept:at(3015, {x = 0, z = 0}).mood, late:at(12, {x = 900, z = 50}).mood) == 0)

-- Two minutes are ten seconds of the usual day, and a change takes ten real minutes.
local last = Mood.at(0)
for stamp = 120, 12 * day, 120 do
    local mood = Mood.at(stamp)
    assert(distance(last, mood) < 0.03, "The light jumps at " .. stamp)
    assert(mood.haze >= -1 and mood.haze <= 1 and mood.veil >= 0 and mood.veil <= 1)
    last = mood
end

-- A sunset keeps its character, and within six days each one had its turn.
local least = 1
for round = 0, 9 do
    local seen, count = {}, 0
    for date = round * #moods, (round + 1) * #moods - 1 do
        local evening = Mood.at((date + 17 / 24) * day)
        assert(distance(evening, Mood.at((date + 19.5 / 24) * day)) < 1e-9, "The light changes during a sunset")
        least = math.min(least, distance(evening, Mood.at((date + 1 + 17 / 24) * day)))
        if not seen[evening.name] then seen[evening.name], count = true, count + 1 end
    end
    assert(count == #moods, "Some characters are missing")
end
print(("moods: neighbouring evenings differ by %.2f or more"):format(least))
assert(least > 0.05, "Two evenings in a row look alike")
