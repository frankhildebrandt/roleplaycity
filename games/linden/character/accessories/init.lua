local Costumes = require("games.linden.character.costumes")
local Wardrobe = require("games.linden.character.wardrobe")
local Outfit = require("games.linden.character.outfit")
local ears = require("games.linden.character.accessories.ears")
local Headwear = require("games.linden.character.accessories.headwear")
local Streetwear = require("games.linden.character.accessories.streetwear")
local hats = require("games.linden.character.accessories.hats")
local masks = require("games.linden.character.accessories.masks")
local neck = require("games.linden.character.accessories.neck")
local wrists = require("games.linden.character.accessories.wrists")
local rings = require("games.linden.character.accessories.rings")
local Accessories = {}

-- The undershirt and work jacket reuse the T-shirt and padded jacket cuts.
local cuts = {[8] = 4, [9] = 2}

function Accessories.draw(renderer, pose, look, distance)
    local animal = Costumes.head(look)
    distance = distance or 0
    local far = distance >= 12
    if not animal then
        if Headwear.worn(look) then hats(renderer, pose, look, far) end
        if not Headwear.fullFace(look) then
            if (look.mask or 1) > 1 and not Outfit.masked(look) then masks(renderer, pose, look, far) end
            if distance < 8 and ((look.earL or 1) > 1 or (look.earR or 1) > 1) then ears(renderer, pose, look) end
        end
        if look.headwear == Headwear.studio and Headwear.worn(look) then Streetwear.headset(renderer, pose, look, far) end
    end
    if Outfit.mascot(look) then return end
    local upper = Wardrobe.upper(look) or 1
    upper = cuts[upper] or upper
    local neckwear = look.neck or 1
    if not animal and neckwear > 1 and (distance < 10 or neckwear == 3 or neckwear == 4) then
        neck(renderer, pose, look, upper, distance >= 4)
    end
    if not far then wrists(renderer, pose, look, upper) end
    if distance < 4 then rings(renderer, pose, look) end
end

return Accessories
