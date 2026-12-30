local Materials = require("games.linden.character.materials")
local symbols = require("games.linden.symbols")

-- Every wearable thing in saving order: its cut first, then the choices fixed by its maker.
-- The position is part of the save format. Append kinds and fields, never move them.
local Kinds = {
    {"coat", "coatColor", "coatPrint"},
    {"jacket", "jacketColor", "jacketPrint"},
    {"top", "topColor", "topPrint", "topMotif"},
    {"outfit", "dye", "shirtColor", "shirtPrint", "shirtMotif"},
    {"vest", "vestColor", "vestPrint"},
    {"dress", "dressColor", "dressPrint", "dressGraphic"},
    {"costume", "costumeColor", "costumePrint"},
    {"swim", "swimColor", "swimPrint"},
    {"bottom", "bottomColor", "bottomPrint", "boxerPattern"},
    {"skirt", "skirtColor", "skirtPrint"},
    {"shorts", "shortsColor", "shortsPrint"},
    {"trousers", "pants", "trousersColor", "trousersPrint"},
    {"bra", "braColor", "braPrint"},
    {"briefs", "briefsColor", "briefsPrint"},
    {"lower", "lowerColor", "lowerPrint"},
    {"swimTop", "swimTopColor", "swimTopPrint"},
    {"swimBottom", "swimBottomColor", "swimBottomPrint"},
    {"stockings", "stockingsColor", "stockingsPrint", "stockingsWeave", "stockingsCuff"},
    {"socks", "socksColor", "socksPrint"},
    {"shoeCut", "shoeColor", "shoeAccent", "shoePattern"},
    {"shoes"},
    {"headwear", "hatColor"},
    {"hat"},
    {"mascotHead", "mascotColor"},
    {"eyewear", "frameColor"},
    {"glasses"},
    {"mask"},
    {"belt", "beltColor", "buckleColor"},
    {"armwear", "armColor", "armPrint"},
    {"gloves", "glovesColor", "glovesPrint"},
    {"neck"},
    {"wristL", twins = {"wristR"}},
    {"earL", twins = {"earR"}},
    {"ringL1", twins = {"ringL2", "ringL3", "ringL4", "ringL5", "ringR1", "ringR2", "ringR3", "ringR4", "ringR5"}},
    {"harness", "harnessColor", "harnessMetal", "harnessFinish"},
}

-- Most places are bare at 1. The first classic clothes put their bare choice last.
local empty = {outfit = 8, trousers = 8, lower = 5, shoes = 4, socks = 4, mascotHead = 2}

-- How a piece is worn stays free: open or closed, one arm or both, bare fingers or covered ones.
Kinds.worn = {coatClosure = true, armSide = true, armEnd = true, braLift = true, braGather = true, corsetFit = true}
Kinds.byField, Kinds.bySymbol = {}, {}

for i, kind in ipairs(Kinds) do
    kind.key, kind.symbol, kind.empty = kind[1], symbols[i - 1], empty[kind[1]] or 1
    kind.places = {kind.key, unpack(kind.twins or {})}
    Kinds.bySymbol[kind.symbol] = kind
    for _, field in ipairs(kind) do Kinds.byField[field] = kind end
    for _, place in ipairs(kind.places) do Kinds.byField[place] = kind end
end

-- Append the saved material choices to each piece. Its default choices leave old codes unchanged.
for _, field in ipairs(Materials.fields) do
    local lining = Materials.lined[field]
    local slot = lining and lining.slot or field:match("^(.*)Cloth$") or field:match("^(.*)Sheer$")
    local kind = assert(Kinds.byField[slot == "shirt" and "outfit" or slot], field)
    kind.fabric = kind.fabric or #kind + 1
    kind[#kind + 1], Kinds.byField[field] = field, kind
end

-- A bare torso and an animal head that only follows its suit are not pieces of their own.
function Kinds.free(kind, cut)
    return cut == kind.empty or kind.key == "bra" and cut == 17 or kind.key == "mascotHead" and cut == 1
end

function Kinds.empty(field)
    return empty[field] or 1
end

-- Tell clothes and the way they are worn from the body underneath.
function Kinds.garment(field)
    return Kinds.byField[field] ~= nil or Kinds.worn[field] ~= nil
end

return Kinds
