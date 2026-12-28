local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Underwear = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})
local waists = {"waistJeans", "waistDenim", "waistSuit", "waistDenim", "waistDenim", "waistDenim",
                "waistWork", "waistShorts"}

-- Four original trousers share the denim waistband. New separates keep their own lining.
function Underwear.waist(look)
    local cut = look.trousers or look.outfit
    if (look.bottom or 1) > 1 or cut == 8 and (look.briefs or 1) > 1 then return "waist" end
    return waists[cut] or "waist"
end

-- The original outfit owns slot 1. Keep the remaining indices stable across both rigs.
Underwear.bras = {
    "Grundschicht", "Bustier", "Sport-BH", "Bralette", "Bügel-BH", "Longline", "Bandeau",
    "Racerback", "Trägerhemd", "Wickel-BH", "Neckholder", "Balconette", "Sporttop",
    "Studiocover", "Plunge", "Herzform", "Frei · Stilisiert",
}
Underwear.briefs = {
    "Grundschicht", "Boxer", "Shorts", "Hipster", "Klassikslip", "Hoher Beinausschnitt", "Taillenslip",
    "String-Optik", "Radler", "Spitzenslip", "Retroshorts", "V-Bund", "Laufshorts",
}

-- Metres from the shoulder down to the end of each neckline. Sports cuts and the bare torso stay plain.
local cups = Torso.cups
Underwear.openings = {
    [2] = 0.072, [4] = cups, [5] = cups, [6] = cups, [7] = cups, [9] = 0.081, [10] = cups,
    [12] = cups, [14] = cups, [15] = cups, [16] = cups,
}

-- Slot 17 requires a dedicated mask for the whole upper body. Only the last skin part receives legwear.
function Underwear.fit(look, add, parts, targets, animated, lowerSkin, top, bottom, studioMask)
    if not top and not bottom then return end
    local mannequin = top and look.bra == 17
    local mask = mannequin and assert(studioMask and studioMask(), "The stylised torso needs a tattoo mask")
    local skin = (bottom or not mannequin) and lowerSkin()
    local body = bodies[look.body]
    rigs[body] = rigs[body] or Rig.new("assets/characters/underwear-" .. body .. ".glb")
    local rig, shape = rigs[body], look.build .. look.fitness

    local function exposed(name, fit, stencil)
        local key = Torso.key(body, name, fit, targets)
        local mesh = meshes[key] or rig:part(name, targets, animated)
        meshes[key] = mesh
        local part = {mesh = mesh, texture = stencil or skin, kind = stencil and 17 or 1,
                      color = parts[1].color, variant = 0, transparent = false}
        parts[#parts + 1] = part
        return part
    end

    local function wear(slot, fit)
        local dye = Fabrics.palette[look[slot .. "Color"]]
        local cloth = add(slot .. look[slot], Fabrics.texture, 15, dye, fit, rig)
        cloth.variant = look[slot .. "Print"]
    end

    local shirt, back = targets.underShirt, targets.backEase
    local separate = not top and (look.top or 1) > 1 and look.jacket == 1
    targets.underShirt = (top or separate) and 0 or 1
    targets.backEase = (top and not bottom or separate) and 1 or 0
    local fit = shape .. targets.underShirt .. targets.backEase
    if top then
        targets.opening = Underwear.openings[look.bra]
        if not mannequin then wear("bra", fit) end
        exposed("torso" .. look.bra, fit, mask)
        exposed("arms", shape, mask)
        if not bottom then exposed(Underwear.waist(look), fit, mask) end
    end
    local legs
    if bottom then
        exposed("waist" .. look.briefs, fit, mask)
        wear("briefs", fit)
        legs = exposed("legs" .. look.briefs, fit)
    end
    targets.underShirt, targets.backEase = shirt, back
    return legs
end

return Underwear
