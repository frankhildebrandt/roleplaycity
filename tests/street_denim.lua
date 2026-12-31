local Fabrics = require("games.linden.character.fabrics")

local pockets = {suffix = "Pockets", color = 0xf6f3eb, finish = 0}
local belt = {suffix = "Belt", color = 0x24232b, finish = 44}
local boxers = {suffix = "Boxers", color = 0xfffcf6, finish = 45, pattern = "boxerPattern"}
local Denim = {
    [173] = {name = "streetShorts", dye = 3, legs = true, pockets},
    [174] = {name = "streetJeans", dye = 94},
    [175] = {name = "streetRipped", dye = 30, legs = true},
    [176] = {name = "streetLow", dye = 27, boxers, belt},
    [177] = {name = "streetMini", dye = 19, legs = true, belt},
    [198] = {name = "streetHide", dye = 23, finish = Fabrics.hide},
    [199] = {name = "streetHearts", dye = 22, pack = "street-hearts-", finish = 50},
}

-- Check the actual draw order, including the independent print on the exposed boxers.
-- The first part after all denim layers is the skin or hosiery for a cropped or torn leg.
function Denim.check(look, parts, first)
    local cut, base = Denim[look.bottom], parts[first]
    assert(base.kind == 15 and base.mesh and base.texture and not base.transparent)
    assert(base.color == Fabrics.palette[look.bottomColor] and base.variant == Fabrics.style(look.bottomPrint, cut.finish or 43))
    for i, layer in ipairs(cut) do
        local part = parts[first + i]
        assert(part.kind == 15 and part.mesh and part.mesh ~= base.mesh and not part.transparent)
        assert(part.texture == base.texture and part.color == layer.color)
        assert(part.variant == Fabrics.style(layer.pattern and look[layer.pattern] or 1, layer.finish))
    end
    return first + #cut + 1
end

return Denim
