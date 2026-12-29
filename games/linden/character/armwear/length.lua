local Coats = require("games.linden.character.coats")
local Pieces = require("games.linden.character.separates")

-- Sleeve hems in the tailoring block, from shoulder (0) via elbow (1) to wrist (2).
local tops = {
    [5] = 0.53, [6] = 1.65, [12] = 1.80, [14] = 0.67, [16] = 1.81, [17] = 0.79, [18] = 0.33,
    [19] = 1.85, [20] = 0.47, [21] = 0.89, [22] = 0.33, [23] = 1.83, [24] = 1.47, [25] = 1.78,
    [26] = 0.68, [31] = 1.83, [32] = 0.88, [33] = 0.29, [35] = 0.56, [36] = 1.39, [38] = 1.14,
    [39] = 0.71, [40] = 1.86, [42] = 0.40,
    [55] = 1.84, [56] = 0.74, [58] = 1.73, [59] = 1.25, [60] = 0.88, [61] = 1.83,
    [63] = 0.65, [64] = 1.82, [65] = 1.77, [66] = 0.72, [67] = 1.87,
    [68] = 0.63, [69] = 1.81, [70] = 0.49, [71] = 1.34, [72] = 0.81, [73] = 1.85, [74] = 1.22,
    [76] = 1.88, [77] = 1.71, [78] = 1.14, [79] = 1.56, [80] = 1.28, [81] = 0.57, [82] = 0.78,
    [83] = 1.49, [84] = 1.86, [85] = 1.89, [86] = 1.53, [87] = 1.80, [88] = 0.41,
    [91] = 1.79, [92] = 0.91, [93] = 1.83, [94] = 0.32, [95] = 0.61, [96] = 0.73, [97] = 1.68,
}
local vests = {[7] = 0.37, [9] = 0.83, [12] = 0.32, [16] = 0.46, [17] = 1.69, [18] = 0.72}
local dresses = {
    [2] = 0.49, [4] = 1.48, [6] = 0.83, [8] = 0.72, [10] = 1.78, [11] = 0.58, [14] = 1.36,
    [16] = 0.56, [17] = 1.63, [19] = 0.61, [22] = 0.39, [24] = 1.18, [25] = 0.79, [27] = 0.91,
    [28] = 1.84, [32] = 0.41, [34] = 0.68, [36] = 0.32, [43] = 1.55, [47] = 0.26, [51] = 1.53,
    [56] = 0.53, [57] = 0.44,
}
local rightOnly = {[18] = 0.53, [29] = 1.28, [37] = 1.83, [40] = 1.73, [49] = 0.48}
local costumes = {
    0, 0.58, 1.48, 0.72, 1.78, 0.83, 1.78, 1.78, 0, 0, 1.48, 1.78, 0.49, 1.78, 0, 1.20,
    [20] = 1.78, [21] = 0.71, [22] = 0.46, [23] = 0, [24] = 1.23, [25] = 1.82,
    [26] = 1.885, [27] = 1.18, [28] = 1.34, [29] = 1.81, [30] = 1.925,
    [31] = 1.60, [32] = 0.61, [33] = 0.845, [34] = 0, [35] = 0,
}
local swim = {[13] = 0.39, [15] = 1.84, [16] = 0.70, [17] = 1.88}
local shirts = {2, 2, 2, 0.55, 2, 2, 0.68, 0}
local closed = {[4] = 1.86, [10] = 1.78, [17] = 1.78, [18] = 1.32, [111] = 0.62, [112] = 0.84}

-- Closed garments hide saved layers. A rashguard can still extend past a vest or a short top.
local function inner(look, sign)
    if (look.dress or 1) > 1 then
        return dresses[look.dress] or (sign > 0 and rightOnly[look.dress]) or 0
    end
    if closed[look.coat] then return closed[look.coat] end
    if (look.top or 1) == 1 and look.outfit ~= 8 then return shirts[look.outfit] or 0 end
    local top = look.top == 34 and sign < 0 and 1.78 or tops[look.top] or 0
    local vest = vests[look.vest] or 0
    local under = not Pieces.suit(look.swim) and swim[Pieces.pairs[look.swimTop]] or 0
    return math.max(top, vest, under)
end

return function(look, sign)
    local outer = Coats.sleeve(look) or 0
    if (look.swim or 1) > 1 and not Pieces.suit(look.swim) then
        if Pieces.isPair(look.swim) or look.swim <= 4 or (look.dress or 1) > 1
            or (look.costume or 1) > 1 then outer = 0 end
        return math.max(outer, swim[look.swim] or 0)
    end
    if (look.costume or 1) > 1 then return costumes[look.costume] or 0 end
    return math.max(outer, inner(look, sign))
end
