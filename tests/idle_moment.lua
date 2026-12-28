local Acts = require("games.linden.character.animation.idle.acts")
local Rhythm = require("games.linden.character.animation.idle.rhythm")
local Styles = require("games.linden.character.animation.idle.styles")

-- Find an actor and a moment at which an act of a style is in full swing. The hand can be chosen as well.
return function(walk, name, hand)
    local style, act = Styles[walk], Acts[name]
    for id = 1, 200 do
        for step = 1, 40 do
            local time = step * 5
            local count, since = Rhythm.latest(id, 8, time, style.rest)
            local chosen = style.acts[1 + math.floor(Rhythm.noise(id, 9, count) * #style.acts)]
            local side = Rhythm.noise(id, 11, count) < 0.5 and "l" or "r"
            if chosen == name and side == (hand or side) then
                return id, time - since + (act.arm and 0.45 or 0.28) * act.length
            end
        end
    end
    error("No moment for " .. name)
end
