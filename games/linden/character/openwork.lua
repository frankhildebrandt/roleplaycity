local Fabrics = require("games.linden.character.fabrics")
local Materials = require("games.linden.character.materials")
local Pieces = require("games.linden.character.separates")
local Swimwear = require("games.linden.character.swimwear")
local Underwear = require("games.linden.character.underwear")
local Openwork = {}

-- Prefer the innermost open garment. A dress can supply both halves, a shirt only the chest.
function Openwork.exposed(look, worn)
    local upper, lower
    for _, slot in ipairs(Materials.slots) do
        if worn[slot] and Materials.seeThrough(look, slot) and not (slot == "bra" and Materials.studioCover(look)) then
            if Materials.lined[slot .. "ChestCover"] then upper = slot end
            if Materials.lined[slot .. "HipCover"] then lower = slot end
        end
    end
    return upper, lower
end

-- A one-piece can hide the actual underwear meshes while keeping their saved cuts.
local function inner(look, outer, chest)
    if Materials.foundation[outer] then return outer end
    if chest then
        if look.swimTop > 1 then return "swimTop" end
        if look.bra > 1 and look.bra ~= 17 then return "bra" end
    else
        if look.swimBottom > 1 then return "swimBottom" end
        if look.briefs > 1 then return "briefs" end
        if look.lower < 5 then return "lower" end
    end
end

-- Keep the physical stitches of open underwear when an outer cut normally hides that mesh.
local function stitches(look, slot, add, worn)
    local cut = look[slot]
    local dye = Fabrics.palette[look[slot .. "Color"]]
    local shape = look.build .. look.fitness .. "inner"
    if slot == "swimTop" or slot == "swimBottom" then
        Swimwear.half(look, add, {worn = worn}, slot, shape)
    else
        local name, pack = slot .. cut, Underwear.library(look.body, slot, cut)
        if slot == "lower" then
            name, pack = "briefs3", Underwear.library(look.body)
            dye = Fabrics.palette[look.lowerColor - 1] or Pieces.colors.lower[cut]
        end
        local cloth = add(name, Fabrics.texture, 15, dye, shape, pack)
        cloth.variant = look[slot .. "Print"]
        worn[slot] = cloth
    end
end

-- Only an actual foundation piece can override the minimum for this half of the body.
function Openwork.cover(look, outer, chest, worn, add)
    local slot = inner(look, outer, chest)
    if slot and Materials.stage(look, slot) == 1 then return end
    if slot and not worn[slot] then stitches(look, slot, add, worn) end
    local key = chest and "ChestCover" or "HipCover"
    local choice = slot and look[slot .. key] or Materials.minimum[key]
    return choice, worn[slot or outer].color
end

return Openwork
