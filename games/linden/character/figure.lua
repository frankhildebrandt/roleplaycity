local Figure = {
    fields = {"fullness", "belly", "hipWidth", "glutes", "thighSize", "armSize", "thighGap", "calfSize"},
    steps = 9, neutral = 5,
}

local function positive(step)
    return math.max(0, ((step or Figure.neutral) - Figure.neutral) / (Figure.steps - Figure.neutral))
end

-- Extra half-widths in metres at the waist and thigh. Keep the hands off the sides when walking.
function Figure.waist(look)
    return 0.075 * positive(look.fullness) + 0.032 * positive(look.hipWidth) + 0.011 * positive(look.belly)
end

-- Extra forward reach at the widest point of the abdomen, in metres (see FigureShape).
function Figure.belly(look)
    return 0.102 * positive(look.fullness) + 0.075 * positive(look.belly)
end

function Figure.track(look)
    return 0.029 * positive(look.fullness) + 0.019 * positive(look.thighSize) + 0.006 * positive(look.hipWidth)
end

-- The extra shoulder roll is in radians. Seated wrists come to rest above the thighs.
function Figure.clearance(look)
    local reach = 0.082 * positive(look.fullness) + 0.044 * positive(look.hipWidth) + 0.012 * positive(look.thighSize)
    return math.max(reach, Figure.waist(look)) * 1.94 + 0.045 * positive(look.armSize)
end

-- How much of the collarbones shows, from zero on an average body to seven on a slight one. Body fat counts twice.
function Figure.lean(look)
    local neutral = Figure.neutral
    local spare = 3 * neutral - (look.build or neutral) - 2 * (look.fullness or neutral)
    return math.max(0, math.min(7, spare))
end

return Figure
