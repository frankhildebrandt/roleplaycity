local Backstage = require("games.linden.character.backstage")
local Bottoms = require("games.linden.character.bottoms")
local Fabrics = require("games.linden.character.fabrics")
local Pieces = require("games.linden.character.separates")
local Tops = require("games.linden.character.tops")
local Underwear = require("games.linden.character.underwear")
local Belts = {}
local bodies, rigs = {"male", "female"}, {}

Belts.names = {
    "Ohne Gürtel",
    "Kernleder", "Feinriemen", "Doppeldorn", "Westernmedaillon", "Flechtleder",
    "Rollschnalle", "Ösenband", "Pyramidennieten", "Doppelriemen", "Gliederkette",
    "Segeltuch", "Sprintclip", "Koppel", "Werkzeuggurt", "Laufgurt",
    "Wickelschärpe", "Quastenkordel", "Art déco", "Schnürmieder", "Mond und Sterne",
    "Hammerbügel", "Kesselring", "Stoßnaht", "Doppelfach", "Onyxspange",
    "Knopfkette", "Zehn nach Zehn · Taschenuhr",
    "Sendeschluss · Funkgurt", "Seilschaft · Karabinergurt",
    "Zugabe · Kummerbund", "Kontur · Barbiergurt",
}
require("games.linden.character.accessories.klint.labels")(Belts.names, "belt")

-- Surface 18 shares the two dyes, leather gloss, brushed metal and woven grain of the footwear.
local function finish(cut)
    if cut == 36 or cut == 40 or cut >= 44 and cut <= 45 or cut == 47 or cut >= 51 and cut <= 53 then return 2 end
    if cut == 42 or cut == 43 then return 7 end
    if cut >= 12 and cut <= 18 or cut == 24 or cut == 25 or cut >= 29 and cut <= 31 then return 2 end
    if cut == 6 or cut == 7 then return 7 end
    return 9
end

local low = {[12] = true, [13] = true, [16] = true, [17] = true}
local high = {[5] = true, [6] = true, [7] = true, [20] = true, [21] = true, [23] = true, [24] = true}

-- Match the lining selected by Bottoms for a legacy shirt or a closed coat.
local function tucked(look)
    if (look.top or 1) > 1 then return false end
    return look.outfit ~= 8 or (look.bra or 1) == 1 and (look.swimTop or 1) == 1 and (look.vest or 1) == 1
end

-- Clear built-in fasteners without changing the saved rise of earlier belts.
local fasteners = {
    [33] = "overSash", [54] = "lowLoops", [55] = "lowLoops",
    [56] = "overDrape", [58] = "overSash", [59] = "overChain",
}

-- Overshorts take priority over the waistband of the trousers beneath them.
local function waist(look)
    local cut = look.bottom
    if (look.shorts or 1) > 1 and Pieces.shorts[look.shorts] then
        cut = Pieces.over[look.shorts] or 7
    end
    if (look.skirt or 1) > 1 then cut = 14 end
    local trousers = look.trousers or look.outfit or 8
    local modern = cut ~= 1 and Bottoms.names[cut]
    if not modern and (trousers < 1 or trousers > 7) then return end
    if tucked(look) then return "belt", "underShirt" end
    if modern and look.belt >= 31 then
        if look.shorts == 9 and cut == 7 then return "belt", "overBoxers" end
        if cut >= 25 and cut <= 60 or cut >= 65 and cut <= 70 then return "belt", fasteners[cut] or "overLoops" end
    end
    if modern then return "belt", low[cut] and "lowRise" or high[cut] and "highRise" or nil end
    local name = Underwear.waist({trousers = trousers})
    return "beltClassic", name ~= "waistDenim" and name or nil
end

-- Leave the buckle visible inside an open jacket and tuck the raised tool pouch behind the lapel.
local function cover(look, key)
    if key == "underShirt" then return end
    if Tops.overWaist(look) then return "underTop" end
    if look.belt == 32 and ((look.coat or 1) > 1 or (look.jacket or 1) > 1) then return "stowTools" end
end

-- The wardrobe owns the mesh cache. Only a different waist, layer or body needs another fit.
function Belts.fit(look, add, parts, targets, animated)
    local cut = look.belt
    if cut == 1 or not Belts.names[cut] then return end
    local prefix, key = waist(look)
    if not prefix then return end
    local body = bodies[look.body]
    local pack = cut >= 33 and "klint-" or cut >= 31 and "kaizeug-" or cut >= 29 and "hakenort-" or cut >= 27 and "vintage-"
        or cut >= 22 and "quarter-" or ""
    pack = pack .. body
    rigs[pack] = rigs[pack] or Backstage.open("assets/characters/belts-" .. pack .. ".glb")
    local layer = cover(look, key)
    local shape = look.build .. look.fitness .. (key or "") .. (layer or "")
        .. (Tops.snug(look) and "snug" or "")
    local before, top, tools = targets[key], targets.underTop, targets.stowTools
    if key then targets[key] = 1 end
    targets.underTop, targets.snugWaist = layer == "underTop" and 1 or 0, Tops.snug(look)
    if layer == "stowTools" then targets.stowTools = 1 end
    local color = Fabrics.palette[look.beltColor] or Fabrics.palette[6]
    local belt = add(prefix .. cut, Fabrics.texture, 18, color, shape, rigs[pack])
    if key then targets[key] = before end
    targets.underTop, targets.stowTools, targets.snugWaist = top, tools, nil
    belt.accent, belt.variant = Fabrics.palette[look.buckleColor] or Fabrics.palette[2], finish(cut)
end

return Belts
