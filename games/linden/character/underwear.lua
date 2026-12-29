local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Pieces = require("games.linden.character.separates")
local Swimwear = require("games.linden.character.swimwear")
local Stockings = require("games.linden.character.stockings")
local Underwear = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})
local waists = {"waistJeans", "waistDenim", "waistSuit", "waistDenim", "waistDenim", "waistDenim",
                "waistWork", "waistShorts"}

-- Four original trousers share the denim waistband. New separates keep their own lining.
function Underwear.waist(look)
    local cut = look.trousers or look.outfit
    if (look.skirt or 1) > 1 or (look.shorts or 1) > 1 or (look.bottom or 1) > 1 or Pieces.suit(look.swim)
        or cut == 8 and ((look.briefs or 1) > 1 or (look.swimBottom or 1) > 1 or Stockings.tights(look)) then
        return "waist"
    end
    return waists[cut] or "waist"
end

-- The original outfit owns slot 1. Keep the remaining indices stable across both rigs.
Underwear.bras = {
    "Grundschicht", "Bustier", "Sport-BH", "Bralette", "Bügel-BH", "Longline", "Bandeau",
    "Racerback", "Trägerhemd", "Wickel-BH", "Neckholder", "Balconette", "Sporttop",
    "Studiocover", "Plunge", "Herzform", "Ohne BH · Stilisiert",
    "Klebe-BH · Unsichtbar", "Kreuz vorn", "Kreuz hinten", "Neckholder · V", "Einträger-BH", "Schlüsselloch-BH",
    "Deichfaden · Knopfleiste", "Krachgarn · Karree", "Taktstrom · Blitz",
    "Fadengang · Zip-Bustier",
}
Underwear.briefs = {
    "Grundschicht", "Boxer", "Shorts", "Hipster", "Klassikslip", "Hoher Beinausschnitt", "Taillenslip",
    "String-Optik", "Radler", "Spitzenslip", "Retroshorts", "V-Bund", "Laufshorts",
    "Tanga", "String-Tanga", "Brasilslip", "Doppelbund", "Taillenpanty",
    "Deichfaden · Thermohose", "Krachgarn · Rippboxer", "Taktstrom · Sprint",
}

local braPacks = {[24] = "shifts", [25] = "shifts", [26] = "shifts", [27] = "service"}
local briefPacks = {[19] = "shifts", [20] = "shifts", [21] = "shifts", [33] = "service"}
for id, name in pairs(require("games.linden.character.briefs")) do
    Underwear.briefs[id], briefPacks[id] = name, "briefs"
end
Underwear.briefs[33] = "Fadengang · Lange Boxer"
for i, name in ipairs({
    "Freilauf · Webboxer", "Wasserlinie · Hüfttrunk", "Gabelung · Eingriffslip", "Zwischenzeit · Kompressionsshorts",
    "Aschenbahn · Sprinter", "Firn · Dreiviertelhose", "Nachtschicht · Lange Unterhose", "Kettenblatt · Radliner",
}) do
    Underwear.briefs[33 + i], briefPacks[33 + i] = name, "backbord"
end

-- Only load the selected collection. Arms and waist bridges stay on the original rig.
local function library(body, family)
    local pack = family and family .. "-" .. body or body
    rigs[pack] = rigs[pack] or Rig.new("assets/characters/underwear-" .. pack .. ".glb")
    return rigs[pack]
end

-- All closed knits share the original compression sock's toe box when worn without shoes.
function Underwear.stockingFeet(look, add, skin, tone, tucked)
    local shape = look.build .. look.fitness .. tucked
    return add("stockingFeet27", skin, 1, tone, shape, library(bodies[look.body], "service"))
end

-- Metres from the shoulder down to the end of each neckline. Sports cuts and the bare torso stay plain.
local cups = Torso.cups
Underwear.openings = {
    [2] = 0.072, [4] = cups, [5] = cups, [6] = cups, [7] = cups, [9] = 0.081, [10] = cups,
    [12] = cups, [14] = cups, [15] = cups, [16] = cups, [18] = cups, [20] = cups, [21] = cups,
}

-- A long hem covers the whole elastic. Recess just the tip or the blouse edges on the finer cuts.
local function fitBriefs(look, family, targets)
    if (look.vest or 1) > 1 or not Pieces.midriff(look.top or 1) then
        targets.underShirt, targets.backEase = 1, 0
    elseif family == "briefs" or family == "service" or family == "backbord" then
        if look.top == 4 then targets.underPoint = 1 end
        if look.top == 50 then targets.underShirt = 0.25 end
    end
end

-- Slot 17 requires a dedicated mask for the whole upper body. Only the last skin part receives legwear.
function Underwear.fit(look, add, parts, targets, animated, lowerSkin, top, bottom, studioMask)
    local separate = not top and ((look.top or 1) > 1 or (look.vest or 1) > 1)
    local swim = Pieces.pairs[look.swimTop]
    local bathing = swim and swim > 1
    local under = separate and (bathing or (look.bra or 1) > 1 and look.bra ~= 17)
    if not top and not bottom and not under then return end
    local mannequin = top and not bathing and look.bra == 17
    local mask = mannequin and assert(studioMask and studioMask(), "The stylised torso needs a tattoo mask")
    local skin = (bottom or top and not mannequin) and lowerSkin()
    local body = bodies[look.body]
    local shape = look.build .. look.fitness

    local function exposed(name, fit, stencil, family)
        local key = Torso.key(body, name, fit, targets)
        local mesh = meshes[key] or library(body, family):part(name, targets, animated)
        meshes[key] = mesh
        local part = {mesh = mesh, texture = stencil or skin, kind = stencil and 17 or 1,
                      color = parts[1].color, variant = 0, transparent = false}
        parts[#parts + 1] = part
        return part
    end

    local function wear(slot, fit, family)
        local dye = Fabrics.palette[look[slot .. "Color"] or 1]
        local cloth = add(slot .. look[slot], Fabrics.texture, 15, dye, fit, library(body, family))
        cloth.variant = look[slot .. "Print"] or 1
    end

    local shirt, back = targets.underShirt, targets.backEase
    targets.underShirt = (top or separate) and 0 or 1
    targets.backEase = (top and not bottom or separate) and 1 or 0
    local fit = shape .. targets.underShirt .. targets.backEase
    if top or under then
        if bathing then
            if top then targets.opening = Swimwear.openings[swim] end
            targets.underShirt = under and 1 or 0
            Swimwear.half(look, add, "swimTop", fit .. targets.underShirt, top and skin, parts[1].color)
            targets.underShirt = 0
        else
            local family = braPacks[look.bra]
            if top then targets.opening = Underwear.openings[look.bra] end
            if not mannequin then wear("bra", fit, family) end
            if top then
                exposed("torso" .. look.bra, fit, mask, family)
                exposed("arms", shape, mask)
            end
        end
        if top and not bottom then exposed(Underwear.waist(look), fit, mask) end
    end
    if bottom and separate and look.top == 50 then
        targets.backEase = 0
        fit = shape .. targets.underShirt .. targets.backEase
    end
    local legs
    if bottom and Stockings.tights(look) then
        legs = Stockings.waist(look, add, fit, skin, parts[1].color)
    elseif bottom and (look.swimBottom or 1) > 1 then
        legs, parts.lapRest = Swimwear.half(look, add, "swimBottom", fit, skin, parts[1].color)
    elseif bottom then
        local family = briefPacks[look.briefs]
        local point = targets.underPoint
        if separate then
            fitBriefs(look, family, targets)
            fit = shape .. targets.underShirt .. targets.backEase .. (targets.underPoint or "")
        end
        exposed("waist" .. look.briefs, fit, mask, family)
        wear("briefs", fit, family)
        legs = exposed("legs" .. look.briefs, fit, nil, family)
        targets.underPoint = point
    end
    targets.underShirt, targets.backEase = shirt, back
    return legs
end

return Underwear
