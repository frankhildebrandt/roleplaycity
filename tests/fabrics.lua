local Fabrics = require("games.linden.character.fabrics")

local function unique(values, valid)
    assert(#values == 16)
    local seen = {}
    for i = 1, 16 do
        local value = values[i]
        assert(valid(value) and not seen[value], "Invalid fabric choice at " .. i)
        seen[value] = true
    end
end

local function label(value)
    return type(value) == "string" and value:find("%S")
end

unique(Fabrics.palette, function(rgb)
    return type(rgb) == "number" and rgb % 1 == 0 and rgb >= 0 and rgb <= 0xffffff
end)
unique(Fabrics.colors, label)
unique(Fabrics.prints, label)
assert(Fabrics.texture == "fabrics.png")

-- Existing looks and stockings share these indices.
assert(Fabrics.prints[1] == "Uni" and Fabrics.prints[12] == "Spitze")
assert(table.concat(Fabrics.prints, "/", 13, 16) == "Spinnennetz/Fledermäuse/Spitzbögen/Mondphasen")
