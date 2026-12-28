local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Dresses = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Saved characters use these indices. Keep them in sync with the baked cuts.
Dresses.names = {
    "Kein Kleid", "A-Linie", "Etuikleid", "Wickelkleid", "Sommerträger", "Hemdblusenkleid",
    "Tennismini", "Stufenkleid", "Abendrobe", "Strickkleid", "Matrosenkleid", "Cocktailkleid",
    "Schürzenkleid", "Kaftan", "Ballkleid", "Polokleid",
    "Gothic-Schnürkleid", "Punk-Mini", "Trachtenkleid", "Fächerrobe",
    "Herzrobe", "Karree-Mini", "Raffkleid", "Reverskleid",
}

-- Metres from the shoulder down to the end of each low neckline.
Dresses.openings = {[21] = 0.109, [22] = 0.083, [23] = 0.107, [24] = 0.120}

-- Expose the legs separately so hosiery can follow the same cut down to the shared ankle rings.
function Dresses.fit(look, add, parts, targets, animated, lowerSkin)
    local body, cut = bodies[look.body], look.dress
    if cut == 1 or not Dresses.names[cut] then return end
    rigs[body] = rigs[body] or Rig.new("assets/characters/dresses-" .. body .. ".glb")
    local rig, shape = rigs[body], look.build .. look.fitness
    targets.opening = Dresses.openings[cut]
    local fabric = add("dress" .. cut, Fabrics.texture, 15, Fabrics.palette[look.dressColor], shape, rig)
    fabric.variant = look.dressPrint
    add("danceShorts", Fabrics.texture, 15, fabric.color, shape, rig).variant = 1
    local texture, tone = lowerSkin(), parts[1].color
    local function skin(name)
        local key = Torso.key(body, name, shape, targets)
        local mesh = meshes[key] or rig:part(name, targets, animated)
        meshes[key] = mesh
        local part = {mesh = mesh, texture = texture, kind = 1, color = tone, variant = 0, transparent = false}
        parts[#parts + 1] = part
        return part
    end
    skin("dressTrim" .. cut)
    return skin("dressLegs")
end

return Dresses
