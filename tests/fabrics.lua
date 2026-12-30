local Fabrics = require("games.linden.character.fabrics")
local Palette = require("games.linden.palette")
local Tailoring = require("games.linden.character.tailoring")

local function unique(values, valid, size)
    assert(#values == size)
    local seen = {}
    for i, value in ipairs(values) do
        assert(valid(value) and not seen[value], "Invalid fabric choice at " .. i)
        seen[value] = true
    end
end

local function label(value)
    return type(value) == "string" and value:find("%S")
end

assert(Fabrics.palette == Palette.palette and Fabrics.colors == Palette.colors)
assert(Fabrics.colorFamilies == Palette.families)
unique(Fabrics.palette, function(rgb)
    return type(rgb) == "number" and rgb % 1 == 0 and rgb >= 0 and rgb <= 0xffffff
end, 128)
unique(Fabrics.colors, label, 128)
unique(Fabrics.prints, label, 128)
unique(Fabrics.motifs, label, 33)
assert(Fabrics.texture == "fabrics.png")

-- Saved colours, original stocking patterns and shirt graphics must retain their indices.
local original = {
    0x243958, 0xefe9dc, 0x24232b, 0x596573, 0xc3ad87, 0x704332, 0xd79c37, 0xc23c40,
    0x762d47, 0xd18c9e, 0x60436f, 0x416ab7, 0x9ec9da, 0x146970, 0x90aa8b, 0x295344,
}
for i, rgb in ipairs(original) do assert(Palette.palette[i] == rgb) end
assert(table.concat(Palette.colors, "/", 1, 16) ==
    "Marine/Elfenbein/Schwarz/Schiefer/Sand/Kastanie/Ocker/Mohnrot/" ..
    "Bordeaux/Altrosa/Pflaume/Kornblume/Eisblau/Petrol/Salbei/Tanne")
assert(Fabrics.prints[1] == "Uni" and Fabrics.prints[12] == "Spitze")
assert(table.concat(Fabrics.prints, "/", 13, 16) == "Spinnennetz/Fledermäuse/Spitzbögen/Mondphasen")
assert(Fabrics.prints[64] == "Kristalle" and Fabrics.motifs[25] == "Nachtschicht")
assert(Fabrics.prints[128] == "Schaltkreise" and Fabrics.motifs[33] == "Lindenholm-Fähre")

local function groups(values, families)
    local grouped, names = {}, {}
    for _, family in ipairs(families) do
        assert(label(family.name) and not names[family.name] and #family.ids > 0)
        names[family.name] = true
        for _, id in ipairs(family.ids) do
            assert(values[id] and not grouped[id])
            grouped[id] = family.name
        end
    end
    for id = 1, #values do assert(grouped[id]) end
    return grouped
end

local families = groups(Fabrics.prints, Fabrics.families)
assert(families[12] == "Spitze" and families[23] == "Spitze")
assert(families[65] == "Häkeln" and families[72] == "Häkeln")
groups(Palette.colors, Palette.families)

-- Each swatch row runs from light to dark in linear sRGB.
local function linear(byte)
    local c = byte / 255
    return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
end

assert(#Palette.families == 16)
for _, family in ipairs(Palette.families) do
    assert(#family.ids == 8)
    local last = math.huge
    for _, id in ipairs(family.ids) do
        local rgb = Palette.palette[id]
        local r, g, b = math.floor(rgb / 65536), math.floor(rgb / 256) % 256, rgb % 256
        local luminance = 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        assert(luminance < last, family.name)
        last = luminance
    end
end

-- Verify both ink sets and keep the last filtered pixel of each decal outside the clip.
local drawn, clip
local function atlas(path, columns, rows)
    assert(path == "assets/characters/swatches.png" and columns == 16 and rows == 32)
    return {draw = function(_, id, x, y, w, h)
        assert(x < clip.x and y < clip.y)
        assert(x + w > clip.x + clip.w and y + h > clip.y + clip.h)
        drawn[#drawn + 1] = id
    end}
end
local surface = {Tiles = {new = atlas}}
function surface.clip(x, y, w, h) clip = {x = x, y = y, w = w, h = h} end
function surface.unclip() clip = nil end
local env = setmetatable({overlay = surface}, {__index = _G})
local Preview = setfenv(assert(loadfile("games/linden/editor/fabric_preview.lua")), env)()
local rect = {x = 0, y = 0, w = 96, h = 96, cx = 48, cy = 48}
local function preview(dye, pattern, motif, ink, decal)
    drawn = {}
    Preview.draw(rect, Fabrics.palette[dye], pattern, motif)
    assert(not clip and drawn[1] == pattern and drawn[2] == ink and drawn[3] == decal)
end

for i = 1, 128 do
    preview(1, i, 1, 128+i)
    preview(2, i, 1, 256+i)
end
for slot, pattern in ipairs({10, 11, 37, 38, 39, 40, 97, 98, 99, 100, 101, 102, 103, 104}) do
    preview(8, pattern, 33, 384+slot, 430)
end
for motif = 2, 33 do
    preview(1, 128, motif, 256, 397+motif)
    preview(2, 128, motif, 384, 429+motif)
end

-- The black facings of the contrast blazer keep the chosen pattern too.
assert(Tailoring.cloth({coat = 236, coatPrint = 4}, "coat") == Fabrics.style(4, Fabrics.contrast))

-- Suits keep their pattern under the tonal trim. Workwear and jeans keep their contrast seams.
for slot, cuts in pairs({coat = {{57, 146, 204}, {23, 194}}, jacket = {{3}, {2, 4}}, bottom = {{71, 104}, {26, 141}}}) do
    for i, list in ipairs(cuts) do
        for _, cut in ipairs(list) do
            local look = {[slot] = cut, [slot .. "Print"] = 4}
            assert(Tailoring.cloth(look, slot) == (i == 1 and Fabrics.style(4, Fabrics.tonal) or 4))
        end
    end
end
