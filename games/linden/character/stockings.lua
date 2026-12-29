local Fabrics = require("games.linden.character.fabrics")
local Tailoring = require("games.linden.character.tailoring")
local Stockings = {}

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
}
Stockings.order = {1, 2, 14, 15, 3, 16, 4, 17, 5, 18, 6, 19, 7, 12, 8, 20, 10, 11, 9, 21, 13, 22, 23, 24, 25, 26, 27}
Stockings.cuffs = {
    "Feiner Saum", "Rippbund", "Rollsaum", "Sportstreifen", "College", "Halterlos · breit",
    "Bogenspitze", "Mit Haltern", "Flechtband", "Mäusezähnchen", "Blütenspitze", "Rautenband",
    "Satinband", "Wellenrand", "Spitze mit Haltern", "Nahtlos",
}
Stockings.weaves = {"Blickdicht", "Feinstrumpf", "Hauchzart", "Feinnetz", "Grobnetz", "Grobstrick"}

function Stockings.tights(look)
    return look.stockings == 22 or look.stockings == 23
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

-- Negative multiples of 64 leave the skin shader's facial detail fields at zero.
function Stockings.fit(look, legs, feet)
    local cut = look.stockings
    if cut == 1 or not Stockings.names[cut] then return end
    local dye = Fabrics.palette[look.stockingsColor] or Fabrics.palette[1]
    local pattern = Fabrics.prints[look.stockingsPrint] and look.stockingsPrint or 1
    local weave = Stockings.weaves[look.stockingsWeave] and look.stockingsWeave or 1
    local cuff = Stockings.cuffs[look.stockingsCuff] and look.stockingsCuff or 1
    local fields = cut - 1 + 32 * ((pattern - 1) % 16) + (look.body == 2 and 512 or 0)
    fields = fields + 1024 * (weave - 1) + 8192 * (cuff - 1)
    fields = fields + math.floor((pattern - 1) / 16) * 131072
    local variant = -64 * fields
    cover(legs, dye, variant)
    cover(feet, dye, variant)
end

return Stockings
