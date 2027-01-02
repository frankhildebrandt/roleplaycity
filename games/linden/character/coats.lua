local Backstage = require("games.linden.character.backstage")
local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Pieces = require("games.linden.character.separates")
local Tailoring = require("games.linden.character.tailoring")
local models = require("games.linden.brands.collections").coats.models
local klint = require("games.linden.character.klint_coats")
local Corvane = require("games.linden.character.corvane")
local street = {}
local Coats = {}
local bodies = {"male", "female"}
local rigs = {}
local trims = setmetatable({}, {__mode = "v"})
local hoods = {[4] = true, [9] = true, [10] = true, [13] = true, [27] = true, [29] = true, [38] = true, [51] = true}
local raised = {[24] = true, [34] = true, [36] = true, [39] = true, [42] = true,
                [45] = true, [46] = true, [49] = true, [50] = true, [52] = true}

-- Saved indices match both adult libraries. The first entry leaves the original jacket in charge.
Coats.names = {
    "Ohne Jacke",
    "Brandung · Collegejacke", "Nachtfalter · Bikerkutte", "Taktwerk · Crew-Hoodie", "Dachfüchse · Trainingsjacke",
    "Oversize-Bomber", "Baseballjacke", "Skaterhemd", "Steppweste mit Kapuze", "Schlupfanorak",
    "Werkstattjacke", "Warnschutzjacke", "Friesennerz", "Handwerkerlatz", "Anglerweste", "Zunftjacke",
    "Fächerkragen", "Atelierkittel", "Schwalbenschwanz", "Faltencape", "Sternenbolero",
    "Arbeitslatz",
    "Kurze Jeansjacke", "Café-Racer · Lederjacke", "Kurzblazer", "Strickcardigan",
    "Kurzer Zip-Hoodie", "Safariweste", "Küstenparka", "Smokingjacke",
    "Strandkimono", "Westernjacke", "Rallyejacke", "Wanderfleece",
    "Matrosenjacke", "Dragonerjacke", "Flügelbolero", "Asymmetrische Kapuzenjacke",
    "Deichwacht · Einsatzweste",
    "Salzkurve · Motorradkutte", "Hafenrost · Motorradkutte", "Fernfahrt · Tourenkutte",
    "Glutwind · Chopperkutte", "Nachtflug · Rennkutte",
    "Eisenriff · Metal-Kutte", "Düsterflut · Metal-Kutte", "Widderhorn · Metal-Kutte",
    "Stahlorkan · Metal-Kutte", "Rabenschlag · Metal-Kutte",
    "Filzmantel", "Daunenjacke", "Fliegerjacke · Leder", "Jeansjacke · Oversize",
}

for cut, model in pairs(models) do Coats.names[cut] = model.label end
for _, cut in ipairs({56, 63, 65, 68, 72, 75, 77, 79, 85, 87, 89, 92, 93, 94, 98, 99, 101, 107, 112, 114, 119,
                      123, 125, 126, 127, 129, 133, 134, 140, 141, 142, 143, 145}) do
    raised[cut] = true
end
for _, cut in ipairs({91, 96, 100, 104, 115, 132, 144}) do hoods[cut] = true end

-- Called only for long hairstyles. Each rig has its own pivot above the folded hood.
function Coats.collar(look)
    local cut, male = look.coat or 1, look.body == 1
    local angle = 0.43
    if cut >= 23 then
        angle = male and 0.54 or 0.65
        if raised[cut] then angle = male and 0.87 or 0.98 end
        if hoods[cut] then angle = male and 0.95 or 1.18 end
    elseif hoods[cut] then
        angle = male and 0.75 or 1.05
    elseif cut == 20 then
        angle = male and 0.72 or 1.20
    end
    return angle + 0.025 * math.max(0, look.build - 5)
end

-- These cuts cover the whole shirt and carry their own exposed neck and arms.
Coats.closed = {[4] = true, [10] = true, [17] = true, [18] = true, [111] = true, [112] = true}

-- Tuck the shirt sides beneath vests and bibs, keeping the sleeves free.
local sleeves = {
    [3] = -1, [8] = 1.32, [9] = -1, [14] = -1, [15] = -1, [20] = 0, [22] = -1,
    [25] = 1.32, [28] = -1, [31] = 1.32, [35] = 0.68, [37] = 0.82, [39] = -1,
    [40] = -1, [41] = -1, [42] = -1, [43] = -1, [44] = -1, [45] = -1, [46] = -1, [47] = -1, [48] = -1, [49] = -1,
    [55] = 1.32, [59] = 0.82, [60] = 0.68, [61] = 1.32, [62] = 1.32, [63] = 0.82, [64] = 1.32,
    [69] = 1.32, [70] = -1, [71] = 0.68, [74] = 0.82, [75] = 1.32, [76] = -1,
    [81] = 0.68, [82] = 1.32, [83] = 0.82, [85] = 1.32, [87] = 1.32, [88] = 0.82,
    [95] = 1.32, [99] = -1, [101] = 0.82, [102] = 0.68,
    [105] = -1, [106] = 1.32, [110] = 0.82, [113] = -1,
    [116] = 1.32, [117] = -1,
    [120] = 1.32, [124] = 0.82, [128] = 0.68, [133] = 1.32, [137] = 1.32,
}
function Coats.sleeve(look)
    if look.duty or look.studio or (look.costume or 1) > 1 then return end
    if Coats.names[look.coat] and look.coat > 1 then
        if not Coats.closed[look.coat] then return sleeves[look.coat] or 1.86 end
    elseif (look.jacket or 1) > 1 then
        return 1.86
    end
end

-- Extra shoulder roll before the running arm swing. The two rigs sweep different arcs at hip height.
local short = {[23] = true, [25] = true, [27] = true, [35] = true, [36] = true, [37] = true,
               [41] = true, [43] = true, [47] = true}
for _, cut in ipairs({54, 55, 56, 60, 61, 62, 63, 67, 69, 70, 71, 74, 78, 81, 85, 90, 94, 97, 99, 101,
                      105, 110, 113, 114, 115, 118, 122, 124, 125, 127, 131, 133, 134, 144, 145}) do
    short[cut] = true
end
for _, item in ipairs(require("games.linden.character.klint.outer")) do
    local cut = item[3].coat
    local pattern = klint[cut]
    Coats.names[cut] = item[1]
    hoods[cut], raised[cut] = pattern.hood, pattern.raised
    sleeves[cut], short[cut] = pattern.sleeve, pattern.short
end

local leather = {[24] = "leather", [52] = "ribbedLeather", [126] = "leather", [127] = "leather", [129] = "leather"}

Corvane.extend("coat", "name", Coats.names)
Corvane.extend("coat", "sleeve", sleeves)
Corvane.extend("coat", "hood", hoods)
Corvane.extend("coat", "raised", raised)
Corvane.extend("coat", "short", short)

-- A shirt keeps its full length where the jacket already ends above the waist.
function Coats.cropped(look)
    return short[look.coat] == true
end

Coats.names[236] = "Blazer mit schwarzem Revers"
street[236], short[236] = "contrast", true

-- The second angle keeps resting hands outside a flared skirt until the wearer sits down.
function Coats.runRoom(look)
    local cut = look and look.coat
    if not cut or cut < 23 or not Coats.names[cut] or not Coats.sleeve(look) then return 0 end
    if (look.swim or 1) > 1 and (Pieces.view(look).coat ~= cut or (look.dress or 1) > 1) then return 0 end
    if cut == 116 then return 0.125, look.body == 1 and 0.09 or 0.11 end
    if look.body == 1 then return 0.035 end
    return short[cut] and 0.07 or 0.125
end

-- An open front uses the shirt's own skin, neckline and lower edge.
function Coats.fit(look, add, parts, targets, animated, lowerSkin)
    local body, cut = bodies[look.body], look.coat
    if cut == 1 or not Coats.names[cut] then return end
    local closed = Coats.closed[cut]
    if not closed and cut <= 22 then return Tailoring.outer(look, add, parts, "coat") end
    local model = models[cut] or klint[cut]
    local pack = model and model.pack or street[cut] or (not closed and "open")
    local library = (pack and "coats-" .. pack .. "-" or "coats-") .. body
    if Corvane.cuts.coat[cut] then
        model = Corvane.cuts.coat[cut]
        library = model.pack .. "-" .. body
    end
    rigs[library] = rigs[library] or Backstage.open("assets/characters/" .. library .. ".glb")
    local rig, shape = rigs[library], look.build .. look.fitness
    local piece = (closed and "coat" or "openCoat") .. cut
    local coat = add(piece, Fabrics.texture, 15, Fabrics.palette[look.coatColor or 1], shape, rig)
    coat.variant = Tailoring.cloth(look, "coat")
    if model and model.finish then coat.variant = coat.variant + Fabrics.finish[model.finish] end
    if cut == 116 or cut == 131 or cut == 138 then coat.variant = coat.variant + Fabrics.finish.satin end
    if cut == 125 or cut == 140 then coat.variant = coat.variant + Fabrics.finish.velvet end
    parts.worn.coat = coat
    if leather[cut] then coat.variant = coat.variant + Fabrics.finish[leather[cut]] end
    if not closed then return end
    local name = "coatTrim" .. cut
    local key = Torso.key(body, name, shape, targets)
    local mesh = trims[key] or rig:part(name, targets, animated)
    trims[key] = mesh
    parts[#parts + 1] = {
        mesh = mesh, texture = lowerSkin(), kind = 1, color = parts[1].color, variant = 0, transparent = false,
    }
end

return Coats
