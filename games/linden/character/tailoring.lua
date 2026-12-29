local Fabrics = require("games.linden.character.fabrics")
local Pieces = require("games.linden.character.separates")
local Tailoring = {}
local rigs = {}

-- Cache by library and body so a shirt and undershirt can share the same bind pose.
function Tailoring.rig(body, library)
    local name = (library or "separates") .. (body == 1 and "-male" or "-female")
    rigs[name] = rigs[name] or Rig.new("assets/characters/" .. name .. ".glb")
    return rigs[name]
end

-- Pack seven pattern bits, six motif bits and two panel bits below the body and crop flags.
function Tailoring.print(look, slot)
    local pattern = look[slot .. "Print"] or 1
    local motif = look[slot .. "Motif"] or 1
    if motif == 1 then return pattern end
    local crop = slot == "top" and (look.top >= 5 and look.top <= 9 or Pieces.cropped(look.top))
    return pattern + 128 * (motif - 1) + 32768 * (look.body - 1) + (crop and 65536 or 0)
end

function Tailoring.outer(look, add, slot)
    local name = (slot == "coat" and "openCoat" or "jacket") .. look[slot]
    local dye = Fabrics.palette[look[slot .. "Color"] or 1]
    local shape = look.build .. look.fitness
    local coat = add(name, Fabrics.texture, 15, dye, shape, Tailoring.rig(look.body))
    coat.variant = look[slot .. "Print"] or 1
end

-- Only the outermost shirt contributes the exposed neck and arms.
function Tailoring.vest(look, add, targets, skin, tone)
    local index = look.vest
    local rig = Tailoring.rig(look.body, index >= 11 and "tops-trade" or index >= 8 and "tops-shift" or nil)
    local before, back = targets.underShirt, targets.backEase
    targets.underShirt = skin and 0 or 1
    targets.backEase = Pieces.midriff(look.top) and 1 or 0
    local fit = look.build .. look.fitness .. targets.underShirt .. targets.backEase
    local dye = Fabrics.palette[look.vestColor]
    local vest = add("vest" .. index, Fabrics.texture, 15, dye, fit, rig)
    local rib = index == 3 and 16384 or index == 4 and 24576 or 0
    vest.variant = rib + look.vestPrint
    if skin then add("vestTrim" .. index, skin, 1, tone, fit, rig) end
    targets.underShirt, targets.backEase = before, back
end

return Tailoring
