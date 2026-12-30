local Clothing = require("games.linden.character.clothing")
local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Outfits = {slots = {"bottom", "dress", "top", "vest", "coat"}}

local figure = {"height", "build", "fitness", "chest", "bust", "fullness", "belly", "hipWidth", "glutes", "thighSize",
    "armSize", "calfSize"}
-- One strong colour per layer, so a spot stands out in the picture.
local dyes = {shirtColor = 8, topColor = 8, dressColor = 8, vestColor = 13, coatColor = 3, bottomColor = 15}

-- Count the cuts on offer. A stored count keeps old seeds on the same outfits after the wardrobe has grown.
function Outfits.catalogue()
    local cuts = {}
    for _, slot in ipairs(Outfits.slots) do cuts[slot] = #Clothing.labels[slot] end
    return cuts
end

-- Own stream of random numbers, equal on every platform. Skip the first ones, which still resemble the seed.
local function stream(seed)
    local state = seed % 2147483646 + 1
    local function pick(count)
        state = state * 48271 % 2147483647
        return state % count + 1
    end
    for _ = 1, 5 do pick(1) end
    return pick
end

-- Draw a figure, its garments, a stance and the frame of the step from one number.
function Outfits.draw(seed, catalogue)
    local pick, look = stream(seed), Look.neutral()
    look.body = pick(2)
    for _, key in ipairs(figure) do
        local step = pick(Look.limits[key])
        if pick(2) == 1 then look[key] = step end
    end
    local worn = {bottom = true, vest = pick(3) == 1, coat = pick(3) > 1}
    worn[pick(4) == 1 and "dress" or "top"] = true
    for _, slot in ipairs(Outfits.slots) do
        local cut = pick(catalogue[slot])
        if worn[slot] then Dressing.set(look, slot, cut) end
    end
    for key, dye in pairs(dyes) do look[key] = dye end
    -- Meshes keep their shape in memory only for figures with body hair.
    look.legsHair = 2
    return {seed = seed, look = look, stance = ({"stand", "walk", "sit"})[pick(3)], step = pick(60)}
end

return Outfits
