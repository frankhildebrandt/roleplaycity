local Kinds = require("games.linden.closet.kinds")
local Name = require("games.linden.closet.name")

-- Cuts from the island. Every shop in Lindenholm dyes its own choice of them in the colours of its house.
-- The numbers behind a kind are cuts, a pair in braces is a range.
local rails = {
    fundstueck = {
        colors = {3, 8, 17, 97, 116, 60},
        top = {13, 35, 36, 37, 42, {51, 53}, 57, 60, {88, 97}}, bottom = {12, 13, 15, 16, 48, 50, 51, {53, 55}, 59, {61, 64}, {77, 84}},
        skirt = {2, 3, 4, 6, 8, 9, 24}, dress = {18, 22, 25, 38, 40, 44}, belt = {8, 9, 11, {22, 25}},
        armwear = {{6, 8}, 15, 16, {19, 21}, 37, 38},
    },
    wind = {
        colors = {1, 27, 7, 77, 2, 8},
        top = {12, {17, 19}, 26, 40, 55, 56, 58, 59, {65, 79}}, bottom = {2, 3, {5, 11}, 14, {18, 20}, {35, 37}, 42, 43, {65, 70}, {85, 90}, {93, 95}},
        skirt = {11, 23}, dress = {7, 10, 11, 16}, belt = {2, 7, {12, 16}, 29, 30}, armwear = {{2, 5}, 18, 33, 34, 39, 40},
    },
    seide = {
        colors = {23, 9, 2, 85, 106, 32},
        top = {{14, 16}, 23, 25, 31, 33, 34, 38, 44, 45, 61, {80, 87}}, bottom = {{21, 24}, 30, 32, 34, 44, 56, 58, {71, 76}},
        skirt = {10, 12, 14, 15, 17, 18}, dress = {3, 9, 12, 15, 20, 24, {41, 43}, 46}, belt = {3, 4, 10, 17, 19, 31},
        armwear = {10, 11, {23, 31}, 36},
    },
    havn = {
        colors = {17, 3, 113, 34, 48, 28},
        top = {{2, 4}, {27, 30}, {46, 49}, 54, 62}, bottom = {33, 45, 46, 49, 52, 57, 60}, skirt = {{16, 19}, 21},
        dress = {17, 21, 23, {26, 37}, 39, 45, 47, {48, 55}}, belt = {18, 20, 21, 26}, armwear = {9, {12, 14}, 17, 22, 35},
    },
    zweitfaden = {
        colors = {5, 126, 15, 40, 26, 56},
        top = {{5, 11}, {20, 22}, 24, 32, 39, 41, 43, 50, 63, 64}, bottom = {{25, 29}, 31, {38, 41}, 47, 91, 92, 96},
        skirt = {5, 7, 13, 20, 22}, dress = {2, {4, 6}, 8, 13, 14, 19, 56, 57, 58}, belt = {5, 6, 27, 28, 32}, armwear = {32},
    },
}
local order = {"top", "bottom", "skirt", "dress", "belt", "armwear"}
local Island = {}

local function cuts(list)
    local ids = {}
    for _, item in ipairs(list) do
        local first, last = item, item
        if type(item) == "table" then first, last = unpack(item) end
        for cut = first, last do ids[#ids + 1] = cut end
    end
    return ids
end

-- Bridal gowns stay white, everything else walks through the colours of the house.
function Island.each(shop, visit)
    local rail = rails[shop]
    if not rail then return end
    for _, key in ipairs(order) do
        local kind = Kinds.byField[key]
        for i, cut in ipairs(cuts(rail[key])) do
            local fields = {[key] = cut}
            fields[kind[2]] = rail.colors[(i - 1) % #rail.colors + 1]
            local name = Name.cut(kind, fields)
            if name:find("Braut", 1, true) then fields[kind[2]] = 17 end
            visit(name, fields)
        end
    end
end

return Island
