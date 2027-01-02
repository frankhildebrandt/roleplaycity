local Dance = require("games.linden.gestures.dance")
local Emotes = require("games.linden.character.animation.emotes")

-- A choreography is a list of {id, loops}. As text it reads "20x2.22x1.25x1", which fits into a request and into a file
-- on the computer of its owner.
local Choreo = {most = 16, loops = 8}

-- Links connect the steps by themselves and the pole needs its own place, so neither can be a step.
function Choreo.allowed(id)
    local move = Dance.is(id) and Emotes[id]
    return move and not move.once and not move.pole or false
end

function Choreo.read(code)
    local steps = {}
    for part in (code .. "."):gmatch("([^.]*)%.") do
        local id, loops = part:match("^([1-9]%d?%d?%d?)x([1-9])$")
        id, loops = tonumber(id), tonumber(loops)
        if not id or loops > Choreo.loops or not Choreo.allowed(id) or #steps == Choreo.most then return end
        steps[#steps + 1] = {id = id, loops = loops}
    end
    return steps
end

function Choreo.write(steps)
    local parts = {}
    for i, step in ipairs(steps) do parts[i] = step.id .. "x" .. step.loops end
    return table.concat(parts, ".")
end

-- The labels of the steps, for menus.
function Choreo.describe(steps)
    local names = {}
    for i, step in ipairs(steps) do
        names[i] = Emotes[step.id].label .. (step.loops > 1 and " ×" .. step.loops or "")
    end
    return table.concat(names, ", ")
end

-- Ready to dance and an example of what goes well together.
Choreo.samples = {
    {label = "Partykeller", code = "13x2.26x2.27x1.28x1"},
    {label = "Ballabend", code = "19x1.17x2.18x1.17x2"},
    {label = "Hinterhof", code = "20x2.21x1.22x2.20x1.21x1"},
    {label = "Nachtschicht", code = "24x4.23x4.25x1.24x2.25x2"},
    {label = "Zugabe", code = "14x2.15x1.16x2.14x1.15x1"},
    {label = "Auf der Box", code = "29x2.30x2.31x1.29x1.30x1"},
}
for _, sample in ipairs(Choreo.samples) do assert(Choreo.read(sample.code), sample.label) end

return Choreo
