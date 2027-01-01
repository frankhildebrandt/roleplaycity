local Backstage = require("games.linden.character.backstage")
local brands = require("games.linden.brands.optics")
local Fabrics = require("games.linden.character.fabrics")
local Eyewear = {names = {"Klassisch"}, brand = {}}
local rims, makers = {}, {}
local rigs = {}

for _, brand in ipairs(brands) do makers[brand.id] = brand.name end

-- Saved index, model name and minimum mask seam drop in millimetres from eye level.
local function series(id, first, cuts)
    for i, cut in ipairs(cuts) do
        local index = first + i - 1
        Eyewear.names[index] = makers[id] .. " " .. cut[1]
        Eyewear.brand[index], rims[index] = id, cut[2]
    end
end

series("kaimetrik", 2, {{"Lot", 30}, {"Wabe", 26}, {"Feder", 20}, {"Peilung", 25}})
series("bogenkoje", 6, {{"Kontor", 28}, {"Luke", 31}, {"Lesedeck", 20}, {"Klinker", 34}})
series("flutlauf", 10, {{"Aufwind", 22}, {"Kehrwasser", 21}, {"Strömung", 23}, {"Durchzug", 25}})
series("faltlicht", 14, {{"Fächer", 27}, {"Prisma", 28}, {"Silhouette", 23}, {"Theater", 33}})

series("kaimetrik", 18, {{"Lotse", 35}, {"Pegel", 31}, {"Echolot", 27}, {"Zenit", 28}})
series("bogenkoje", 22, {{"Dampfer", 33}, {"Kutter", 32}, {"Bernstein", 35}, {"Promenade", 23}})
series("flutlauf", 26, {{"Sprint", 28}, {"Brecher", 37}, {"Riff", 29}, {"Leuchtspur", 25}})
series("faltlicht", 30, {{"Bass", 17}, {"Diva", 28}, {"Loge XL", 40}, {"Zugabe", 35}})

series("bogenkoje", 34, {{"Flicksteg", 30}})
series("flutlauf", 35, {{"Spanflug", 30}})
series("kaimetrik", 36, {{"Spätkurs", 18}})
series("faltlicht", 37, {{"Rang Eins", 32}})
series("kaimetrik", 38, {{"Kleindruck", 26}})
series("flutlauf", 39, {{"Gischtfang", 32}})
series("bogenkoje", 40, {{"Ofenexpress", 32}})
series("faltlicht", 41, {{"Samstagsball", 28}})
series("kaimetrik", 42, {{"Grenzlot", 25}})
series("bogenkoje", 43, {{"Kurzwelle", 31}})
series("flutlauf", 44, {{"Firnkante", 34}})
series("faltlicht", 45, {{"Nachhall", 20}})
series("kaimetrik", 46, {{"Prokura", 21}})
series("bogenkoje", 47, {{"Setzkasten", 31}})
series("flutlauf", 48, {{"Drahthaube", 29}})
series("kaimetrik", 49, {{"Küstenflug", 35}})
series("bogenkoje", 50, {{"Rollkante", 28}})
series("faltlicht", 51, {{"Störfall", 19}})

-- Brand index and mask clearance follow the lens drawings in klint_extras/optics.py.
require("games.linden.character.accessories.klint.labels")(Eyewear.names, "eyewear")
local klint = {
    {1, 21}, {2, 29}, {1, 24}, {4, 27}, {1, 30}, {4, 19}, {3, 19}, {2, 32},
    {3, 25}, {2, 31}, {1, 23}, {3, 26}, {3, 20}, {3, 28}, {3, 32}, {1, 30},
    {2, 21}, {1, 38}, {2, 30}, {4, 37}, {2, 30}, {4, 30}, {4, 27}, {4, 34},
}
for i, frame in ipairs(klint) do
    Eyewear.brand[51+i], rims[51+i] = brands[frame[1]].id, frame[2]
end

-- The catalogue and the lens shader must agree on which pairs use the clear quadrant.
function Eyewear.clear(cut)
    return cut < 18 or cut == 34 or cut == 35 or cut == 38 or cut == 39 or cut == 42 or cut == 43
        or cut >= 46 and cut <= 48
        or cut >= 52 and cut <= 55 or cut == 61 or cut == 62 or cut >= 65 and cut <= 67 or cut == 70
end

function Eyewear.rim(look)
    local drop = rims[look.eyewear] or 0
    return look.body == 2 and math.ceil(drop / 0.95) or drop
end

-- Keep the tips behind the ears when the front moves out over the nose.
local function fitHead(look, targets)
    local female = look.body == 2
    local round = math.max(0, 5 - look.shape) / 4
    local wide = look.profile == 2 and not female
    local nose = 0.8 * math.max(0, look.nose - 5) + 1.3 * math.max(0, look.depth - 4)
    local bridge = 0.8 * math.max(0, look.bridge - 4) + 0.55 * math.max(0, 4 - look.noseLength)
    targets.eyewearShort = female and 1 or 0
    targets.eyewearInset = look.profile == 2 and (female and 1 or 0.25) or 0
    targets.eyewearWide = (8 * round + (wide and 2 or 0)) / 10
    targets.eyewearReach = (nose + bridge) / (female and look.profile ~= 2 and 12 or 25)
    targets.eyewearEar = 0.58 * (look.ears - 1) / 6 + (female and look.profile == 3 and 0 or 0.42)
    return table.concat({look.profile, look.shape, look.nose, look.depth, look.bridge, look.noseLength, look.ears}, ":")
end

-- The second pass keeps the tint and metal fittings independent of the frame dye.
function Eyewear.fit(look, add, parts, targets, animated)
    local cut = look.eyewear
    if not rims[cut] then return end
    local pack = cut >= 52 and "klint" or "catalog"
    rigs[pack] = rigs[pack] or Backstage.open("assets/characters/eyewear-" .. pack .. ".glb")
    local rig = rigs[pack]
    local texture = "eyewear-finishes.png"
    local shape = fitHead(look, targets)
    add("eyewearFrame" .. cut, texture, 9, Fabrics.palette[look.frameColor] or Fabrics.palette[1], shape, rig)
    add("eyewearLens" .. cut, texture, 9, nil, shape, rig).variant = Eyewear.clear(cut) and 1 or 0
    targets.eyewearShort, targets.eyewearInset, targets.eyewearWide = nil, nil, nil
    targets.eyewearReach, targets.eyewearEar = nil, nil
end

return Eyewear
