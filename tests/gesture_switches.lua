local Emotes = require("games.linden.character.animation.emotes")
local Figure = require("tests.animation_figure")
local Ways = require("tests.arm_ways")

-- Every gesture meets the first one of each style, form and side. The everyday gestures and the links count as a style
-- of their own.
local function representatives()
    local list, known = {}, {}
    for id, gesture in ipairs(Emotes) do
        local style = gesture.style and gesture.style.label or gesture.once and "link" or "everyday"
        local key = ("%s %s %s"):format(style, gesture.form or "", gesture.side or "")
        if not known[key] then known[key], list[#list + 1] = true, id end
    end
    return list
end

local function check(figure, emote, seconds, label)
    local way = Ways.pace(Ways.begin(figure, emote), seconds)
    assert(way < 0.16, ("%s: an arm jumped by %.3f m"):format(label, way))
end

-- Another choice at any time continues from the pose it interrupts, even in quick succession. Either gesture interrupts
-- the other one once.
local function switch(body, first, second)
    local figure = Ways.begin(Figure.new(body):run(0.5), first):run(0.15 * (1 + (first + second) % 5))
    local label = ("%s and %s, body %d"):format(Emotes[first].label, Emotes[second].label, body)
    check(figure, second, 0.1, label)
    check(figure, first, 0.5, label)
end

local others = representatives()
for body = 1, 2 do
    for first in ipairs(Emotes) do
        for _, second in ipairs(others) do switch(body, first, second) end
    end
end
print(("PASS gesture switches | %d gestures against %d representatives"):format(#Emotes, #others))
