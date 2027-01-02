local Backstage = require("games.linden.character.backstage")
local Fabrics = require("games.linden.character.fabrics")
local Swimwear = require("games.linden.character.swimwear")
local Torso = require("games.linden.character.torso")
local Costumes = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Both rigs use the same saved numbers across the costume and coverall libraries.
Costumes.names = {
    "Kein Kostüm", "Matrosenanzug", "Freibeuter", "Harlekin", "Kürbisfest", "Uhrwerk",
    "Fjordfest", "Rabenfrack", "Waldgeist", "Korallenriff", "Sternwarte", "Eulenball",
    "Blütentanz", "Nordlicht", "Nachtfalter", "Drachenflug", "Bär", "Giraffe", "Pailletten-Einhorn",
    "Deckwache · Bordoverall", "Hubkolben · Werkoverall", "Zimmerklar · Serviceoverall", "Logenplatz · Smokingoverall",
    "Spülgang · Wasch-Overall", "Pollengold · Imkeranzug",
    "Kielnaht · Schweißeroverall", "Richtschnur · Zimmermann", "Passhöhe · Kombüsenkoch",
    "Stegruf · Rettungsdienst", "Auslaufrunde · Rennkombi", "Lichtfächer · Bühnenanzug",
    "Eilfach · Kurieranzug", "Reusengang · Wathose", "Bodengriff · Ringertrikot",
    "Betonwelle · Kapuzenoverall",
    "Abendebbe · Zipoverall",
}

Costumes.heads = {"Automatisch", "Ohne Tierkopf", Costumes.names[17], Costumes.names[18], Costumes.names[19]}
Costumes.headColors = {"Automatisch", unpack(Fabrics.colors)}
Costumes.suits = {[3] = 17, [4] = 18, [5] = 19}
-- A deep neckline lets necklaces rest on the skin.
Costumes.openings = {[36] = true}
-- The open tails in costumes/tails.py span both fabric colours and share the same heel clearance.
Costumes.tails = {[7] = true, [8] = true, [9] = true, [11] = true, [12] = true, [13] = true, [14] = true, [16] = true}
local natural = {[17] = 6, [18] = 7, [19] = 2}

-- Each cut has a preferred lining and an alternative for similar dyes.
local accents = {
    false, {2, 1}, {5, 6}, {3, 2}, {16, 7}, {7, 6}, {2, 6}, {9, 3}, {15, 16}, {10, 14},
    {7, 1}, {7, 6}, {10, 16}, {13, 14}, {7, 3}, {8, 3}, {2, 6}, {6, 7}, {13, 14},
    {24, 30}, {53, 30}, {2, 85}, {62, 23}, {24, 30}, {61, 30},
    {39, 30}, {2, 30}, {30, 2}, {24, 30}, {66, 30}, {61, 30}, {60, 30}, {32, 30}, {2, 30}, {80, 30},
    {38, 62},
}

-- The extended palette also has shades close to both accents. Use ivory on those dark fabrics.
local function lining(cut, dye)
    for _, index in ipairs(accents[cut]) do
        local color = Fabrics.palette[index]
        for shift = 0, 16, 8 do
            local a = bit.band(bit.rshift(color, shift), 255)
            local b = bit.band(bit.rshift(dye, shift), 255)
            if math.abs(a - b) >= 64 then return color end
        end
    end
    return Fabrics.palette[2]
end

-- Released swim outfits cover a saved costume. Layered swim pieces can stay underneath.
local function visible(look)
    return not look.duty and not look.studio and (look.swim == 1 or not Swimwear.names[look.swim])
end

-- A padded suit always includes its own hands and shoes, even with the hood removed.
function Costumes.mascot(look)
    return natural[look.costume] ~= nil and visible(look)
end

-- Older looks have no head slot and keep the original pairing.
function Costumes.head(look)
    if look.duty or look.studio then return end
    if (look.mascotHead or 1) == 1 then
        if Costumes.mascot(look) then return look.costume end
        return
    end
    return Costumes.suits[look.mascotHead]
end

-- Keep the saved glasses and face covering for when the mask comes off.
function Costumes.masked(look)
    return Costumes.head(look) ~= nil or (look.costume == 12 and visible(look))
end

local coveralls = {[24] = "coveralls-trade-", [25] = "coveralls-revier-"}
for cut = 26, 35 do coveralls[cut] = "coveralls-backbord-" end
coveralls[36] = "coveralls-street-"

-- A separate animal head always lives in the original library, even over a coverall.
local function library(look, coverall)
    local body = bodies[look.body]
    local family = coverall and (coveralls[look.costume] or "coveralls-") or "costumes-"
    local key = family .. body
    rigs[key] = rigs[key] or Backstage.open("assets/characters/" .. key .. ".glb")
    return rigs[key], look.build .. look.fitness, body
end

-- Keep the face free of prints. Embroidery, glints and mane colours stay legible on every dye.
local function animal(look, add, slot, cut, dye, targets)
    local rig, shape = library(look)
    local suit, head = slot ~= "Head", slot ~= "Body"
    local function plush(tag, color, variant)
        local fit = targets and tag == "Plush" and shape .. ":solo" or shape
        add("costume" .. slot .. tag .. cut, Fabrics.texture, 15, color, fit, rig).variant = variant or 1
    end
    if suit then plush("", dye, Fabrics.prints[look.costumePrint] and look.costumePrint) end
    plush("Accent", lining(cut, dye))
    if targets then targets.mascotSolo = 1 end
    plush("Plush", dye)
    if targets then targets.mascotSolo = nil end
    plush("Ink", 0x221626)
    if head or cut == 17 then plush("Milk", 0xfff8e9) end
    if head or cut ~= 18 then plush("Rose", cut == 19 and 0xff7dbc or 0xda4f54) end
    if suit or cut ~= 18 then plush("Gold", 0xffbf43) end
    if cut == 19 then
        plush("Sea", 0x35e6dc)
        plush("Iris", 0x9560ee)
    end
end

local function suitDye(look)
    return Fabrics.palette[look.costumeColor] or Fabrics.palette[1]
end

-- Slot one follows the suit, or uses chestnut, ochre or ivory on everyday clothes.
local function headDye(look, cut, suit)
    local dye = Fabrics.palette[(look.mascotColor or 1) - 1]
    return dye or suit or Fabrics.palette[natural[cut]]
end

-- A loose head includes a cloth neckline. The giraffe's long neck folds inward at the hem.
function Costumes.fitHead(look, add, targets)
    local cut = Costumes.head(look)
    if not cut then return end
    local suit = Costumes.mascot(look) and suitDye(look)
    local dye = headDye(look, cut, suit)
    if not suit then
        local rig, shape = library(look)
        add("costumeNeck", Fabrics.texture, 15, dye, shape, rig).variant = 1
    end
    animal(look, add, "Head", cut, dye, not suit and cut == 18 and targets)
end

-- A matching pair uses the original combined meshes and draw count.
function Costumes.fitMascot(look, add)
    local head = Costumes.head(look)
    if not head or not Costumes.mascot(look) then return end
    local suit = suitDye(look)
    local hood = headDye(look, head, suit)
    if head == look.costume and suit == hood then return animal(look, add, "", head, suit) end
    animal(look, add, "Body", look.costume, suit)
    animal(look, add, "Head", head, hood)
end

-- Only outfits with open cuffs leave legs for the stocking and footwear layers.
function Costumes.fit(look, add, parts, targets, animated, lowerSkin)
    local cut = look.costume
    if not accents[cut] or not visible(look) then return end
    local dye = suitDye(look)
    if natural[cut] then
        local fold = cut == 19 and not Costumes.head(look)
        return animal(look, add, "Body", cut, dye, fold and targets)
    end
    local coverall = cut >= 20
    local rig, shape, body = library(look, coverall)
    local pattern = Fabrics.prints[look.costumePrint] and look.costumePrint or 1
    local prefix = cut == 12 and Costumes.head(look) and "costumeBody" or "costume"
    add(prefix .. cut, Fabrics.texture, 15, dye, shape, rig).variant = pattern
    if Costumes.tails[cut] then parts.skirt, parts.border = #parts, #parts + 1 end
    add(prefix .. "Accent" .. cut, Fabrics.texture, 15, lining(cut, dye), shape, rig).variant = 1

    local texture = lowerSkin()
    local function skin(name)
        local key = Torso.key(body, name, shape, targets)
        local mesh = meshes[key] or rig:part(name, targets, animated)
        meshes[key] = mesh
        local part = {mesh = mesh, texture = texture, color = parts[1].color,
                      kind = 1, variant = 0, transparent = false}
        parts[#parts + 1] = part
        return part
    end
    skin("costumeTrim" .. cut)
    if not coverall or cut == 32 or cut == 34 then return skin("costumeLegs" .. cut) end
end

return Costumes
