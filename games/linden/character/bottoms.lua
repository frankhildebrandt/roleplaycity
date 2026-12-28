local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Bottoms = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Saved indices are shared by both adult rigs. Slot one keeps the original trousers.
Bottoms.names = {
    "Standardhose", "Sprintshorts", "Trailshorts", "Laufshorts · Doppellage",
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
    if look.jacket ~= 1 or (look.coat or 1) ~= 1 then return 0 end
    local top = look.top or 1
    if top > 1 or top == 1 and look.outfit == 8 and (look.bra or 1) > 1 then return 1 end
    return 0
end

-- Return only the exposed leg mesh for stockings. Long cuts meet the tucked footwear directly.
function Bottoms.fit(look, add, parts, targets, animated, lowerSkin)
    local cut = look.bottom
    if cut == 1 or not Bottoms.names[cut] then return end
    local body, shape = bodies[look.body], look.build .. look.fitness
    rigs[body] = rigs[body] or Rig.new("assets/characters/bottoms-" .. body .. ".glb")
    local rig, back, shirt = rigs[body], targets.backEase, targets.underShirt
    targets.backEase = backEase(look)
    targets.underShirt = 1 - targets.backEase
    local fit = shape .. targets.backEase
    local cloth = add("bottom" .. cut, Fabrics.texture, 15, Fabrics.palette[look.bottomColor], fit, rig)
    targets.backEase, targets.underShirt = back, shirt
    cloth.variant = look.bottomPrint
    if not cropped[cut] then return end

    local name = "bottomLegs" .. cut
    local key = Torso.key(body, name, shape, targets)
    local mesh = meshes[key] or rig:part(name, targets, animated)
    meshes[key] = mesh
    local legs = {mesh = mesh, texture = lowerSkin(), kind = 1, color = parts[1].color, variant = 0, transparent = false}
    parts[#parts + 1] = legs
    return legs
end

return Bottoms
