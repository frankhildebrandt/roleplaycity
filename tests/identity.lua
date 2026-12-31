local Game = require("games.linden")
local Face = require("games.linden.character.face")
local Torso = require("games.linden.character.torso")
local Look = require("games.linden.character.look")
local Details = require("games.linden.character.details")
local Identity = require("games.linden.character.identity")
local Templates = require("games.linden.editor.templates")
local Catalog = require("games.linden.editor.catalog")

local me = Game.spawn(1, "Frank")
local original = me.state.look
local installed = {}
for page in ipairs(Catalog.tabs) do
    Catalog.each(page, function(field)
        assert(not installed[field], field)
        installed[field] = true
    end)
    for section = 1, Catalog.sectionCount(page) do
        for _, row in ipairs(Catalog.rows(page, section)) do
            local field, kind, choices = row[1], row[3], row[4]
            if field == "shoePair" then
                assert(#choices == Look.limits.shoes + Look.limits.shoeCut - 1)
            elseif field == "stockingLength" then
                assert(#choices == Look.limits.stockings)
            elseif field == "beardStyle" then
                assert(#choices == Look.limits.beard + Look.limits.beardCut - 1)
            elseif row.fields then
                local Dressing = require("games.linden.editor.dressing")
                for id = 1, #choices do
                    local key, cut = Dressing.slot(field, id)
                    assert(key == row.fields[1] and cut <= Look.limits[key], field)
                end
            elseif kind ~= "slider" and field ~= "template" then
                assert(#choices == Look.limits[field], field)
            end
        end
    end
end

-- Sweep every choice individually. A slider must never change its neighbor.
local neutral, released = Look.neutral(), 68
local oldWidth = {dress = 64, bra = 64, briefs = 64, top = 128, bottom = 128, coat = 192,
                  skirt = 32, belt = 32, headwear = 64, eyewear = 64}
local previous = {top = 64, bottom = 64, headwear = 32, armwear = 32}
local spacious = {shoeCut = 256, briefs = 128, bra = 128, dress = 128, top = 256, bottom = 256, coat = 256, neck = 16, dressGraphic = 1, boxerPattern = 1, shoePattern = 1,
                  braLift = 1, braGather = 1, corsetFit = 1, bustGap = 3,
                  hairDye = 1, tipDye = 1, beardDye = 1, browDye = 1, eyeStyle = 1, lipstick = 8, eyeshadow = 8, blush = 4, eyeliner = 4, lashes = 4}
for _, key in ipairs(require("games.linden.character.body_hair").fields) do spacious[key] = 1 end
for _, field in ipairs(require("games.linden.character.cosmetics").fields) do spacious[field[1]] = 1 end
for _, key in ipairs(Details.jewellery) do previous[key] = 8 end
for _, key in ipairs(require("games.linden.character.materials").fields) do spacious[key] = 1 end
for _, key in ipairs(require("games.linden.character.collection").layers) do spacious[key] = 1 end
local Materials = require("games.linden.character.materials")
for _, field in ipairs(Face.fields) do spacious[field] = Face.neutral[field] end
for i, field in ipairs(Look.fields) do
    local cover = Materials.lined[field]
    local legacy = cover and not Materials.foundation[cover.slot]
    assert((installed[field] == true) == (not legacy), field)
    local draft = Look.neutral()
    for v = 1, Look.limits[field] do
        draft[field] = v
        local code = Look.encode(draft)
        local restored = Look.decode(code)
        for key, value in pairs(draft) do assert(restored[key] == value, key) end
        assert(Game.action(nil, me, nil, "ch:" .. code) and me.state.look == code)
        local body, height = Look.size(code)
        assert(body == draft.body and height == draft.height)
        local expected = draft.hair <= 11 and 32 or 33
        if i > released and v ~= neutral[field] then expected = expected + i - released end
        local latest = previous[field] and v > previous[field]
        local island = oldWidth[field] and v > oldWidth[field]
        local open = spacious[field] and ((field == "bustGap" or Face.neutral[field]) and v ~= spacious[field] or v > spacious[field])
        if open then
            assert(code:sub(30, 30) == require("games.linden.symbols")[54] and #code <= Details.longest, field)
        elseif island then
            local prefix = require("games.linden.symbols")[field == "coat" and 55 or 56]
            assert(code:sub(30, 30) == prefix, field)
        elseif latest then
            assert(code:sub(30, 30) == require("games.linden.symbols")[60] and #code <= 134, field)
        elseif Details.base[field] and v > Details.base[field] then
            assert(#code >= 122 and #code <= 125 and code:sub(30, 30) == "_", field)
        elseif (i <= 138 or v == neutral[field]) and v <= (Torso.legacy[field] or 64) then
            assert(#code + 3 == expected, field)
        end
        assert(#Game.state.encode(me.state) == #code + 3 and #code <= (open and Details.longest or (island or latest) and 134 or 127), field)
    end
    for _, invalid in ipairs({0, 1 + 0.5 / (Details.scale[field] or 1), Look.limits[field] + 1}) do
        draft[field] = invalid
        assert(not pcall(Look.encode, draft), field)
    end
end

-- Keep every high clothing field distinct, even when precise measurements widen the code.
local layered = Look.neutral()
for _, field in ipairs(Look.fields) do layered[field] = Look.limits[field] end
for _, bust in ipairs({9, 8.0625}) do
    layered.bust = bust
    local code = Look.encode(layered)
    local restored = Look.decode(code)
    for field, value in pairs(layered) do assert(restored[field] == value, field) end
    assert(#code <= Details.longest and Look.valid(code) and Look.encode(restored) == code)
    assert(Game.action(nil, me, nil, "ch:" .. code) and me.state.look == code)
    local pose = Game.state.encode({mode = 1, look = code, sitting = true, car = 63, wave = 0, duty = 10, influence = 5, tank = 0.53})
    local remote = assert(Game.state.decode(pose))
    assert(#pose <= require("engine.protocol").stateLimit and remote.look == code)
    assert(remote.influence == 5 and remote.car == 63 and remote.duty == 10 and remote.tank == 0.53)
end

me.state.look = original
for _, data in ipairs({"", original .. "3", original .. "7", original:sub(1, -2), "../skin", "1\n" .. original, "1113121165566222"}) do
    assert(not Game.action(nil, me, nil, "ch:" .. data))
end
for i = 1, #original do
    local broken = original:sub(1, i - 1) .. "!" .. original:sub(i + 1)
    assert(not Look.valid(broken) and not Game.action(nil, me, nil, "ch:" .. broken))
end
assert(me.state.look == original)
assert(#original == (Look.decode(original).hair <= 11 and 29 or 30))
assert(Look.fields[109] == "beardCut" and Look.fields[130] == "vestPrint")
assert(Look.fields[131] == "fullness" and Look.fields[136] == "armSize")
local previous = Look.neutral()
previous.hair, previous.vestPrint = Look.limits.hair, 2
local before = Look.encode(previous)
assert(#before == 92 and Look.encode(Look.decode(before)) == before)
for _, key in ipairs(require("games.linden.character.figure").fields) do
    assert(Look.decode(before)[key] == 5)
    previous[key] = 9
end
assert(Look.fields[138] == "calfSize" and #Look.encode(previous) == 100)
previous.calfSize = 5
assert(Look.fields[137] == "thighGap" and #Look.encode(previous) == 99)
previous.thighGap = 5
assert(#Look.encode(previous) == 98 and Look.encode(previous):sub(1, #before) == before)
assert(not Look.valid("_" .. original:sub(2)))
assert(Look.upgrade("4010700VVVVVVOOOOOF2") == Look.encode(Look.neutral()))
assert(Look.upgrade("76DJm65qVVXVjOOceHF2") == Templates.codes[5])
assert(Look.upgrade("24810X8TUjVHVVOOOOK2") == Templates.codes[7])
assert(not Look.upgrade("40107_0VVVVVVOOOOOF2"))
assert(not Look.upgrade("4010700VVVVVVOOOOOF!"))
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
