local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Ownership = require("games.linden.character.ownership")
local Tailoring = require("games.linden.character.tailoring")
local items = require("games.linden.character.klint.outer")
local patterns = require("games.linden.character.klint_coats")

-- Resolve the real GLB mesh names without requiring a graphics context.
local function meshes(path)
    local file = assert(io.open(path, "rb"))
    file:seek("set", 12)
    local a, b, c, d = file:read(4):byte(1, 4)
    assert(file:read(4) == "JSON")
    local json = file:read(a + 256 * (b + 256 * (c + 256 * d)))
    file:close()
    return json
end

local Coats = require("tests.tailoring_fixture")("coats", meshes)

local function fit(look)
    local cut, model = look.coat, patterns[look.coat]
    local cloth = {}
    Coats.fit(look, function(name, texture, kind, color, shape, json)
        assert(name == "openCoat" .. cut and json:find('"name":"' .. name .. '"', 1, true))
        assert(texture == Fabrics.texture and kind == 15 and color == Fabrics.palette[look.coatColor])
        assert(shape == look.build .. look.fitness)
        return cloth
    end, {worn = {}})
    local pattern = Tailoring.cloth(look, "coat")
    assert(cloth.variant == pattern + (Fabrics.finish[model.finish] or 0))
    assert(not model.finish or pattern == look.coatPrint)
    assert(Coats.sleeve(look) == (model.sleeve or 1.86))
end

assert(#items == 80)
for body = 1, 2 do
    local base = Look.neutral()
    base.body, base.outfit, base.top = body, 8, 20
    local owned, code = Ownership.add(nil, base), Look.encode(base)
    for i, item in ipairs(items) do
        local values, look = item[3], Look.decode(code)
        local cut = values.coat
        assert(cut == 145 + i and Coats.names[cut] == item[1])
        Dressing.set(look, "coat", cut)
        for key, value in pairs(values) do Dressing.set(look, key, value) end
        local fastening, slot, id = Outfit.fastening(look)
        assert(slot == "coat" and id == cut and (fastening ~= nil) == (values.coatClosure ~= nil))
        local granted = Ownership.add(owned, look)
        assert(Ownership.has(granted, "coat", cut) and not Ownership.has(granted, "coat", cut - 1))
        assert(Ownership.accept(granted, base, look, false, false))
        local restored = Look.decode(Look.encode(look))
        for key, value in pairs(values) do assert(restored[key] == value, key) end
        assert(restored.top == base.top and restored.body == body)
        fit(restored)
        if fastening then
            assert(fastening[1] < fastening[2])
            Dressing.set(look, "coatClosure", 3 - look.coatClosure)
            assert(Look.decode(Look.encode(look)).coatClosure == look.coatClosure)
        end
    end
end
print("PASS Klint | 80 outerwear cuts on both rigs, fastenings, profile and individual ownership")
