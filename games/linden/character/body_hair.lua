local Backstage = require("games.linden.character.backstage")
local BodyHair = {fields = {}, labels = {}, areas = {}}

-- All positions in these lists are saved with the character. Append new entries at the end.
-- A form has room for 16 choices, a length for 8, a colour for 16. The shapes themselves are in hair_forms.hpp.
local forms = {
    {"chest", "Brust & Bauch", {"Glatt rasiert", "Brustmitte", "Fächer", "Fächer mit Glückspfad", "Natürlich",
        "Teppich", "Herz", "Rennstreifen", "Herz ausrasiert", "Sixpack ausrasiert", "Blitz", "Pfeil", "Querstreifen"}},
    {"back", "Rücken", {"Glatt rasiert", "Schultern", "Oberer Rücken", "Steißdreieck", "Natürlich", "Teppich",
        "Engelsflügel", "Herz", "Herz ausrasiert", "Blitz", "Rückgrat frei", "Querstreifen"}},
    {"arms", "Oberarme", {"Glatt rasiert", "Flaum", "Außenseite", "Natürlich", "Pelz", "Ringe", "Streifen ausrasiert"}},
    {"forearms", "Unterarme", {"Glatt rasiert", "Flaum", "Außenseite", "Natürlich", "Pelz", "Ringe", "Streifen ausrasiert"}},
    {"buttocks", "Po", {"Glatt rasiert", "Flaum", "Natürlich", "Dicht", "Pelz", "Herzen", "Herzen ausrasiert"}},
    {"legs", "Beine", {"Glatt rasiert", "Flaum", "Nur Unterschenkel", "Natürlich", "Rundum", "Pelzhose", "Stulpen",
        "Rennstreifen", "Ringe", "Streifen ausrasiert", "Blitz"}},
    {"intimate", "Intim", {"Glatt rasiert", "Bikinizone", "Glückspfad", "Busch", "Dschungel", "Landebahn"}},
}
BodyHair.lengths = {"Stoppeln", "Kurz", "Mittel", "Lang", "Zottelig", "Rapunzel"}
BodyHair.curls = {"Glatt", "Gewellt", "Lockig", "Kraus"}
-- How hair falls: height above the skin compared to natural hair, and how much it is tousled.
BodyHair.falls = {"Natürlich", "Anliegend", "Abstehend", "Zerzaust"}
local falls = {{1, 0}, {0.25, 0}, {4, 0}, {2.2, 1}}
BodyHair.colors = {"Wie Haarfarbe", "Schwarz", "Braun", "Kastanie", "Kupfer", "Blond", "Rosé", "Grau", "Rot", "Violett",
    "Weiß", "Pink", "Türkis", "Grün", "Blau", "Orange"}

-- The first dyes match the hair. The last ones are for a lost bet.
BodyHair.palette = {0x251e1c, 0x513425, 0x825132, 0xb3794f, 0xd2ab76, 0x956456, 0xb8b6ae, 0x812d27, 0x493854,
    0xefe9dc, 0xe75fa4, 0x2fb3ab, 0x4c9a3f, 0x3d62cc, 0xf07a24}
local metres = {0.0035, 0.009, 0.019, 0.038, 0.070, 0.120}

-- Bits in the save format, wider than the current lists.
BodyHair.bits = {}
local function field(key, labels, bits)
    assert(#labels <= 2^bits, key)
    BodyHair.fields[#BodyHair.fields + 1] = key
    BodyHair.labels[key], BodyHair.bits[key] = labels, bits
end
for i, row in ipairs(forms) do
    local key, title, labels = unpack(row)
    BodyHair.areas[i] = {key = key, title = title, form = key .. "Hair", length = key .. "HairLength", color = key .. "HairColor"}
    field(key .. "Hair", labels, 4)
    field(key .. "HairLength", BodyHair.lengths, 3)
    field(key .. "HairColor", BodyHair.colors, 4)
end
field("bodyHairCurl", BodyHair.curls, 3)
field("bodyHairFall", BodyHair.falls, 3)

function BodyHair.area(key)
    for _, area in ipairs(BodyHair.areas) do
        if area.key == key then return area end
    end
end

-- Name the area of a length or colour that has no effect, because nothing grows there.
function BodyHair.shaved(look, key)
    for _, area in ipairs(BodyHair.areas) do
        if (key == area.length or key == area.color) and look[area.form] == 1 then return area end
    end
end

-- Hair on a shaved area starts at a length that shows the chosen form.
function BodyHair.choose(look, key, value)
    for _, area in ipairs(BodyHair.areas) do
        if key == area.form and look[key] == 1 and value > 1 and look[area.length] == 1 then look[area.length] = 3 end
    end
    look[key] = value
end

function BodyHair.any(look)
    for _, area in ipairs(BodyHair.areas) do
        if (look[area.form] or 1) > 1 then return true end
    end
    return false
end

-- Nets let hair through, all other stockings press it flat.
local function knit(look)
    local weave = look.stockingsWeave
    if weave == 4 or weave == 5 then return -1 end
    return require("games.linden.character.stockings").height(look)
end

local function growth(look, natural)
    local rows = {}
    for i, area in ipairs(BodyHair.areas) do
        local form = look[area.form] or 1
        if form > 1 then
            local curl = look.bodyHairCurl + (area.key == "intimate" and 1 or 0)
            rows[#rows + 1] = {area = i, form = form, length = metres[look[area.length]],
                curl = math.min(1, (curl - 1) / (#BodyHair.curls - 1)),
                lift = falls[look.bodyHairFall][1], mess = falls[look.bodyHairFall][2],
                color = BodyHair.palette[look[area.color] - 1] or natural}
        end
    end
    return rows
end

-- Surfaces 1, 16 and 17 show skin. These carry cloth or leather and keep the hair below them down.
local bare = {[1] = true, [16] = true, [17] = true}
local cloth = {[4] = true, [14] = true, [15] = true, [18] = true}

-- Add the tufts behind all other parts, because they blend with what is already drawn.
function BodyHair.fit(look, pose, parts, natural)
    if look.studio or not BodyHair.any(look) then return end
    local skins, covers, texture = {}, {}, parts[1].texture
    for _, part in ipairs(parts) do
        if bare[part.kind] then
            skins[#skins + 1] = {part.mesh, part.kind == 16 and knit(look) or -1}
        elseif cloth[part.kind] then
            covers[#covers + 1] = part.mesh
        end
    end
    local meshes = Backstage.hair(pose, skins, covers, growth(look, natural))
    for i, mesh in ipairs(meshes) do
        parts[#parts + 1] = {mesh = mesh, texture = texture, kind = 19, color = 0xffffff,
            variant = (look.bodyHairCurl - 1) / (#BodyHair.curls - 1), transparent = true,
            near = i < #meshes, far = i == #meshes}
    end
end

return BodyHair
