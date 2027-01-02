local Backstage = require("games.linden.character.backstage")
local Fabrics = require("games.linden.character.fabrics")
local Pieces = require("games.linden.character.separates")
local Tailoring = {}
local rigs = {}

-- Suit cuts whose bindings, seams and buttons follow a dark cloth. Satin and velvet already do.
local suits = {coat = {}, jacket = {[3] = true}, bottom = {}}
for _, cut in ipairs({19, 25, 30, 54, 55, 56, 57, 58, 59, 64, 65, 113, 135, 136, 137, 139,
                      146, 147, 148, 150, 152, 159, 204, 211}) do
    suits.coat[cut] = true
end
for _, cut in ipairs({58, 71, 72, 74, 75, 97, 98, 100, 104, 105, 107, 109}) do suits.bottom[cut] = true end

-- Combine the chosen pattern with the tonal trim of a suit, or with the black facings of the contrast blazer.
function Tailoring.cloth(look, slot)
    local pattern = look[slot .. "Print"] or 1
    if slot == "coat" and look.coat == 236 then return Fabrics.style(pattern, Fabrics.contrast) end
    return suits[slot][look[slot]] and Fabrics.style(pattern, Fabrics.tonal) or pattern
end

-- Cache by library and body so a shirt and undershirt can share the same bind pose.
function Tailoring.rig(body, library)
    local name = (library or "separates") .. (body == 1 and "-male" or "-female")
    rigs[name] = rigs[name] or Backstage.open("assets/characters/" .. name .. ".glb")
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

function Tailoring.outer(look, add, parts, slot)
    local name = (slot == "coat" and "openCoat" or "jacket") .. look[slot]
    local dye = Fabrics.palette[look[slot .. "Color"] or 1]
    local shape = look.build .. look.fitness
    local coat = add(name, Fabrics.texture, 15, dye, shape, Tailoring.rig(look.body))
    coat.variant = Tailoring.cloth(look, slot)
    parts.worn[slot] = coat
end

-- Only the outermost shirt contributes the exposed neck and arms.
function Tailoring.vest(look, add, parts, targets, skin, tone)
    local index = look.vest
    local family = index >= 13 and "tops-hansekontor" or index >= 11 and "tops-trade" or
                   index >= 8 and "tops-shift" or nil
    local rig = Tailoring.rig(look.body, family)
    local before, back, point = targets.underShirt, targets.backEase, targets.underPoint
    targets.underShirt = skin and 0 or 1
    targets.backEase = (index < 13 or not skin) and Pieces.midriff(look.top) and 1 or 0
    local fit = look.build .. look.fitness .. targets.underShirt .. targets.backEase
    local bareArms = look.top == 75 or look.top == 89 or look.top == 90
    if index >= 16 and not skin and not bareArms and ((look.coat or 1) > 1 or (look.jacket or 1) > 1) then
        targets.underPoint, fit = 1, fit .. "coat"
    end
    local dye = Fabrics.palette[look.vestColor]
    targets.sculpted = look.body == 2 and 1 or nil
    local vest = add("vest" .. index, Fabrics.texture, 15, dye, fit, rig)
    local rib = index == 3 and 16384 or index == 4 and 24576 or 0
    vest.variant = rib + look.vestPrint
    parts.worn.vest = vest
    if skin then parts.trim = add("vestTrim" .. index, skin, 1, tone, fit, rig) end
    targets.sculpted = nil
    targets.underShirt, targets.backEase, targets.underPoint = before, back, point
end

return Tailoring
