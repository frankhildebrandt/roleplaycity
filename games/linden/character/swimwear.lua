local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Pieces = require("games.linden.character.separates")
local Tailoring = require("games.linden.character.tailoring")
local Swimwear = {}
local bodies = {"male", "female"}
local meshes = setmetatable({}, {__mode = "v"})

-- Leave 21–23 free here. They are layered variants, resolved by Pieces.suit.
Swimwear.names = {
    "Keine Bademode", "Badeanzug", "Sportbadeanzug", "Asymmetrischer Badeanzug",
    "Triangel-Bikini", "Bandeau-Bikini", "Taillenbikini", "Sportbikini", "Retro-Bikini",
    "Tankini", "Badekleid", "Badehose mit Top", "Badeboxer mit Top", "Boardshorts mit Top",
    "Rashguard", "Neopren-Shorty", "Surfanzug", "Schnürbikini",
    "Triangel-Bikini · Knapp", "Bandeau-Bikini · Knapp",
}
for _, item in ipairs(require("games.linden.character.klint.swim")) do
    local id = item[3].swim
    if id then Swimwear.names[id] = item[1] end
end

-- Metres from the shoulder down to the end of each neckline. Closed and sports cuts stay plain.
local cups = Torso.cups
Swimwear.openings = {
    [2] = 0.085, [5] = cups, [6] = cups, [7] = cups, [9] = cups, [11] = 0.081,
    [18] = cups, [19] = cups, [20] = cups,
    [28] = cups, [29] = 0.073, [32] = 0.088, [33] = cups,
    [36] = 0.062, [39] = cups, [43] = cups,
    [121] = cups, [123] = cups, [124] = cups, [125] = cups, [126] = cups, [127] = 0.0664,
    [128] = cups, [129] = cups, [130] = 0.074, [131] = cups, [132] = cups,
    [133] = cups, [134] = cups, [135] = 0.0654, [137] = 0.0778, [139] = cups, [140] = cups, [142] = cups,
    [145] = cups, [147] = cups, [148] = cups, [149] = cups, [152] = 0.0818,
}

-- Keep the new tops outside the one-piece range in the shared neckline and sleeve tables.
function Swimwear.topCut(index)
    if index and index >= 15 and Pieces.swimTop[index] then return index + 100 end
    return Pieces.pairs[index]
end

-- Use navy on light fabrics. Cooler piping distinguishes the two neoprene suits.
local light = {[2] = true, [5] = true, [7] = true, [10] = true, [13] = true, [15] = true}

-- A zero pitch still compensates for the slouch over bare knees. Longer hems lift the fingers.
local lapPitch = {[16] = 0, [17] = 0, [18] = 0, [19] = 0.005, [20] = 0, [21] = 0.010, [22] = 0.030, [23] = 0.010}

-- Meshes 1–20 belong to released sets. Standalone bottoms start at slot 15 and mesh 21.
function Swimwear.source(look, slot)
    local index = look[slot]
    if index < 15 then return Pieces.pairs[index] end
    if slot == "swimTop" then return Swimwear.topCut(index), "swimwear-klint-tops" end
    return index + 6, index >= 24 and "swimwear-klint-bottoms" or index == 15 and "swimwear-kaje" or "swimwear-sielkante"
end

-- Bind the top and bottom independently, with one continuous surface at the waistband.
function Swimwear.half(look, add, parts, slot, fit, texture, tone, suit)
    local index, cut, pack = look[slot], suit, nil
    if not suit then cut, pack = Swimwear.source(look, slot) end
    local source = suit and "swim" or slot
    local color = look[source .. "Color"] or 1
    local rig = Tailoring.rig(look.body, pack)
    local cloth = add(slot .. cut, Fabrics.texture, 15, Fabrics.palette[color], fit, rig)
    cloth.variant = look[source .. "Print"] or 1
    parts.worn[source] = cloth
    local contrast = Fabrics.palette[light[color] and 1 or 2]
    add(slot .. "Edge" .. cut, Fabrics.texture, 15, contrast, fit, rig).variant = 1
    if not texture then return end
    add(slot .. "Trim" .. cut, texture, 1, tone, fit, rig)
    if slot == "swimBottom" then
        local pitch = not suit and lapPitch[index]
        local rest = pitch and {pitch = pitch - (look.body == 2 and 0.017 or 0)}
        return add(slot .. "Legs" .. cut, texture, 1, tone, fit, rig), rest
    end
end

-- Only the legs can receive stockings. Keep the rest of the exposed skin on the same tattoo atlas.
function Swimwear.fit(look, add, parts, targets, animated, lowerSkin, covered)
    local cut = Pieces.suit(look.swim) or look.swim
    if cut == 1 or not Swimwear.names[cut] then return end
    local body = bodies[look.body]
    local rig = Tailoring.rig(look.body, cut >= 24 and "swimwear-klint-suits" or "swimwear")
    local shape = look.build .. look.fitness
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
    parts.worn.swim = add(prefix .. cut, Fabrics.texture, 15, dye, shape, cloth)
    parts.worn.swim.variant = pattern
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
function Swimwear.tuck(look, add, parts, targets, texture)
    local cut = Pieces.suit(look.swim)
    if texture then targets.opening = Swimwear.openings[cut] end
    local before, back = targets.underShirt, targets.backEase
    targets.underShirt = texture and 0 or 1
    targets.backEase = targets.underShirt
    local fit = look.build .. look.fitness .. targets.underShirt
    Swimwear.half(look, add, parts, "swimTop", fit, texture, parts[1].color, cut)
    targets.underShirt, targets.backEase = before, back
end

return Swimwear
