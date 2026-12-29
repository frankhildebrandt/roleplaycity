local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Tailoring = require("games.linden.character.tailoring")
local Pieces = require("games.linden.character.separates")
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
}

-- Match the resting hands to the gathered denim and the crossed knee straps.
local lapPitch = {[12] = 0.090, [55] = 0.058, [63] = 0.112}

local cropped = {
    [2] = true, [3] = true, [4] = true, [6] = true, [7] = true, [8] = true,
    [13] = true, [16] = true, [19] = true, [24] = true,
    [36] = true, [38] = true, [39] = true, [40] = true, [41] = true, [47] = true,
    [51] = true, [52] = true, [59] = true,
}

-- The original shorts share their mesh numbers with two saved two-layer trousers.
local function library(look, body, slot)
    local cut = look[slot]
    if slot == "shorts" and Pieces.over[cut] then
        return Tailoring.rig(look.body), slot, Pieces.over[cut]
    end
    local name = body
    if cut >= 65 or slot == "shorts" and cut >= 9 then name = "kaje-" .. body
    elseif slot == "shorts" and cut >= 7 then name = "service-" .. body
    elseif slot == "shorts" or cut >= 61 then name = "yard-" .. body
    elseif cut >= 51 then name = "night-" .. body
    elseif cut >= 25 then name = "extra-" .. body end
    if not rigs[name] then rigs[name] = Rig.new("assets/characters/bottoms-" .. name .. ".glb") end
    return rigs[name], slot == "shorts" and "overShorts" or slot, cut
end

-- A separate top or a visible bra uses the curved back of the shared waist.
function Bottoms.backEase(look)
    local top = look.top or 1
    if top > 1 or look.outfit == 8 and ((look.bra or 1) > 1 or (look.swimTop or 1) > 1 or (look.vest or 1) > 1) then return 1 end
    return 0
end

-- Match the exposed skin to the actual hem. Fitted tights can continue below outer shorts.
local function fit(look, add, parts, targets, animated, lowerSkin, over, covered)
    local slot = over and "shorts" or "bottom"
    local body, shape = bodies[look.body], look.build .. look.fitness
    local rig, prefix, cut = library(look, body, slot)
    local back, shirt = targets.backEase, targets.underShirt
    targets.backEase = Bottoms.backEase(look)
    targets.underShirt = 1 - targets.backEase
    local color = Fabrics.palette[look[slot .. "Color"] or 1]
    local cloth = add(prefix .. cut, Fabrics.texture, 15, color, shape .. targets.backEase, rig)
    targets.backEase, targets.underShirt = back, shirt
    cloth.variant = look[slot .. "Print"] or 1
    if over and cut == 9 then cloth.variant = cloth.variant + Fabrics.finish.satin end
    if covered or not over and not cropped[cut] then return end

    local name = prefix .. "Legs" .. cut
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
        local long = look.shorts == 3 or look.shorts == 5
        local lined = Pieces.fitted(look.bottom) and not (long and look.bottom == 7)
        local legs = fit(look, add, parts, targets, animated, lowerSkin, true, lined)
        if not lined then return legs end
    end
    if look.bottom ~= 1 and Bottoms.names[look.bottom] then
        local pitch = lapPitch[look.bottom]
        if pitch then parts.lapRest = {pitch = pitch} end
        return fit(look, add, parts, targets, animated, lowerSkin)
    end
end

return Bottoms
