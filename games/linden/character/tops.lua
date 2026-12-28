local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Underwear = require("games.linden.character.underwear")
local Pieces = require("games.linden.character.separates")
local Tailoring = require("games.linden.character.tailoring")
local Tops = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Saved cut numbers match the two adult libraries. Slot one keeps the original outfit.
Tops.names = {
    "Ohne Top", "Schnürkorsage", "Miederkorsage", "Goth-Korsage",
    "Matrosen-Crop", "Wickel-Crop", "One-Shoulder-Crop", "Bandeau",
    "Loop-Top", "Muskelshirt", "Racerback", "Fischerhemd",
    "Kapuzenweste", "Puffärmelbluse", "Schößchentop", "Glockenärmel",
    "Trikot", "Laufshirt", "Trainingsjacke",
    "V-Ausschnitt-Shirt", "U-Ausschnitt-Shirt", "Herzausschnitt-Top",
    "Wickelbluse", "Offenes Hemd", "Reversbluse",
    "Arbeitsshirt",
}

-- Metres from the shoulder down to the end of each low neckline.
Tops.openings = {
    [2] = 0.081, [3] = 0.061, [6] = 0.072, [8] = 0.078, [10] = 0.078,
    [21] = 0.106, [22] = 0.112, [23] = 0.090, [24] = 0.122, [25] = 0.110,
}

-- Only cuts with exposed midriffs need the matching waistband of the original trousers.
local function trimName(look)
    local cut = look.top
    local name = "topTrim" .. cut
    if Pieces.midriff(cut) then
        local waist = Underwear.waist(look)
        if waist ~= "waist" then return name .. "_" .. waist end
    end
    return name
end

-- The matching trim carries the exposed arms, neck and waist on the tattooed layer map.
function Tops.fit(look, add, parts, targets, animated, lowerSkin)
    local body, cut = bodies[look.body], look.top
    if cut == 1 or not Tops.names[cut] then return end
    local rig = rigs[body]
    if cut >= 26 then
        rig = Tailoring.rig(look.body)
    elseif not rig then
        rig = Rig.new("assets/characters/tops-" .. body .. ".glb")
        rigs[body] = rig
    end
    local shape = look.build .. look.fitness
    targets.opening = Tops.openings[cut]
    local cloth = add("top" .. cut, Fabrics.texture, 15, Fabrics.palette[look.topColor or 1], shape, rig)
    cloth.variant = Tailoring.print(look, "top")
    local name = trimName(look)
    local key = Torso.key(body, name, shape, targets)
    local mesh = meshes[key] or rig:part(name, targets, animated)
    meshes[key] = mesh
    parts[#parts + 1] = {
        mesh = mesh, texture = lowerSkin(), kind = 1, color = parts[1].color, variant = 0, transparent = false,
    }
end

return Tops
