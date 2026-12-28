local Figure = require("games.linden.character.figure")

-- Cups follow each side, so their neckline never ends. The third fold step is the natural one.
local Torso = {
    steps = 7, neutral = 4, contours = 5, folds = 5, natural = 3, cups = 1,
    sides = {"bustL", "bustR", "liftL", "liftR"},
}

-- Every feature has a number of steps and a neutral one.
Torso.fields = {
    {"chest", Torso.steps, Torso.neutral}, {"bust", Torso.steps, Torso.neutral}, {"neckline", Torso.contours, 1},
}
for _, key in ipairs(Torso.sides) do Torso.fields[#Torso.fields + 1] = {key, 5, 3} end
Torso.fields[#Torso.fields + 1] = {"cleavage", Torso.folds, Torso.natural}

for _, key in ipairs(Figure.fields) do
    Torso.fields[#Torso.fields + 1] = {key, Figure.steps, Figure.neutral}
end

-- Apply the same body-space transformation to each newly built part, before animation.
function Torso.bind(targets, look)
    local chosen = {}
    for i, field in ipairs(Torso.fields) do
        local key, steps, neutral = unpack(field)
        local value = look[key] or neutral
        targets[key], chosen[i] = (value - neutral) / (steps - neutral), value
    end
    targets.body, targets.fitKey = look.body, table.concat(chosen)
end

function Torso.key(body, name, shape, targets)
    local key = table.concat({body, name, shape or "", targets.fitKey or "", targets.opening or ""}, ":")
    return targets.picking and "studio:" .. key or key
end

return Torso
