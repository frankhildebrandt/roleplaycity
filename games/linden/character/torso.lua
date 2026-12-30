local Figure = require("games.linden.character.figure")
local BodyHair = require("games.linden.character.body_hair")

-- Cups follow each side, so their neckline never ends. The third fold step is the natural one.
local Torso = {
    steps = 9, neutral = 4, contours = 5, folds = 5, natural = 3, cups = 1,
    sides = {"bustL", "bustR", "liftL", "liftR"},
}

-- Old integer selections stay at the same physical position between finer stops.
Torso.scale = {}
Torso.legacy = {chest = 7, bust = 7}

-- Every feature has a number of steps and a neutral one.
Torso.fields = {
    {"chest", Torso.steps, Torso.neutral}, {"bust", Torso.steps, Torso.neutral}, {"neckline", Torso.contours, 1},
}
for _, key in ipairs(Torso.sides) do Torso.fields[#Torso.fields + 1] = {key, 5, 3} end
Torso.fields[#Torso.fields + 1] = {"cleavage", Torso.folds, Torso.natural}

for _, field in ipairs(Torso.fields) do Torso.scale[field[1]] = 16 end

for _, key in ipairs(Figure.fields) do
    Torso.fields[#Torso.fields + 1] = {key, Figure.steps, Figure.neutral}
end

-- Apply the same body-space transformation to each newly built part, before animation.
function Torso.bind(targets, look)
    local chosen = {}
    for i, field in ipairs(Torso.fields) do
        local key, steps, neutral = unpack(field)
        local value = look[key] or neutral
        targets[key], chosen[i] = (value - neutral) / ((Torso.legacy[key] or steps) - neutral), value
    end
    targets.body, targets.fitKey = look.body, table.concat(chosen, ",")
    -- Hair needs the triangles of skin and cloth. Meshes that keep them are cached separately.
    targets.hairy = BodyHair.any(look)
    if targets.hairy then targets.fitKey = targets.fitKey .. ":hairy" end
end

function Torso.key(body, name, shape, targets)
    local key = table.concat({body, name, shape or "", targets.fitKey or "", targets.opening or ""}, ":")
    -- Skin and cloth below a harness are gathered to its shape.
    if targets.gathered then key = key .. ":harness" .. targets.gathered end
    return targets.picking and "studio:" .. key or key
end

return Torso
