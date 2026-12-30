local BodyHair = require("games.linden.character.body_hair")
local Catalog = require("games.linden.editor.catalog")
local Dressing = require("games.linden.editor.dressing")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Preview = require("games.linden.editor.preview")
local Stockings = require("games.linden.character.stockings")
local Templates = require("games.linden.editor.templates")

local function read(path)
    local file = assert(io.open(path, "rb"))
    local text = file:read("*a"):gsub("\r\n", "\n")
    file:close()
    return text
end

-- Lua and C++ name the areas in the same order, and every form has a shape.
local header, forms = read("native/graphics/body_hair.hpp"), read("native/graphics/hair_forms.hpp")
local order = {}
for name in header:match("enum class Area[^{]*{([^}]+)}"):gmatch("%a+") do order[#order + 1] = name end
assert(#order == #BodyHair.areas)
for i, area in ipairs(BodyHair.areas) do
    assert(order[i] == area.key and BodyHair.area(area.key) == area)
    local rule = area.key:match("arms$") and "limb" or area.key
    local body = assert(forms:match("float " .. rule .. "%(int form.-\n    }\n"), rule)
    assert(body:find("case " .. #BodyHair.labels[area.form] .. ":", 1, true), "No shape for the last form of " .. area.key)
    assert(not body:find("case " .. #BodyHair.labels[area.form] + 1 .. ":", 1, true), "Unnamed form of " .. area.key)
end
assert(#BodyHair.colors == #BodyHair.palette + 1)

-- Knitted stockings press the hair flat up to the edge that the shader draws.
local tops = {}
for number in read("shaders/stocking_cuffs.glsl"):match("stockingTops%[36%] = float%[36%]%(([^)]+)%)"):gmatch("[%d.]+") do
    tops[#tops + 1] = tonumber(number)
end
assert(#tops == #Stockings.tops and #tops == #Stockings.names - 1)
for i, top in ipairs(tops) do assert(top == Stockings.tops[i]) end

-- Shaved figures keep the code they had before. New faces start without body hair.
for i = 2, #Templates.codes do
    local look = Look.decode(Templates.codes[i])
    assert(not BodyHair.any(look) and Look.encode(look) == Templates.codes[i])
end
for i = 1, 200 do assert(not BodyHair.any(Look.decode(Game.spawn(1, "Gast" .. i).state.look))) end

-- Everything at once survives the way to the server and back.
local me, look = Game.spawn(1, "Jan"), Look.decode(Templates.codes[3])
for _, field in ipairs(BodyHair.fields) do look[field] = Look.limits[field] end
local code = Look.encode(look)
assert(Game.action(nil, me, nil, "ch:" .. code) and me.state.look == code)
local restored = Look.decode(code)
for _, field in ipairs(Look.fields) do assert(restored[field] == look[field], field) end

-- The first form shows at a visible length. A deliberately chosen length stays.
look = Look.neutral()
for _, area in ipairs(BodyHair.areas) do
    assert(BodyHair.shaved(look, area.length) == area and not BodyHair.shaved(look, area.form))
    Dressing.set(look, area.form, 2)
    assert(look[area.form] == 2 and look[area.length] == 3 and not BodyHair.shaved(look, area.color))
    Dressing.set(look, area.length, 1)
    Dressing.set(look, area.form, 3)
    assert(look[area.length] == 1)
end

-- The mirror takes off outer clothes on every body section, but never the lower layer.
local seen, preview = 0, Preview.new()
for section = 2, Catalog.sectionCount(4) do
    for _, row in ipairs(Catalog.rows(4, section)) do
        preview:frame(row.view, look)
        for i = 2, #Templates.codes do
            local shown = Look.decode(preview:selection(Look.decode(Templates.codes[i])))
            assert(shown.briefs == 5 and shown.trousers == 8 and shown.dress == 1 and shown.costume == 1)
            assert(shown.bra == 17 and shown.outfit == 8)
        end
        seen = seen + 1
    end
end
assert(seen == #BodyHair.fields)
print(("%d areas with body hair, %d saved fields, longest code %d"):format(#BodyHair.areas, #BodyHair.fields, #code))
