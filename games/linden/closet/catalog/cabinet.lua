local Kinds = require("games.linden.closet.kinds")
local Makers = require("games.linden.closet.makers")
local Name = require("games.linden.closet.name")

-- Jewellery, glasses and masks. No tailor makes them, so every cut has to lie in some shop.
-- Each line names the shop, the maker, the kind and its cuts.
local lines = {
    {"zweitfaden", "zweitfaden", "neck", 2, 4}, {"zweitfaden", "zweitfaden", "wristL", 2, 4},
    {"zweitfaden", "zweitfaden", "ringL1", 2, 4}, {"zweitfaden", "zweitfaden", "earL", 2, 4},
    {"zweitfaden", "zweitfaden", "glasses", 2, 4}, {"zweitfaden", "zweitfaden", "mask", 2, 4},
    {"fundstueck", "fundstueck", "neck", 17, 21},
    {"seide", "molenbruch", "neck", 5, 8}, {"seide", "molenbruch", "wristL", 5, 8}, {"seide", "molenbruch", "ringL1", 5, 8},
    {"wind", "lotfaden", "neck", 9, 12}, {"wind", "lotfaden", "wristL", 9, 12}, {"wind", "lotfaden", "ringL1", 9, 12},
    {"klintcutler", "salzgold", "neck", 13, 16}, {"klintcutler", "salzgold", "wristL", 13, 16},
    {"klintcutler", "salzgold", "ringL1", 13, 16},
    {"wind", "spantwerk", "mask", 9, 12}, {"havn", "nachtniet", "mask", 13, 16},
    {"zweitfaden", "nahtpause", "mask", 17, 18}, {"havn", "hainfalter", "mask", 19, 21},
    {"fundstueck", "kipplicht", "mask", 22, 27},
}

-- The four opticians carry their frames in mixed order.
local opticians = {
    kaimetrik = {"klintcutler", 2, 3, 4, 5, 18, 19, 20, 21, 36, 38, 42, 46, 49},
    bogenkoje = {"zweitfaden", 6, 7, 8, 9, 22, 23, 24, 25, 34, 40, 43, 47, 50},
    flutlauf = {"wind", 10, 11, 12, 13, 26, 27, 28, 29, 35, 39, 44, 48},
    faltlicht = {"seide", 14, 15, 16, 17, 30, 31, 32, 33, 37, 41, 45, 51},
}

local Cabinet = {}

-- The label already shows the maker below the name.
local function add(shop, maker, key, cut)
    local fields = {[key] = cut}
    local name = Name.cut(Kinds.byField[key], fields)
    local prefix = Makers[maker] .. " "
    if name:sub(1, #prefix) == prefix then name = name:sub(#prefix + 1) end
    Cabinet[#Cabinet + 1] = {shop = shop, maker = maker, name = name, fields = fields}
end

for _, line in ipairs(lines) do
    for cut = line[4], line[5] do add(line[1], line[2], line[3], cut) end
end
for _, maker in ipairs({"kaimetrik", "bogenkoje", "flutlauf", "faltlicht"}) do
    local frames = opticians[maker]
    for i = 2, #frames do add(frames[1], maker, "eyewear", frames[i]) end
end

return Cabinet
