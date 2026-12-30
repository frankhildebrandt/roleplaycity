-- What a zone is made of, apart from its dye and its pattern. The numbers are saved, so only append.
-- shaders/zones.glsl holds the matching surface of each one.
local Cloths = {
    names = {
        "Original", "Baumwolle", "Leinen", "Köper", "Oxford", "Piqué", "Cord", "Bouclé", "Tweed", "Steppstoff",
        "Rohdenim", "Steinwäsche-Denim", "Salz-Pfeffer-Denim", "Säurewäsche-Denim", "Satin", "Samt", "Strick",
        "Glattleder", "Wildleder", "Lack", "Poliertes Metall", "Mattes Metall", "Perlmutt", "Horn", "Holz",
    },
    limit = 64,
    -- These patterns were woven cloths all along. The tailor offers them as a material instead.
    prints = {
        [81] = 3, [82] = 4, [83] = 5, [84] = 6, [85] = 7, [86] = 8, [87] = 9, [88] = 10,
        [73] = 11, [74] = 12, [75] = 13, [76] = 14, [33] = 17,
    },
}

local first, last = 21, 25

-- Fittings are solid or leather. Everything that hangs and folds is a fabric.
function Cloths.suits(zone, cloth)
    if cloth == 1 then return true end
    if zone == "metal" then return cloth == 18 or cloth == 20 or cloth >= first and cloth <= last end
    return cloth < first or zone ~= "main" and zone ~= "trim" and zone ~= "accent"
end

assert(#Cloths.names <= Cloths.limit and #Cloths.names == last)
return Cloths
