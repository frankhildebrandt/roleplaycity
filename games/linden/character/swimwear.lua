local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Pieces = require("games.linden.character.separates")
local Tailoring = require("games.linden.character.tailoring")
local Swimwear = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Save slots match the cut numbers in both swimwear libraries.
Swimwear.names = {
    "Keine Bademode", "Badeanzug", "Sportbadeanzug", "Asymmetrischer Badeanzug",
    "Triangel-Bikini", "Bandeau-Bikini", "Taillenbikini", "Sportbikini", "Retro-Bikini",
    "Tankini", "Badekleid", "Badehose mit Top", "Badeboxer mit Top", "Boardshorts mit Top",
    "Rashguard", "Neopren-Shorty", "Surfanzug", "Schnürbikini",
    "Triangel-Bikini · Knapp", "Bandeau-Bikini · Knapp",
}

-- Metres from the shoulder down to the end of each neckline. Closed and sports cuts stay plain.
local cups = Torso.cups
Swimwear.openings = {
    [2] = 0.085, [5] = cups, [6] = cups, [7] = cups, [9] = cups, [11] = 0.081,
    [18] = cups, [19] = cups, [20] = cups,
}

-- Use navy on light fabrics. Cooler piping distinguishes the two neoprene suits.
local light = {[2] = true, [5] = true, [7] = true, [10] = true, [13] = true, [15] = true}

-- Bind the top and bottom independently, with one continuous surface at the waistband.
-- Mesh 15 belongs to the old rashguard pair. The separate neoprene shorts have no matching top.
function Swimwear.half(look, add, slot, fit, texture, tone, suit)
    local neoprene = not suit and slot == "swimBottom" and look.swimBottom == 15
    local cut = suit or neoprene and 21 or Pieces.pairs[look[slot]]
    local source = suit and "swim" or slot
    local color = look[source .. "Color"] or 1
    local rig = Tailoring.rig(look.body, neoprene and "swimwear-kaje" or nil)
    local cloth = add(slot .. cut, Fabrics.texture, 15, Fabrics.palette[color], fit, rig)
    cloth.variant = look[source .. "Print"] or 1
    local contrast = Fabrics.palette[light[color] and 1 or 2]
    add(slot .. "Edge" .. cut, Fabrics.texture, 15, contrast, fit, rig).variant = 1
    if not texture then return end
    add(slot .. "Trim" .. cut, texture, 1, tone, fit, rig)
    if slot == "swimBottom" then return add(slot .. "Legs" .. cut, texture, 1, tone, fit, rig) end
end

-- Only the legs can receive stockings. Keep the rest of the exposed skin on the same tattoo atlas.
function Swimwear.fit(look, add, parts, targets, animated, lowerSkin, covered)
    local cut = Pieces.suit(look.swim) or look.swim
    if cut == 1 or not Swimwear.names[cut] then return end
    local body = bodies[look.body]
    rigs[body] = rigs[body] or Rig.new("assets/characters/swimwear-" .. body .. ".glb")
    local rig, shape = rigs[body], look.build .. look.fitness
    if not covered then targets.opening = Swimwear.openings[cut] end
    local dye = Fabrics.palette[look.swimColor] or Fabrics.palette[1]
    local pattern = Fabrics.prints[look.swimPrint] and look.swimPrint or 1
    local prefix = covered and "swimLayer" or "swim"
    local cloth = covered and Tailoring.rig(look.body) or rig
    local before = targets.underShirt
    if covered then
        targets.underShirt = (look.vest or 1) > 1 and 1 or 0
        shape = shape .. targets.underShirt
    end
    add(prefix .. cut, Fabrics.texture, 15, dye, shape, cloth).variant = pattern
    if cut == 11 then parts.skirt, parts.border = #parts, #parts + 1 end
    local neoprene = cut == 16 or cut == 17
    local contrast = Fabrics.palette[light[look.swimColor] and 1 or neoprene and 13 or 2]
    add(prefix .. "Edge" .. cut, Fabrics.texture, 15, contrast, shape, cloth).variant = 1
    targets.underShirt = before

    local texture = lowerSkin()
    local function skin(name)
        local key = Torso.key(body, name, shape, targets)
        local mesh = meshes[key] or rig:part(name, targets, animated)
        meshes[key] = mesh
        local part = {mesh = mesh, texture = texture, color = parts[1].color, kind = 1, variant = 0, transparent = false}
        parts[#parts + 1] = part
        return part
    end
    if not covered then skin("swimTrim" .. cut) end
    return skin("swimLegs" .. cut)
end

-- Tuck only the hidden half inside a trouser waist. The owner still wears a single garment.
function Swimwear.tuck(look, add, targets, texture, tone)
    local cut = Pieces.suit(look.swim)
    if texture then targets.opening = Swimwear.openings[cut] end
    local before, back = targets.underShirt, targets.backEase
    targets.underShirt = texture and 0 or 1
    targets.backEase = targets.underShirt
    local fit = look.build .. look.fitness .. targets.underShirt
    Swimwear.half(look, add, "swimTop", fit, texture, tone, cut)
    targets.underShirt, targets.backEase = before, back
end

return Swimwear
