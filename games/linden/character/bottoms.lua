local Backstage = require("games.linden.character.backstage")
local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Tailoring = require("games.linden.character.tailoring")
local Pieces = require("games.linden.character.separates")
local Tops = require("games.linden.character.tops")
local Corvane = require("games.linden.character.corvane")
local Bottoms = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Saved indices are shared by both adult rigs. Slot one keeps the original trousers.
Bottoms.names = {
    "Ohne Überhose", "Sprintshorts", "Trailshorts", "Laufshorts · Doppellage",
    "Laufleggings", "Capri-Leggings", "Radlerhose", "Basketballshorts",
    "Aufwärmhose", "Trainingshose", "Jogginghose", "Baggy-Jeans",
    "Skate-Bermudas", "Cargohose", "Parachute-Hose", "Bandana-Shorts",
    "Shorts über Leggings", "Montagehose", "Malerbermudas", "Zunfthose",
    "Drapierte Hose", "Schlaghose", "Pluderhose", "Fächer-Culotte",
    "Mom-Jeans", "Straight-Jeans", "Slim-Jeans", "Bootcut-Jeans", "Flare-Jeans",
    "Bundfaltenhose", "Chino", "Marlenehose", "Paperbag-Hose", "Palazzo-Hose",
    "Cargo-Jogger", "Cargo-Bermudas", "Zip-off-Cargohose", "Leinen-Culotte", "Jeansshorts",
    "Bundfaltenshorts", "Leinenbermudas", "Carpenter-Jeans", "Warnschutzhose", "Matrosenhose",
    "Reithose", "Barrel-Jeans", "Caprihose", "Patchwork-Jeans", "Schnürhose", "Puddle-Jeans",
    "Fransen-Hotpants", "Korsettshorts", "Rocker-Schnürhose", "Cutout-Hüfthose", "Rave-Baggy",
    "Fächer-Palazzo", "Bikerhose", "Smokinghose", "Ketten-Shorts", "Volant-Schlaghose",
    "Fundbüro · Flickjeans", "Drahtbruch · Punkröhre", "Hinterhof · Crew-Baggy", "Nebenweg · Zip-Cargo",
    "Nassfang · Ölhose", "Sturmboje · Rettungshose", "Drahtfunk · Bundfalte",
    "Gratweg · Gamaschenhose", "Sprühfach · Malerhose", "Zollsiegel · Einsatzcargo",
    "Kontobuch · Anzughose", "Doppelsatz · Bundfaltenhose", "Schlusskurs · Gurkhahose",
    "Logenplatz · Galonhose", "Bleisatz · Fischschwanzbund", "Fernbrief · Reisechino",
    "Krachprobe · Schnallenröhre", "Abstand · Bikerjeans", "Fehldruck · Flickenschlag",
    "Sicherung · Riemencargo", "Unterführung · Skatejeans", "Kurbelsatz · Fahrradjeans",
    "Poolrand · Doppelknie", "Freifall · Ballonhose",
    "Vorschot · Deckhose", "Landgang · Klapphose", "Spundwand · Schweißerhose",
    "Maßwerk · Zimmermannshose", "Lackspur · Mechanikerhose", "Schleusentor · Regenhose",
    "Chaussee · Umschlagchino", "Strandhafer · Leinenhose", "Überhang · Kletterhose",
    "Spitzkehre · Jogger", "Seitenwind · Windhose", "Sattelholz · Westernjeans",
    [173] = "Nachtfahrt · Fransenshorts",
    [174] = "Goldöse · High Waist",
    [175] = "Zündfunke · Rissjeans",
    [176] = "Tiefgang · Baggy mit Boxershorts",
    [177] = "Picknick · Jeansmini mit Gürtel",
    [198] = "Sperrstunde · Lederhose",
    [199] = "Glutherz · Weite Herzjeans",
}
for _, item in ipairs(require("games.linden.character.klint.bottoms")) do
    local cut = item[3].bottom
    if cut then Bottoms.names[cut] = item[1] end
end

Corvane.extend("bottom", "name", Bottoms.names)

local street = {[173] = "streetShorts", [174] = "streetJeans", [175] = "streetRipped",
                [176] = "streetLow", [177] = "streetMini", [198] = "streetHide", [199] = "streetHearts"}

-- Shoulder pitch in radians at the seated contact between the hand and the visible thigh.
local lapPitch = {
    [12] = 0.090, [55] = 0.058, [63] = 0.112,
    [71] = 0.060, [72] = 0.120, [73] = 0.090, [74] = 0.075, [75] = 0.135, [76] = 0.055,
    [77] = 0.015, [78] = 0.045, [79] = 0.030, [80] = 0.035, [81] = 0.030, [82] = 0.075,
    [83] = 0.030, [84] = 0.030, [85] = 0.075, [86] = 0.060, [87] = 0.030, [88] = 0.045,
    [89] = 0.080, [90] = 0.125, [91] = 0.065, [92] = 0.030, [93] = 0.105, [94] = 0.115,
    [95] = 0.100, [96] = 0.030,
}
local shortsPitch = {
    male = {[10] = 0.130, [11] = 0.030, [12] = 0.030, [13] = 0.025, [14] = 0.005, [15] = 0.015},
    female = {[10] = 0.090, [11] = -0.010, [12] = -0.010, [13] = -0.015, [14] = -0.015, [15] = 0.050},
}

local cropped = {
    [173] = true, [175] = true, [177] = true,
    [2] = true, [3] = true, [4] = true, [6] = true, [7] = true, [8] = true,
    [13] = true, [16] = true, [19] = true, [24] = true,
    [36] = true, [38] = true, [39] = true, [40] = true, [41] = true, [47] = true,
    [51] = true, [52] = true, [59] = true,
    [102] = true, [110] = true, [113] = true, [115] = true, [117] = true, [121] = true, [123] = true,
    [132] = true, [133] = true, [134] = true, [136] = true, [139] = true, [140] = true,
    [142] = true, [144] = true, [147] = true, [151] = true, [153] = true, [157] = true, [158] = true,
    [160] = true, [161] = true, [162] = true, [163] = true, [172] = true,
}

Corvane.extend("bottom", "lapPitch", lapPitch)
Corvane.extend("bottom", "cropped", cropped)

-- The original shorts share their mesh numbers with two saved two-layer trousers.
local function library(look, body, slot)
    local cut = look[slot]
    if street[cut] then
        return Tailoring.rig(look.body, cut == 199 and "street-hearts" or "street-bottoms"), "street", cut
    end
    if slot == "shorts" and Pieces.over[cut] then
        return Tailoring.rig(look.body), slot, Pieces.over[cut]
    end
    if slot == "bottom" and Corvane.cuts.bottom[cut] then
        return Tailoring.rig(look.body, Corvane.cuts.bottom[cut].pack), slot, cut
    end
    local name = body
    if cut >= 97 then name = "klint-" .. (1 + math.floor((cut - 97) / 19)) .. "-" .. body
    elseif cut >= 71 or slot == "shorts" and cut >= 10 then name = "sielkante-" .. body
    elseif cut >= 65 or slot == "shorts" and cut >= 9 then name = "kaje-" .. body
    elseif slot == "shorts" and cut >= 7 then name = "service-" .. body
    elseif slot == "shorts" or cut >= 61 then name = "yard-" .. body
    elseif cut >= 51 then name = "night-" .. body
    elseif cut >= 25 then name = "extra-" .. body end
    if not rigs[name] then rigs[name] = Backstage.open("assets/characters/bottoms-" .. name .. ".glb") end
    return rigs[name], slot == "shorts" and "overShorts" or slot, cut
end

-- Recess the two waist layers equally under the close running jersey and keep cropped tops tucked.
function Bottoms.backEase(look)
    local top = look.top or 1
    if top == 223 and look.bottom == 173 then return 0.72 end
    if top == 18 and (look.shorts or 1) >= 10 then return 0.5 end
    if top > 1 or look.outfit == 8 and ((look.bra or 1) > 1 or (look.swimTop or 1) > 1 or (look.vest or 1) > 1) then return 1 end
    return 0
end

-- Match the exposed skin to the actual hem. Fitted tights can continue below outer shorts.
-- Recess gathers, bows and buckles under every top that hangs over the waistband.
local function fit(look, add, parts, targets, animated, lowerSkin, over, covered)
    local slot = over and "shorts" or "bottom"
    local body, shape = bodies[look.body], look.build .. look.fitness
    local rig, prefix, cut = library(look, body, slot)
    local pitch = (over and shortsPitch[body] or lapPitch)[look[slot]]
    if pitch then
        if look.body == 2 and cut >= 71 then pitch = pitch - 0.040 end
        parts.lapRest = {pitch = pitch}
    end
    local back, shirt = targets.backEase, targets.underShirt
    targets.backEase = Bottoms.backEase(look)
    targets.underShirt = 1 - targets.backEase
    targets.overWaist, targets.snugWaist, targets.trousers = Tops.overWaist(look), Tops.snug(look), true
    local color = Fabrics.palette[look[slot .. "Color"] or 1]
    local waist = shape .. targets.backEase .. (targets.overWaist and "flat" or targets.snugWaist and "snug" or "")
    local name = street[cut] or prefix .. cut
    local cloth = add(name, Fabrics.texture, 15, color, waist, rig)
    targets.trousers = nil
    parts.worn[slot] = cloth
    if cut == 173 then
        add(name .. "Pockets", Fabrics.texture, 15, 0xf6f3eb, waist, rig).variant = 1
    elseif cut == 176 or cut == 177 then
        if cut == 176 then
            local boxers = add(name .. "Boxers", Fabrics.texture, 15, 0xfffcf6, waist, rig)
            boxers.variant = Fabrics.style(look.boxerPattern, 45)
        end
        add(name .. "Belt", Fabrics.texture, 15, 0x24232b, waist, rig).variant = Fabrics.style(1, 44)
    end
    targets.backEase, targets.underShirt, targets.overWaist, targets.snugWaist = back, shirt, nil, nil
    cloth.variant = over and (look.shortsPrint or 1) or Tailoring.cloth(look, slot)
    if street[cut] then
        cloth.variant = Fabrics.style(cloth.variant, cut == 199 and 50 or cut == 198 and Fabrics.hide or 43)
    end
    if over and cut == 9 then cloth.variant = cloth.variant + Fabrics.finish.satin end
    if covered or not over and not cropped[cut] then return end

    name = street[cut] and name .. "Legs" or prefix .. "Legs" .. cut
    local key = Torso.key(body, name, shape, targets)
    local mesh = meshes[key] or rig:part(name, targets, animated)
    meshes[key] = mesh
    local legs = {mesh = mesh, texture = lowerSkin(), kind = 1, color = parts[1].color, variant = 0, transparent = false}
    parts[#parts + 1] = legs
    return legs
end

-- The longer shorts fully cover the cycling cut, so its mesh can be omitted until they come off.
function Bottoms.fit(look, add, parts, targets, animated, lowerSkin)
    if (look.shorts or 1) > 1 and Pieces.shorts[look.shorts] then
        local long = look.shorts == 3 or look.shorts == 5 or look.shorts == 11
        local lined = Pieces.fitted(look.bottom) and not (long and look.bottom == 7)
        local legs = fit(look, add, parts, targets, animated, lowerSkin, true, lined)
        if not lined then return legs end
    end
    if look.bottom ~= 1 and Bottoms.names[look.bottom] then
        return fit(look, add, parts, targets, animated, lowerSkin)
    end
end

return Bottoms
