-- Appliques sewn on the published cuts. The tailor can leave these off or put another one in their place.
-- Pockets, zips, straps, chains and seams stay part of the cut and are not listed.
-- Each area is {inner, lower, outer, upper}: distance from the middle and depth below the shoulder in metres.
local chest, back = {0.035, 0.235, 0.170, 0.000}, {-0.130, 0.300, 0.130, 0.035}
local tall = {-0.160, 0.400, 0.160, 0.035}
local laces = {0.085, 0.290, 0.160, 0.070}

local function list(area, cuts, special)
    local areas = special or {}
    for _, cut in ipairs(cuts) do areas[cut] = area end
    return areas
end

local Ornaments = {
    chestL = {coat = list(chest, {49, 73, 80, 108, 112, 130, 219},
                         {[88] = {0.050, 0.150, 0.140, 0.080}, [119] = {0.070, 0.190, 0.140, 0.120}, [163] = laces})},
    chestR = {
        coat = list(chest, {2, 21, 34, 49, 73, 99, 219},
                    {[3] = {0.060, 0.235, 0.130, 0.150}, [4] = {0.060, 0.240, 0.130, 0.160},
                     [5] = {0.060, 0.200, 0.130, 0.125}, [163] = laces}),
        top = list(chest, {17}),
    },
    back = {
        coat = list(back, {2, 3, 5, 21, 33, 34, 35, 37, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 68, 71, 73, 74, 81,
                           99, 101, 108, 112, 115, 116, 117, 118, 119, 127, 130, 131, 133, 155, 159, 161, 162, 165, 167,
                           169, 190, 191, 219, 220, 221, 222, 224},
                    {[4] = tall, [31] = tall, [80] = tall, [86] = tall, [88] = tall, [91] = tall}),
        top = list(back, {17, 60, 63, 66, 78, 88, 89, 90, 92, 93, 95, 155, 176}),
        dress = list(back, {104}),
    },
}

-- Return the area an original applique covers, or nil where the cut has none.
function Ornaments.area(place, slot, cut)
    local cuts = Ornaments[place] and Ornaments[place][slot]
    return cuts and cuts[cut]
end

return Ornaments
