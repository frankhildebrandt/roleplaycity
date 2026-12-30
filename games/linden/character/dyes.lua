local Fabrics = require("games.linden.character.fabrics")
local Hair = require("games.linden.character.hair_catalog")

-- Hair takes any colour of the shared palette. Choice one keeps the natural shade.
local Dyes = {
    fields = {"hairDye", "tipDye", "beardDye", "browDye"},
    colors = Fabrics.custom, labels = {},
}
for key, first in pairs({
    hairDye = "Ungefärbt", tipDye = "Ohne Verlauf", beardDye = "Wie Bartfarbe", browDye = "Wie Naturfarbe",
}) do
    Dyes.labels[key] = {first, unpack(Fabrics.colors)}
end

-- The families of the palette, moved by the undyed choice in front.
Dyes.families = {}
for i, family in ipairs(Fabrics.colorFamilies) do
    local ids = i == 1 and {1} or {}
    for _, id in ipairs(family.ids) do ids[#ids + 1] = id + 1 end
    Dyes.families[i] = {name = family.name, ids = ids}
end

-- The natural shades keep their saved order.
Dyes.natural = {0x251e1c, 0x513425, 0x825132, 0xb3794f, 0xd2ab76, 0x956456, 0xb8b6ae, 0x812d27, 0x493854}

-- A beard without a colour of its own follows the visible hair. Brows stay natural until they are dyed.
function Dyes.of(look)
    local natural = Dyes.natural[look.color]
    local hair = Dyes.colors[look.hairDye] or natural
    return {
        hair = hair, tips = Dyes.colors[look.tipDye],
        beard = Dyes.colors[look.beardDye] or Dyes.natural[look.beardColor - 1] or hair,
        brows = Dyes.colors[look.browDye] or natural,
    }
end

-- The fraction is the brightness of the strand atlas. A second dye adds the length of the cut below the crown
-- in centimetres, and 128 for the taller body. The shader blends the dyes along this length.
function Dyes.apply(part, look, name, tips)
    part.variant = 85 / 255
    if not tips then return end
    part.accent = tips
    part.variant = part.variant + (Hair.reach[name] or Hair.reach.short) + (look.body == 1 and 128 or 0)
end

return Dyes
