local Figure = require("games.linden.character.figure")
local Outfit = require("games.linden.character.outfit")

-- Half the width of the hips in metres where a hand rests on them, for bare skin and an average build. Like the
-- additions for clothes and build, it was measured on the meshes of both rigs.
local skin = {0.150, 0.148}
local cloth = {[2] = 0.045, [4] = 0.008}

-- The round pumpkin costume and the pleated cape leave no room for a hand on the body.
local function bulky(look)
    if look.studio or look.duty or look.swim ~= 1 then return false end
    if look.costume ~= 1 then return look.costume == 5 end
    return look.dress == 1 and look.coat == 20
end

-- Side contact follows the hips. Front contact follows the belly independently.
return function(look)
    if bulky(look) then return end
    local build, soft = (look.build - 5) / 4, math.max(0, (4 - look.fitness) / 3)
    local jacket = look.jacket > 1 or look.duty
    local worn = cloth[Outfit.cut(look)] or jacket and 0.045 or 0.026
    local base = skin[look.body] + worn + (build > 0 and 0.015 or 0.007) * build + 0.010 * soft
    return math.min(base + Figure.waist(look), 0.31), Figure.belly(look), base
end
