local Backstage = require("games.linden.character.backstage")
local Corvane = require("games.linden.character.corvane")
local Fabrics = require("games.linden.character.fabrics")
local Tailoring = require("games.linden.character.tailoring")
local Stockings = {}
local bodies = {"male", "female"}
local rigs = {}

-- Save slots match the shader heights. Named knits follow the plain lengths and tights.
Stockings.names = {
    "Keine Strümpfe", "Sneaker", "Wade · tief", "Wadenmitte", "Wade · hoch",
    "Kniestrumpf", "Overknee · kurz", "Overknee · lang", "Schenkel · Dreiviertel",
    "Schenkel · Mitte", "Schenkel · verlängert", "Overknee", "Extrahoch",
    "Knöcheltief", "Knöchelhoch", "Kurzer Schaft", "Wade · dreiviertel",
    "Unterm Knie", "Knielang", "Schenkel · tief", "Schenkel · hoch",
    "Strumpfhose", "Strumpfhose · Hoher Bund",
    "Deichfaden · Schienbein", "Krachgarn · Versatz", "Taktstrom · Laserspur",
    "Fadengang · Kompressionsstrümpfe",
    "Schutzkante · Arbeitsstrumpf", "Kehre · Wandersocke", "Heimkurve · Fußballstutzen",
    "Abendkai · Feinkniestrumpf", "Kilometer · Wadenstulpe", "Außenbahn · Stegstutzen",
    "Fahnenpaar · Kiltstrumpf", "Annahme · Kniesleeve",
    "Katzen-Overknees", "Kreuz-Overknees",
}
Stockings.order = {
    1, 2, 14, 15, 3, 16, 4, 17, 5, 18, 6, 19, 7, 12, 8, 20, 10, 11, 9, 21, 13, 22, 23,
    24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37,
}
Stockings.cuffs = {
    "Feiner Saum", "Rippbund", "Rollsaum", "Sportstreifen", "College", "Halterlos · breit",
    "Bogenspitze", "Mit Haltern", "Flechtband", "Mäusezähnchen", "Blütenspitze", "Rautenband",
    "Satinband", "Wellenrand", "Spitze mit Haltern", "Nahtlos",
}
Stockings.weaves = {"Blickdicht", "Feinstrumpf", "Hauchzart", "Feinnetz", "Grobnetz", "Grobstrick"}

function Stockings.tights(look)
    return look.stockings == 22 or look.stockings == 23
end

-- The clips of every suspender belt end at the hem of this cut, just as garters_straps.py bakes them.
local clipped = 21
local thighs = {[8] = true, [9] = true, [10] = true, [11] = true, [12] = true, [13] = true, [20] = true, [21] = true}
-- The belt brings real straps, so a cuff with painted ones changes to its plain counterpart.
local plain = {[8] = 6, [15] = 7}

-- Clip long stockings made for suspenders to the belt worn with them.
function Stockings.held(look)
    local cuff = plain[look.stockingsCuff]
    if not cuff or not thighs[look.stockings] or not Corvane.suspenders(look) then return look end
    return setmetatable({stockings = clipped, stockingsCuff = cuff}, {__index = look})
end

-- Footless sleeves and stirrups keep the bare toes visible.
function Stockings.closedToe(cut)
    return cut >= 27 and cut <= 31 or cut == 34 or cut == 36 or cut == 37
end

-- Upper edges in metres on the taller rig, from the second length on. Keep them in step with stocking_cuffs.glsl.
Stockings.tops = {
    0.142, 0.254, 0.362, 0.430, 0.501, 0.568, 0.614, 0.711, 0.662, 0.686,
    0.591, 0.790, 0.174, 0.212, 0.308, 0.397, 0.467, 0.537, 0.638, 0.747,
    1.080, 1.080, 0.484, 0.604, 0.412, 0.493,
    0.453, 0.323, 0.567, 0.513, 0.473, 0.526, 0.463, 0.655,
    0.695, 0.750,
}

function Stockings.height(look)
    local top = Stockings.tops[look.stockings - 1]
    return top and top * (look.body == 2 and 0.903 or 1) or -1
end

-- A reinforced opaque upper panel meets the knitted legs on the same moving seam.
function Stockings.waist(look, add, shape, skin, tone)
    local rig, cut = Tailoring.rig(look.body), look.stockings
    add("tightsWaist" .. cut, skin, 1, tone, shape, rig)
    local cloth = add("tights" .. cut, Fabrics.texture, 15, Fabrics.palette[look.stockingsColor], shape, rig)
    cloth.variant = look.stockingsPrint
    return add("tightsLegs" .. cut, skin, 1, tone, shape, rig)
end

-- Keep the original mesh, skin tint and tattoo atlas on both sides of the ankle.
local function cover(part, dye, variant)
    if part and part.kind == 1 then
        part.kind, part.accent, part.variant = 16, dye, variant
    end
end

-- Extremes in millimetres on the taller rig. Only hems and shafts that reach a trim need an entry.
local trims = {
    [28] = {254, 436}, [29] = {264, 319}, [30] = {489, 565}, [31] = {369, 509},
    [32] = {247, 460}, [33] = {378, 510}, [34] = {304, 461}, [35] = {463, 621},
}
local shafts = {
    [12] = 342, [16] = 331, [17] = 415, [18] = 269, [19] = 246, [20] = 253,
    [39] = 243, [40] = 311, [41] = 410, [48] = 369, [49] = 323, [50] = 427, [51] = 344,
    [52] = 480, [53] = 453, [54] = 510, [55] = 403, [56] = 446, [57] = 336,
    [111] = 254, [149] = 264, [157] = 240, [158] = 262, [160] = 316, [161] = 229, [163] = 272,
}
local hems = {
    briefs = {[19] = 435, [33] = 636, [39] = 385, [40] = 249, [41] = 559},
    swim = {[14] = 601, [17] = 240},
    swimBottom = {[10] = 601},
    shorts = {[3] = 579, [5] = 525, [7] = 597},
    bottom = {[6] = 372, [7] = 586, [8] = 519, [13] = 454, [16] = 595, [19] = 567,
              [24] = 351, [36] = 552, [38] = 325, [41] = 582, [47] = 413},
}

-- Reserve 18 mm for bending. The knit itself is always cropped by the actual skin triangles.
local function room(look, lower, cut)
    local shoe, span = look.shoeCut or 1, trims[cut]
    if shoe == 148 or shoe >= 58 and shoe <= 67 then return false end
    if (shafts[shoe] or 0) + 18 >= span[1] then return false end
    if lower == "costume" then return look.costume == 34 or look.costume == 32 end
    if lower == "briefs" and (look.swimBottom or 1) > 1 then lower = "swimBottom" end
    if lower == "bottom" and (hems.shorts[look.shorts] or math.huge) <= span[2] + 18 then return false end
    local hem = hems[lower] and hems[lower][look[lower]] or Corvane.hem(look, lower)
    return not hem or hem > span[2] + 18
end

-- A custom cuff replaces the original turnover. The shield and kneepad sit below it.
local function relief(look, lower, add, cut, cuff, dye)
    if cuff ~= 1 and cut ~= 28 and cut ~= 35 then return end
    if not room(look, lower, cut) then return end
    local body = bodies[look.body]
    rigs[body] = rigs[body] or Backstage.open("assets/characters/stockings-backbord-" .. body .. ".glb")
    add("stockingBand" .. cut, Fabrics.texture, 15, dye, look.build .. look.fitness, rigs[body]).variant = 1
end

-- Negative multiples of 64 leave the skin shader's facial detail fields at zero.
function Stockings.fit(look, legs, feet, add, lower)
    local cut = look.stockings
    if cut == 1 or not Stockings.names[cut] then return end
    local dye = Fabrics.palette[look.stockingsColor] or Fabrics.palette[1]
    local pattern = Fabrics.prints[look.stockingsPrint] and look.stockingsPrint or 1
    local weave = Stockings.weaves[look.stockingsWeave] and look.stockingsWeave or 1
    local cuff = Stockings.cuffs[look.stockingsCuff] and look.stockingsCuff or 1
    -- The sixth cut bit follows the three high print bits, preserving the original variants.
    local fields = (cut - 1) % 32 + 32 * ((pattern - 1) % 16) + (look.body == 2 and 512 or 0)
    fields = fields + 1024 * (weave - 1) + 8192 * (cuff - 1)
    fields = fields + math.floor((pattern - 1) / 16) * 131072 + math.floor((cut - 1) / 32) * 1048576
    local variant = -64 * fields
    cover(legs, dye, variant)
    cover(feet, dye, variant)
    if cut >= 28 and cut <= 35 and legs and legs.kind == 16 and add then
        relief(look, lower, add, cut, cuff, dye)
    end
end

return Stockings
