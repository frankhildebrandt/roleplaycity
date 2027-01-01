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
            if slot == "bra" then
                if not Underwear.body(look) or worn.bra.bra then upper = slot end
                if worn.bra.briefs then lower = slot end
            else
                if Materials.lined[slot .. "ChestCover"] then upper = slot end
                if Materials.lined[slot .. "HipCover"] then lower = slot end
            end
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
        if Underwear.body(look) then return "bra" end
        if look.swimBottom > 1 then return "swimBottom" end
        if look.briefs > 1 then return "briefs" end
        if look.lower < 5 then return "lower" end
    end
end

-- Keep the physical stitches of underwear when an outer cut normally hides that mesh.
local function stitches(look, slot, chest, add, worn)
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
        local body = slot == "bra" and Underwear.body(look)
        local half = chest and "bra" or "briefs"
        if body then
            if worn.bra and worn.bra[half] then return end
            name = half .. cut
        end
        local cloth = add(name, Fabrics.texture, 15, dye, shape, pack)
        cloth.variant = look[slot .. "Print"]
        if not worn[slot] then worn[slot] = cloth
        else
            local first = worn[slot]
            first.rest = first.rest or {}
            table.insert(first.rest, cloth)
        end
        if body then worn.bra[half] = true end
    end
end

-- Only an actual foundation piece can override the minimum for this half of the body. Closed underwear needs no patch.
function Openwork.cover(look, outer, chest, worn, add)
    local slot = inner(look, outer, chest)
    if slot and (not worn[slot] or slot == "bra" and Underwear.body(look)) then
        stitches(look, slot, chest, add, worn)
    end
    if slot and Materials.stage(look, slot) == 1 then return end
    local key = chest and "ChestCover" or "HipCover"
    local choice = slot and look[slot .. key] or Materials.minimum[key]
    return choice, worn[slot or outer].color
end

-- Closed trousers and skirts hide the underwear up to their waistband. Above it a higher cut still shows.
-- A one-piece already carries its own cloth across the waist, and the plain trunks of the figure stay hidden.
function Openwork.peek(look, worn, add)
    local slot = (look.swimBottom or 1) > 1 and "swimBottom" or (look.briefs or 1) > 1 and "briefs"
    if slot and not worn[slot] and not Underwear.body(look) then stitches(look, slot, false, add, worn) end
end

-- Blend over the finished skin, starting with the innermost open garment. Keep motion on the same meshes.
function Openwork.order(parts)
    local layers, open = {}, {}
    for i = #Materials.slots, 1, -1 do
        local part = parts.worn[Materials.slots[i]]
        if part and part.transparent then
            layers[#layers + 1], open[part] = part, true
            for _, piece in ipairs(part.rest or {}) do
                if piece.transparent then layers[#layers + 1], open[piece] = piece, true end
            end
        end
    end
    if #layers == 0 then return end
    local index, position = {}, 0
    for i, part in ipairs(parts) do
        index[part] = i
        if not open[part] then
            position = position + 1
            parts[position] = part
        end
    end
    for i, part in ipairs(layers) do parts[position + i] = part end
    local moved = {}
    for i, part in ipairs(parts) do moved[index[part]] = i end
    parts.skirt, parts.border, parts.coat = moved[parts.skirt], moved[parts.border], moved[parts.coat]
    for i, old in pairs(parts.underCoat or {}) do parts.underCoat[i] = moved[old] end
    for side, old in pairs(parts.mittens or {}) do parts.mittens[side] = moved[old] end
end

return Openwork
