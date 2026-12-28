local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Swimwear = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Save slots match the cut numbers in both swimwear libraries.
Swimwear.names = {
    "Keine Bademode", "Badeanzug", "Sportbadeanzug", "Asymmetrischer Badeanzug",
    "Triangel-Bikini", "Bandeau-Bikini", "Taillenbikini", "Sportbikini", "Retro-Bikini",
    "Tankini", "Badekleid", "Badehose mit Top", "Badeboxer mit Top", "Boardshorts mit Top",
    "Rashguard", "Neopren-Shorty", "Surfanzug", "Schnürbikini",
    "Triangel-Bikini · Knapp", "Bandeau-Bikini · Knapp",
}

-- Metres from the shoulder down to the end of each neckline. Closed and sports cuts stay plain.
local cups = Torso.cups
Swimwear.openings = {
    [2] = 0.085, [5] = cups, [6] = cups, [7] = cups, [9] = cups, [11] = 0.081,
    [18] = cups, [19] = cups, [20] = cups,
}

-- Use navy on light fabrics. Cooler piping distinguishes the two neoprene suits.
local light = {[2] = true, [5] = true, [7] = true, [10] = true, [13] = true, [15] = true}

-- Only the legs can receive stockings. Keep the rest of the exposed skin on the same tattoo atlas.
function Swimwear.fit(look, add, parts, targets, animated, lowerSkin)
    local cut = look.swim
    if cut == 1 or not Swimwear.names[cut] then return end
    local body = bodies[look.body]
    rigs[body] = rigs[body] or Rig.new("assets/characters/swimwear-" .. body .. ".glb")
    local rig, shape = rigs[body], look.build .. look.fitness
    targets.opening = Swimwear.openings[cut]
    local dye = Fabrics.palette[look.swimColor] or Fabrics.palette[1]
    local pattern = Fabrics.prints[look.swimPrint] and look.swimPrint or 1
    add("swim" .. cut, Fabrics.texture, 15, dye, shape, rig).variant = pattern
    local neoprene = cut == 16 or cut == 17
    local contrast = Fabrics.palette[light[look.swimColor] and 1 or neoprene and 13 or 2]
    add("swimEdge" .. cut, Fabrics.texture, 15, contrast, shape, rig).variant = 1

    local texture = lowerSkin()
    local function skin(name)
        local key = Torso.key(body, name, shape, targets)
        local mesh = meshes[key] or rig:part(name, targets, animated)
        meshes[key] = mesh
        local part = {mesh = mesh, texture = texture, color = parts[1].color, kind = 1, variant = 0, transparent = false}
        parts[#parts + 1] = part
        return part
    end
    skin("swimTrim" .. cut)
    return skin("swimLegs" .. cut)
end

return Swimwear
