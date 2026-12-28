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
}

local cropped = {
    [2] = true, [3] = true, [4] = true, [6] = true, [7] = true, [8] = true,
    [13] = true, [16] = true, [19] = true, [24] = true,
}

-- A separate top or a visible bra uses the curved back of the shared waist.
local function backEase(look)
    local top = look.top or 1
    if top > 1 or look.outfit == 8 and ((look.bra or 1) > 1 or (look.swimTop or 1) > 1 or (look.vest or 1) > 1) then return 1 end
    return 0
end

-- Match the exposed skin to the actual hem. Fitted tights can continue below either pair of shorts.
local function fit(look, add, parts, targets, animated, lowerSkin, over, covered)
    local cut = over and Pieces.over[look.shorts] or look.bottom
    local slot = over and "shorts" or "bottom"
    local body, shape = bodies[look.body], look.build .. look.fitness
    if not over and not rigs[body] then rigs[body] = Rig.new("assets/characters/bottoms-" .. body .. ".glb") end
    local rig = over and Tailoring.rig(look.body) or rigs[body]
    local back, shirt = targets.backEase, targets.underShirt
    targets.backEase = backEase(look)
    targets.underShirt = 1 - targets.backEase
    local color = Fabrics.palette[look[slot .. "Color"] or 1]
    local cloth = add(slot .. cut, Fabrics.texture, 15, color, shape .. targets.backEase, rig)
    targets.backEase, targets.underShirt = back, shirt
    cloth.variant = look[slot .. "Print"] or 1
    if covered or not over and not cropped[cut] then return end

    local name = slot .. "Legs" .. cut
    local key = Torso.key(body, name, shape, targets)
    local mesh = meshes[key] or rig:part(name, targets, animated)
    meshes[key] = mesh
    local legs = {mesh = mesh, texture = lowerSkin(), kind = 1, color = parts[1].color, variant = 0, transparent = false}
    parts[#parts + 1] = legs
    return legs
end

-- The longer shorts fully cover the cycling cut, so its mesh can be omitted until they come off.
function Bottoms.fit(look, add, parts, targets, animated, lowerSkin)
    if (look.shorts or 1) > 1 then
        local lined = Pieces.fitted(look.bottom) and not (look.shorts == 3 and look.bottom == 7)
        local legs = fit(look, add, parts, targets, animated, lowerSkin, true, lined)
        if not lined then return legs end
    end
    if look.bottom ~= 1 and Bottoms.names[look.bottom] then
        return fit(look, add, parts, targets, animated, lowerSkin)
    end
end

return Bottoms
