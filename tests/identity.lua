local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Identity = require("games.linden.character.identity")
local Templates = require("games.linden.editor.templates")
local Catalog = require("games.linden.editor.catalog")

local me = Game.spawn(1, "Frank")
local original = me.state.look
local installed = {}
for page in ipairs(Catalog.tabs) do
    for section = 1, page == 3 and #Catalog.sections or 1 do
        for _, row in ipairs(Catalog.rows(page, section)) do
            local field, kind, choices = row[1], row[3], row[4]
            assert(not installed[field], field)
            installed[field] = true
            if kind ~= "slider" and field ~= "template" then assert(#choices == Look.limits[field], field) end
        end
    end
end

-- Sweep every choice individually. A slider must never change its packed neighbor.
for _, field in ipairs(Look.fields) do
    assert(installed[field], field)
    local draft = Look.neutral()
    for v = 1, Look.limits[field] do
        draft[field] = v
        local code = Look.encode(draft)
        local restored = Look.decode(code)
        for key, value in pairs(draft) do assert(restored[key] == value, key) end
        assert(Game.action(nil, me, nil, "look:" .. code) and me.state.look == code)
        local body, height = Look.size(code)
        assert(body == draft.body and height == draft.height)
        assert(#Game.state.encode(me.state) <= 32 and #code + 5 <= 32)
    end
    for _, invalid in ipairs({0, 1.5, Look.limits[field] + 1}) do
        draft[field] = invalid
        assert(not pcall(Look.encode, draft), field)
    end
end

me.state.look = original
for _, data in ipairs({"", original .. "1", original:sub(2), "../skin", "1\n" .. original, "1113121165566222"}) do
    assert(not Game.action(nil, me, nil, "look:" .. data))
end
for i = 1, #original do
    local broken = original:sub(1, i - 1) .. "_" .. original:sub(i + 1)
    assert(not Look.valid(broken) and not Game.action(nil, me, nil, "look:" .. broken))
end
assert(me.state.look == original)
local presets = {}
for i = 2, #Templates.names do
    local code = Templates.codes[i]
    assert(Look.valid(code) and not presets[code])
    presets[code] = true
end

-- Compare visible choices independently of the profile code, including at a distance.
local faces, outfits = {}, {}
for id = 1, 1000 do
    local name = "Spieler" .. id
    local code = Game.spawn(id % Game.capacity + 1, name).state.look
    assert(code == Identity.initial(name) and code == Game.spawn(1, name).state.look)
    local p = Look.decode(code)
    local face = table.concat({p.shape, p.cheeks, p.chin, p.nose, p.lips, p.eyeSize,
                               p.bridge, p.bones, p.jaw, p.spacing, p.tilt, p.noseLength})
    local street = table.concat({p.body, p.height, p.build, p.hair, p.hair == 9 and 0 or p.color,
                                 p.outfit, p.dye, p.pants}, "/")
    assert(not faces[face] and not outfits[street], name)
    faces[face], outfits[street] = true, true
end
print("1000 names with distinct face settings and distinct body, hair and outfit combinations")
