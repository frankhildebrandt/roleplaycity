local treads = require("games.linden.sound.treads")
local cuts = require("games.linden.editor.cuts.shoes").shoePair
local Shoes = {names = {"pin", "block", "leather", "boot", "sneaker", "sandal", "soft"}}

-- What a shoe of each shop section sounds like without a separate high heel.
local sections = {
    Sneaker = "sneaker", Sport = "sneaker", Wassersport = "sneaker",
    Halbschuhe = "leather", Ballerinas = "leather",
    Boots = "boot", Stiefel = "boot", Overknees = "boot", Arbeit = "boot", ["Plateau-Boots"] = "boot", Plateaus = "boot",
    ["High Heels"] = "block", Sandaletten = "sandal", Sandalen = "sandal", Pantoffeln = "sandal",
}
-- The shape does not tell felt from leather or a nursing shoe from a work boot.
local exceptions = {[35] = "soft", [187] = "soft", [222] = "soft", [156] = "sneaker", [155] = "sandal", [234] = "sandal"}

-- A high heel stands apart from the sole. Its seat is as small as a coin or as large as a matchbox.
local function measured(cut, section)
    local sole, heel, width, depth = unpack(treads[cut])
    local apart = depth < 74
    if apart and heel >= 30 then return width * depth < 800 and "pin" or "block" end
    local kind = sections[section]
    if kind == "leather" and not (apart and heel >= 8) and (section ~= "Ballerinas" or sole > 10) then return "sneaker" end
    return kind
end

-- The shop lists its pairs as numbers and ranges. The classic shoes stand on leather.
local kinds = {"leather"}
for _, group in ipairs(cuts) do
    for first, last in group[2]:gmatch("(%d+)%-?(%d*)") do
        for cut = tonumber(first), tonumber(last) or tonumber(first) do
            kinds[cut] = exceptions[cut] or measured(cut, group[1])
        end
    end
end

function Shoes.of(look)
    local cut = not look.duty and look.shoeCut or 1
    if cut == 1 and not look.duty and look.shoes == 4 then return "soft" end
    return kinds[cut] or "leather"
end

return Shoes
