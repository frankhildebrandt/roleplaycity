local Fabrics = require("games.linden.character.fabrics")
local Stockings = {}

-- Save slots match the shader heights. Present them in ascending order in the fitting room.
Stockings.names = {
    "Keine Strümpfe", "Sneaker", "Wade · tief", "Wadenmitte", "Wade · hoch",
    "Kniestrumpf", "Overknee · kurz", "Overknee · lang", "Schenkel · Dreiviertel",
    "Schenkel · Mitte", "Schenkel · verlängert", "Overknee", "Extrahoch",
    "Knöcheltief", "Knöchelhoch", "Kurzer Schaft", "Wade · dreiviertel",
    "Unterm Knie", "Knielang", "Schenkel · tief", "Schenkel · hoch",
}
Stockings.order = {1, 2, 14, 15, 3, 16, 4, 17, 5, 18, 6, 19, 7, 12, 8, 20, 10, 11, 9, 21, 13}
Stockings.cuffs = {
    "Feiner Saum", "Rippbund", "Rollsaum", "Sportstreifen", "College", "Halterlos · breit",
    "Bogenspitze", "Mit Haltern", "Flechtband", "Mäusezähnchen", "Blütenspitze", "Rautenband",
    "Satinband", "Wellenrand", "Spitze mit Haltern", "Nahtlos",
}
Stockings.weaves = {"Blickdicht", "Feinstrumpf", "Hauchzart", "Feinnetz", "Grobnetz", "Grobstrick"}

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
    local fields = cut - 1 + 32 * (pattern - 1) + (look.body == 2 and 512 or 0)
    fields = fields + 1024 * (weave - 1) + 8192 * (cuff - 1)
    local variant = -64 * fields
    cover(legs, dye, variant)
    cover(feet, dye, variant)
end

return Stockings
