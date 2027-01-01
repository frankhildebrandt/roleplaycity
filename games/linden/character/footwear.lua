local Backstage = require("games.linden.character.backstage")
local Fabrics = require("games.linden.character.fabrics")
local Torso = require("games.linden.character.torso")
local sole = require("games.linden.character.animation.soles")
local models = require("games.linden.brands.collections").shoes.models
local Footwear = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})
local socks = require("games.linden.character.separates").colors.socks

-- Cut one keeps the original shoe and barefoot choices in Layers.
Footwear.names = {
    "Standard", "Laufschuh", "Hallenschuh", "Basketballschuh", "Skateschuh", "Stadtsneaker",
    "Mokassin", "Bootsschuh", "Pennyloafer", "Oxford", "Budapester",
    "Friesenstiefel", "Arbeitsschuh", "Wanderstiefel", "Chelsea-Boot", "Westernstiefel",
    "Reitstiefel", "Schnürstiefel", "Stiefelette", "Polarstiefel",
    "Sandalen", "Flipflops", "Pantoletten", "Römersandalen", "Ballerinas", "Espadrilles",
    "Slingbacks", "Pumps", "Stilettos", "Keilsandalen", "Plateausandalen",
    "Spangenschuhe", "Doppelschnaller", "Holzclogs", "Hüttenschuhe",
    "Boulderschuhe", "Kletttrainer", "Plateausneaker", "Schnür-High-Tops", "Schnallenboots", "Gamaschenstiefel",
    "Herzabsätze", "Schleifenpumps", "Tanzsandaletten", "Fächerpumps", "Schnürplateaus", "Blütenmules",
}

local packs = {}
for cut, model in pairs(models) do
    Footwear.names[cut], packs[cut] = model.label, model.pack
end

-- Keep saved cut IDs independent of the order in which the shop displays its pairs.
local function klintPack(cut)
    if cut <= 206 then return "klint-city" end
    if cut <= 220 then return "klint-night" end
    if cut <= 238 then return "klint-day" end
    return "klint-studio"
end

for _, item in ipairs(require("games.linden.character.klint.shoes")) do
    local cut = item[3].shoeCut
    Footwear.names[cut], packs[cut] = item[1], klintPack(cut)
end
Footwear.names[257], packs[257] = "Seepromenade · Plateau-Zehentrenner", "boardwalk"
Footwear.names[258], packs[258] = "Lammfellstiefel · Leopard", "plush"

-- Keep the skin and its tattoo atlas available for sheer stockings on open shoes.
function Footwear.fit(look, add, parts, targets, animated, lowerSkin, covered)
    local body, cut = bodies[look.body], look.shoeCut
    if cut == 1 or not Footwear.names[cut] then return end
    local shape = look.build .. look.fitness .. (covered and 1 or 0)
    local series = packs[cut] or cut >= 32 and "extra"
    local pack = series and series .. "-" .. body or body
    rigs[pack] = rigs[pack] or Backstage.open("assets/characters/footwear-" .. pack .. ".glb")
    local rig, previous = rigs[pack], targets.tucked
    targets.tucked = covered and 1 or 0
    local pair = add("shoe" .. cut, Fabrics.texture, 18, Fabrics.palette[look.shoeColor], shape, rig)
    parts.sole = sole(look.body, cut)
    pair.accent, pair.variant = Fabrics.palette[look.shoeAccent], cut
    if cut == 257 then pair.variant = cut + 1024 * ((look.shoePattern or 1) - 1) end
    local dye = Fabrics.palette[(look.socksColor or 1) - 1]
    local color = socks[look.socks]
    local name = cut >= 21 and "shoeFeet" .. cut or cut >= 12 and "shoeShins" or "shoeAnkles"
    if color then name = name .. "Sock" end
    if color and (dye or (look.socksPrint or 1) > 1) then
        local cloth = add(name, Fabrics.texture, 15, dye or color, shape, rig)
        cloth.variant = 8192 + (look.socksPrint or 1)
        targets.tucked = previous
        return cloth
    end
    local key = Torso.key(body, name, shape, targets)
    local mesh = meshes[key] or rig:part(name, targets, animated)
    meshes[key] = mesh
    targets.tucked = previous
    local skin = parts[1]
    local foot = {
        mesh = mesh, texture = color and skin.texture or lowerSkin(), kind = color and 14 or 1,
        color = color or skin.color, variant = color and 5 + look.socks or 0, transparent = false,
    }
    parts[#parts + 1] = foot
    return foot
end

return Footwear
