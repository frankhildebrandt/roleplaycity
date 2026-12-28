local Look = require("games.linden.character.look")
local Rhythm = require("games.linden.character.animation.idle.rhythm")
local Styles = require("games.linden.character.animation.idle.styles")
local Walks = require("games.linden.character.animation.walks")
local waist = require("games.linden.character.animation.idle.waist")

-- Events come irregularly, never overtake each other and leave time for the longest act.
local function rhythm()
    local sum = 0
    for id = 1, 128 do sum = sum + Rhythm.noise(id, 1, 7) end
    assert(math.abs(sum / 128 - 0.5) < 0.08, "Actors do not scatter")
    local last, before, shortest, longest = nil, 0, 99, 0
    for frame = 0, 60 * 600 do
        local count, since = Rhythm.latest(5, 8, frame / 60, 20)
        assert(since >= 0 and (not last or count == last or count == last + 1), "The rhythm lost an event")
        if last and count > last then shortest, longest = math.min(shortest, before), math.max(longest, before) end
        last, before = count, since
    end
    assert(shortest >= 8 and longest > 1.5 * shortest and longest <= 32, "Events follow a beat")
end

local function dressed(changes)
    local look = Look.neutral()
    for key, value in pairs(changes) do look[key] = value end
    return waist(look)
end

-- Hands leave more room for broad builds and jackets. Bulky clothes keep them away, unless something covers these.
local function clothes()
    for body = 1, 2 do
        local plain = dressed({body = body, build = 5})
        assert(dressed({body = body, build = 9}) > plain and dressed({body = body, build = 1}) < plain)
        assert(dressed({body = body, build = 5, jacket = 2}) > plain)
        assert(not dressed({body = body, costume = 5}) and not dressed({body = body, coat = 20}))
        assert(dressed({body = body, coat = 20, dress = 2}) and dressed({body = body, costume = 5, swim = 2}))
    end
end

assert(#Styles == #Walks, "A way of walking cannot wait")
rhythm()
clothes()
for _, part in ipairs({"styles", "contact", "fades", "volume"}) do require("tests.idle_" .. part) end
