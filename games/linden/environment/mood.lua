local moods = require("games.linden.environment.moods")
-- The light of this hour. It follows from the shared clock alone, so everybody sees the same evening.
local Mood = {}
local quarter, prime = 6 * 3600, 2147483647

-- A number from zero to one that only depends on its arguments. Whole numbers keep it equal on every machine.
local function chance(...)
    local state = 1
    for i = 1, select("#", ...) do
        state = (state * 31 + select(i, ...)) % prime
        for _ = 1, 3 do state = (state * 48271 + 11) % prime end
    end
    return state / prime
end

local function smooth(t)
    t = math.min(1, math.max(0, t))
    return t * t * (3 - 2 * t)
end

-- Blend two moods value by value. The stronger one gives its name.
local function mixed(a, b, share)
    if type(a) == "string" then return share < 0.5 and a or b end
    if type(a) == "number" then return a + (b - a) * share end
    local result = {}
    for key, value in pairs(a) do result[key] = mixed(value, b[key], share) end
    return result
end

-- All characters have their turn within as many days as there are, each time in another order.
local function drawn(hour, date)
    local round, order = math.floor(date / #moods), {}
    for i = 1, #moods do
        local j = 1 + math.floor(chance(hour, round, i) * i)
        order[i] = order[j]
        order[j] = i
    end
    return moods[order[date % #moods + 1]]
end

-- The mood around one of the four turning points of a day: a character with a trace of another one. Some evenings blaze,
-- others stay quiet.
local function turning(index)
    local hour, date = index % 4, math.floor(index / 4)
    local other = moods[1 + math.floor(chance(index, 1) * #moods)]
    local mood = mixed(drawn(hour, date), other, 0.4 * chance(index, 2))
    local power = 0.60 + 0.55 * chance(index, 3)
    for i = 1, 3 do mood.glow[i], mood.after[i] = mood.glow[i] * power, mood.after[i] * power end
    mood.veil = math.min(1, mood.veil * (0.6 + 0.7 * chance(index, 4)))
    return mood
end

-- Each mood holds for two hours before and after its turning point, so a sunset keeps its character.
function Mood.at(stamp)
    local index = math.floor(stamp / quarter)
    local hours = (stamp / quarter - index) * 6
    return mixed(turning(index), turning(index + 1), smooth((hours - 2) / 2))
end

-- The numbers for the renderer, see frame.glsl. Without a mood every day has the same plain light.
function Mood.numbers(climate)
    local mood = climate.mood
    if not mood then return end
    local glow, after = mood.glow, mood.after
    return {glow[1], glow[2], glow[3], mood.haze, after[1], after[2], after[3], mood.veil, mood.ripples}
end

return Mood
