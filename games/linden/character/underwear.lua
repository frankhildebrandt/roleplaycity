local Backstage = require("games.linden.character.backstage")
local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Materials = require("games.linden.character.materials")
local Pieces = require("games.linden.character.separates")
local Swimwear = require("games.linden.character.swimwear")
local Stockings = require("games.linden.character.stockings")
local Atelier = require("games.linden.character.atelier")
local Corvane = require("games.linden.character.corvane")
local Tailoring = require("games.linden.character.tailoring")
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

-- Each Klint pack pairs fifteen tops with fifteen bottoms on both rigs.
for _, item in ipairs(require("games.linden.character.klint.underwear")) do
    local name, _, cut = unpack(item)
    if cut.bra then
        Underwear.bras[cut.bra] = name
        braPacks[cut.bra] = "klint" .. (1 + math.floor((cut.bra - 28) / 15))
    else
        Underwear.briefs[cut.briefs] = name
        briefPacks[cut.briefs] = "klint" .. (1 + math.floor((cut.briefs - 42) / 15))
    end
end

for id, name in pairs(Atelier.bras) do Underwear.bras[id], braPacks[id] = name, "atelier" end
for id, name in pairs(Atelier.briefs) do Underwear.briefs[id], briefPacks[id] = name, "atelier" end
Corvane.extend("bra", "name", Underwear.bras)
Corvane.extend("briefs", "name", Underwear.briefs)
Corvane.extend("bra", "pack", braPacks)
Corvane.extend("briefs", "pack", briefPacks)

-- Only load the selected collection. Arms and waist bridges stay on the original rig.
local function library(body, family)
    local pack = (family and family .. "-" or "") .. body
    if not pack:match("^corvane") then pack = "underwear-" .. pack end
    rigs[pack] = rigs[pack] or Backstage.open("assets/characters/" .. pack .. ".glb")
    return rigs[pack]
end

-- Return the collection that holds a cut. Without a cut, the original rig has the arms.
function Underwear.library(body, slot, cut)
    local packs = slot == "bra" and braPacks or briefPacks
    return library(bodies[body], cut and packs[cut])
end

-- All closed knits share the original compression sock's toe box when worn without shoes.
function Underwear.stockingFeet(look, add, skin, tone, tucked)
    local shape = look.build .. look.fitness .. tucked
    return add("stockingFeet27", skin, 1, tone, shape, library(bodies[look.body], "service"))
end

-- Metres from the shoulder down to the end of each neckline. The stylised torso follows both sides independently.
local cups = Torso.cups
Underwear.openings = {
    [2] = 0.072, [4] = cups, [5] = cups, [6] = cups, [7] = cups, [9] = 0.081, [10] = cups,
    [12] = cups, [14] = cups, [15] = cups, [16] = cups, [17] = cups, [18] = cups, [20] = cups, [21] = cups,
    [28] = 0.061, [29] = cups, [30] = cups, [31] = cups, [32] = cups, [33] = 0.072, [34] = cups,
    [35] = 0.0616, [36] = cups, [37] = cups, [39] = cups, [41] = 0.083,
    [54] = 0.0616, [57] = 0.0656, [58] = 0.082, [60] = cups, [61] = cups, [62] = cups, [63] = cups, [65] = 0.091, [66] = cups,
    [68] = cups, [69] = cups, [70] = cups, [71] = cups, [72] = 0.060,
    [73] = cups, [74] = cups, [75] = 0.077, [76] = cups, [77] = cups, [78] = cups, [79] = cups,
    [80] = cups, [81] = cups, [84] = 0.078, [88] = cups, [89] = cups, [92] = cups, [93] = cups,
    [94] = cups, [95] = cups, [97] = cups, [98] = cups, [99] = 0.0736, [100] = cups, [101] = cups, [102] = 0.092,
    [103] = cups, [104] = cups, [105] = cups, [106] = cups, [107] = cups, [108] = 0.060, [112] = cups,
}
Corvane.extend("bra", "opening", Underwear.openings)

-- Tell whether the belly shows, below a short hem or through open cloth.
function Underwear.bellyShows(look)
    local function open(slot)
        return (look[slot] or 1) == 1 or Materials.seeThrough(look, slot)
    end
    return open("vest") and (open("top") or Pieces.midriff(look.top))
end

-- Hems below this height above the pelvis touch the elastic of high briefs, in metres.
local reach = 0.12

-- Tell whether the hips roll in like a recessed waist, so that high briefs fit below a low hem or a long open shirt.
function Underwear.rolls(look, top)
    if (look.briefs or 1) < 22 or (look.swimBottom or 1) > 1 or Underwear.body(look) or Stockings.tights(look) then
        return false
    end
    if not Underwear.bellyShows(look) then return false end
    return (look.vest or 1) > 1 or not Pieces.midriff(look.top or 1) or top.mesh:hem() < reach
end

-- A long closed hem covers the whole elastic. Below every other hem briefs keep the shape they have without a top, or
-- roll in together with the skin of the upper body.
local function fitBriefs(look, top, targets)
    if Underwear.rolls(look, top) then
        targets.rolledWaist, targets.underShirt, targets.backEase = true, 0, 1
    elseif (look.vest or 1) > 1 or not Pieces.midriff(look.top or 1) then
        targets.underShirt, targets.backEase = 1, 0
    end
end

-- Ruffles, fringes and bows need room. Nothing may be worn over them.
local function loose(look, separate)
    return not separate and (look.coat or 1) == 1 and (look.jacket or 1) == 1
end

-- A one-piece keeps its lower half unless trousers or a skirt cover it. Those only show the cloth at the waist.
function Underwear.body(look)
    return (look.swimTop or 1) == 1 and Corvane.body(look.bra)
end

local bandeauMaps = setmetatable({}, {__mode = "k"})

-- Project a minimal matte bandeau top onto torsoBare so Standard mode keeps the exact sculpted breast shape.
local function minimalBandeau(skin, rig, name, key, targets, animated)
    if type(skin) ~= "userdata" then return skin end
    local cache = bandeauMaps[skin]
    if not cache then
        cache = setmetatable({}, {__mode = "v"})
        bandeauMaps[skin] = cache
    end
    local covered = cache[key]
    if not covered then
        local layers = {
            {rig = rig, name = name, dye = Fabrics.palette[3], cloth = false},
            {rig = rig, name = name, dye = Fabrics.palette[3], cloth = true, front = true, shape = "bandeau"},
        }
        covered = Backstage.line(skin, layers, targets, animated)
        cache[key] = covered
    end
    return covered
end

-- Bare upper-body mode: 1 = stylised (torsoBare + mask), 2 = default (body 1 natural, body 2 minimal bandeau on torsoBare),
-- 3 = natural (both torsoBare + skin). The tattoo studio always stays stylised on torso17.
Underwear.bareMode = 2

-- Return whether a bare upper body uses uncovered natural skin.
function Underwear.natural(look)
    if look.studio then return false end
    if Underwear.bareMode == 1 then return false end
    if Underwear.bareMode == 3 then return true end
    return look.body == 1
end

-- Only the last skin part receives legwear.
function Underwear.fit(look, add, parts, targets, animated, lowerSkin, top, bottom, studioMask)
    local separate = not top and ((look.top or 1) > 1 or (look.vest or 1) > 1)
    local swim = Swimwear.topCut(look.swimTop)
    local bathing = swim and swim > 1
    local under = separate and (bathing or (look.bra or 1) > 1 and look.bra ~= 17)
    if not top and not bottom and not under then return end
    local bare = top and not bathing and look.bra == 17
    -- Tattoo journals use the original face numbers of torso17 on both rigs.
    local fitted = bare and not look.studio and not targets.picking
    local mannequin = bare and (look.studio or Underwear.bareMode == 1)
    local minimal = fitted and Underwear.bareMode == 2 and look.body == 2
    local mask = mannequin and assert(studioMask and studioMask(), "The stylised torso needs a tattoo mask")
    local skin = (bottom or top and not mannequin) and lowerSkin()
    local body, onePiece = bodies[look.body], not bathing and Underwear.body(look)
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

    local function wear(slot, fit, family, finish)
        local rig, cut = library(body, family), look[finish]
        local function sew(name)
            local cloth = add(name, Fabrics.texture, 15, Fabrics.palette[look[finish .. "Color"] or 1], fit, rig)
            cloth.variant = look[finish .. "Print"] or 1
            return cloth
        end
        local cloth = sew(slot .. cut)
        local first = parts.worn[finish]
        if first then table.insert(first.rest, cloth) else cloth.rest, parts.worn[finish] = {}, cloth end
        if finish == "bra" and onePiece then parts.worn.bra[slot] = true end
        if loose(look, separate) and rig:has(slot .. "Trim" .. cut) then sew(slot .. "Trim" .. cut) end
    end

    local shirt, back = targets.underShirt, targets.backEase
    targets.underShirt = (top or separate) and 0 or 1
    targets.backEase = (top and not bottom or separate) and 1 or 0
    local fit = shape .. targets.underShirt .. targets.backEase
    if top or under then
        if bathing then
            if top then targets.opening = Swimwear.openings[swim] end
            targets.underShirt = under and 1 or 0
            Swimwear.half(look, add, parts, "swimTop", fit .. targets.underShirt, top and skin, parts[1].color)
            targets.underShirt = 0
        elseif top and Materials.studioCover(look) then
            local cover = Materials.linings.ChestCover[look.braChestCover]
            local dye = Fabrics.palette[look.braColor or 1]
            local cloth = add("swimTop" .. cover.cut, Fabrics.texture, 15, dye, fit, Tailoring.rig(look.body))
            cloth.variant = look.braPrint or 1
            parts.worn.bra = cloth
            exposed("torso17", fit, nil)
            exposed("arms", shape, nil)
        else
            local family = braPacks[look.bra]
            if top then targets.opening = Underwear.openings[look.bra] end
            if not bare then wear("bra", fit, family, "bra") end
            if top then
                if fitted and look.body == 2 then
                    local bust, lift = targets.bust or 0, targets.neckline or 0
                    local large = math.max(0, math.min(1, bust))
                    targets.bustSmall = math.max(0, math.min(1, -bust))
                    targets.bustLarge = large
                    targets.bustFull = math.max(0, math.min(1, (bust - 1) * 1.5))
                    targets.bustLift = (0.4 + 0.6 * large) * math.max(0, math.min(1, lift))
                    targets.sculpted = 1
                    local chest = exposed("torsoBare", fit, mask, family)
                    if minimal then
                        chest.texture = minimalBandeau(skin, library(body, family), "torsoBare",
                            Torso.key(body, "torsoBare", fit, targets), targets, animated)
                        chest.variant = -128
                    end
                    targets.bustSmall, targets.bustLarge, targets.bustFull, targets.bustLift = nil, nil, nil, nil
                else
                    exposed(fitted and "torsoBare" or "torso" .. look.bra, fit, mask, family)
                end
                exposed("arms", shape, mask)
            end
        end
        if top and not bottom and not onePiece then parts.waist = exposed(Underwear.waist(look), fit, mask) end
        if onePiece and not bottom then
            local bridge = add("body" .. Underwear.waist(look), Fabrics.texture, 15,
                Fabrics.palette[look.braColor or 1], fit, library(body, "corvane-waist"))
            bridge.variant = look.braPrint or 1
            table.insert(parts.worn.bra.rest, bridge)
        end
    end
    if bottom and separate and look.top == 50 then
        targets.backEase = 0
        fit = shape .. targets.underShirt .. targets.backEase
    end
    local legs
    if bottom and not onePiece and Stockings.tights(look) then
        legs = Stockings.waist(look, add, fit, skin, parts[1].color)
    elseif bottom and not onePiece and (look.swimBottom or 1) > 1 then
        legs, parts.lapRest = Swimwear.half(look, add, parts, "swimBottom", fit, skin, parts[1].color)
    elseif bottom then
        local slot = onePiece and "bra" or "briefs"
        local cut, family = look[slot], (onePiece and braPacks or briefPacks)[look[slot]]
        if separate then
            fitBriefs(look, parts.worn.top, targets)
            fit = shape .. targets.underShirt .. targets.backEase .. (targets.rolledWaist and "rolled" or "")
        end
        -- Bodies and briefs count separately, so the key tells two lower halves with one number apart.
        fit = fit .. slot
        if not onePiece or library(body, family):has("waist" .. cut) then exposed("waist" .. cut, fit, mask, family) end
        wear("briefs", fit, family, slot)
        legs = exposed("legs" .. cut, fit, nil, family)
    end
    if bottom then
        parts.hips = {underShirt = targets.underShirt, backEase = targets.backEase, rolled = targets.rolledWaist}
    end
    targets.underShirt, targets.backEase, targets.rolledWaist, targets.sculpted = shirt, back, nil, nil
    return legs
end

return Underwear
