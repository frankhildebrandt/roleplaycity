local Backstage = require("games.linden.character.backstage")
local Bottoms = require("games.linden.character.bottoms")
local Tops = require("games.linden.character.tops")
local Dresses = require("games.linden.character.dresses")
local Fabrics = require("games.linden.character.fabrics")
local Skirts = {}
local bodies = {"male", "female"}
local rigs = {}

-- Saved indices match the separate skirt meshes on both adult rigs.
Skirts.names = {
    "Kein Rock", "Clubmini", "Kettenfaltenrock", "Lackmini mit Zipper", "Wickelmini", "Jeansmini",
    "Tellerrock", "Schnürrock", "Cargorock", "Bleistiftrock", "Tennisrock",
    "Tulpenrock", "Knopfrock", "Plissee-Midi", "Schrägsaum", "Chiffonstufen",
    "Godetrock", "Abendrock mit Schlitz", "Fischschwanzrock", "Boho-Maxi", "Zipfelrock",
    "Drehtakt · Tellerrock", "Sortierfach · Arbeitsrock",
    "Kurzschluss · Punkkilt",
    [49] = "Kolleg · Schnürfaltenrock", [50] = "Vinyl · Lederfaltenrock",
}
for _, item in ipairs(require("games.linden.character.klint.bottoms")) do
    local cut = item[3].skirt
    if cut then Skirts.names[cut] = item[1] end
end

-- Fit the waistband only on the outer skirt. Hosiery belongs to the shared leg mesh.
function Skirts.fit(look, add, parts, targets, animated, lowerSkin)
    local cut = look.skirt
    if cut == 1 or not Skirts.names[cut] then return end
    local body = bodies[look.body]
    local pack = cut >= 49 and "street-" .. body or cut >= 25 and "klint-" .. body or cut >= 24 and "kaje-" .. body or cut >= 22 and "service-" .. body or body
    rigs[pack] = rigs[pack] or Backstage.open("assets/characters/skirts-" .. pack .. ".glb")
    local back, shirt = targets.backEase, targets.underShirt
    targets.backEase = Bottoms.backEase(look)
    targets.underShirt = 1 - targets.backEase
    targets.snugWaist = Tops.snug(look)
    local shape = look.build .. look.fitness .. targets.backEase .. (targets.snugWaist and "snug" or "")
    local color = Fabrics.palette[look.skirtColor or 1]
    local cloth = add("skirt" .. cut, Fabrics.texture, 15, color, shape, rigs[pack])
    parts.skirt, parts.worn.skirt = #parts, cloth
    targets.backEase, targets.underShirt, targets.snugWaist = back, shirt, nil
    cloth.variant = look.skirtPrint or 1
    if cut >= 49 then cloth.variant = Fabrics.style(cloth.variant, cut == 49 and 40 or 39) end
    return Dresses.lower(look, add, parts, targets, animated, lowerSkin, color)
end

return Skirts
