local Fabrics = require("games.linden.character.fabrics")
local Stockings = require("games.linden.character.stockings")
local Pieces = require("games.linden.character.separates")
local Rig, loads = {}, 0

-- Exercise the wardrobe contract without loading a graphics context or changing the global Rig.
function Rig.new(path)
    loads = loads + 1
    local rig = {path = path}
    function rig:part(name, targets, animated)
        return {library = self, name = name, shape = targets.shape, animated = animated}
    end
    return rig
end

local loadTailoring = assert(loadfile("games/linden/character/tailoring.lua"))
setfenv(loadTailoring, setmetatable({require = require("tests.rig_double")(Rig.new)}, {__index = _G}))
local tailoring = loadTailoring()
local function dependencies(name)
    if name == "games.linden.character.tailoring" then return tailoring end
    return require(name)
end
local loadSwimwear = assert(loadfile("games/linden/character/swimwear.lua"))
setfenv(loadSwimwear, setmetatable({require = dependencies}, {__index = _G}))
local Swimwear = loadSwimwear()
for _, look in ipairs({{}, {swim = 1}, {swim = 0}, {swim = 44}}) do
    assert(Swimwear.fit(look) == nil)
end
assert(loads == 0 and #Pieces.swimNames(Swimwear.names) == 43 and Swimwear.names[1] == "Keine Bademode")
local seen, cuts = {}, {}
for cut, name in pairs(Swimwear.names) do
    assert(name:find("%S") and not seen[name])
    seen[name] = true
    if cut > 1 then cuts[#cuts + 1] = cut end
end
assert(#cuts == 39 and #Pieces.suits == 27 and #Pieces.swimTop == 54 and #Pieces.swimBottom == 63)
for cut = 21, 23 do assert(not Swimwear.names[cut] and Pieces.suit(cut) == cut - 19) end
assert(Swimwear.names[18] == "Schnürbikini")
assert(Swimwear.names[19] == "Triangel-Bikini · Knapp" and Swimwear.names[20] == "Bandeau-Bikini · Knapp")

local animated = {"blink1", "speech", "smile", "brow"}
local function fit(look)
    local texture, calls = {}, 0
    local parts = {{color = 0xe9c5af}, worn = {}}
    local targets = {shape = look.build .. look.fitness}
    local function add(name, file, kind, color, shape, rig)
        local body = look.body == 1 and "male" or "female"
        local family = look.swim >= 24 and "swimwear-klint-suits-" or "swimwear-"
        assert(rig.path == "assets/characters/" .. family .. body .. ".glb")
        assert(name == (#parts == 1 and "swim" or "swimEdge") .. look.swim)
        assert(file == Fabrics.texture and kind == 15 and shape == targets.shape)
        parts[#parts + 1] = {mesh = rig:part(name, targets, animated), color = color}
        return parts[#parts]
    end
    local legs = Swimwear.fit(look, add, parts, targets, animated, function()
        calls = calls + 1
        return texture
    end)
    local cloth, edge, trim = parts[2], parts[3], parts[4]
    assert(#parts == 5 and legs == parts[5] and calls == 1)
    assert(cloth.variant == (Fabrics.prints[look.swimPrint] and look.swimPrint or 1))
    assert(cloth.color == (Fabrics.palette[look.swimColor] or Fabrics.palette[1]))
    assert(edge.variant == 1 and edge.color and edge.color ~= cloth.color)
    for i, prefix in ipairs({"swimTrim", "swimLegs"}) do
        local skin = parts[i + 3]
        assert(skin.kind == 1 and skin.color == parts[1].color and not skin.transparent)
        assert(skin.texture == texture and skin.variant == 0)
        assert(skin.mesh.name == prefix .. look.swim and skin.mesh.library == cloth.mesh.library)
        assert(skin.mesh.shape == targets.shape and skin.mesh.animated == animated)
    end
    local feet = {kind = 1}
    Stockings.fit(look, legs, feet)
    assert(legs.kind == 16 and trim.kind == 1 and legs.variant == feet.variant)
    return legs.mesh
end

local count = 0
for body = 1, 2 do
    for _, swim in ipairs(cuts) do
        local look = {body = body, swim = swim, build = 5, fitness = 4, stockings = 11}
        local mesh = fit(look)
        for color = 1, #Fabrics.palette do
            for pattern = 1, #Fabrics.prints do
                look.swimColor, look.swimPrint = color, pattern
                assert(fit(look) == mesh)
                count = count + 1
            end
        end
        for build = 1, 9 do
            for fitness = 1, 7 do
                look.build, look.fitness = build, fitness
                assert((fit(look) == mesh) == (build == 5 and fitness == 4))
            end
        end
    end
end
assert(loads == 4 and count == 2 * #cuts * #Fabrics.palette * #Fabrics.prints)

-- Check the actual independent mesh IDs, including the different offsets of tops and bottoms.
for body, rig in ipairs({"male", "female"}) do
    for _, item in ipairs(require("games.linden.character.klint.swim")) do
        local look = setmetatable({body = body}, {__index = item[3]})
        if look.swim then
            assert(Swimwear.names[look.swim] == item[1] and not Pieces.suit(look.swim))
        else
            local slot = look.swimTop and "swimTop" or "swimBottom"
            local id = look[slot]
            local mesh = id + (look.swimTop and 100 or 6)
            assert(Pieces[slot][id] == item[1] and not select(2, Pieces.previous(slot, id)))
            if look.swimTop then assert(Swimwear.topCut(id) == mesh) end
            local prefix = look.swimTop and "tops-" or "bottoms-"
            local parts = {worn = {}}
            local function add(name, file, kind, color, shape, library)
                assert(library.path == "assets/characters/swimwear-klint-" .. prefix .. rig .. ".glb")
                parts[name] = {kind = kind, color = color}
                return parts[name]
            end
            local legs = Swimwear.half(look, add, parts, slot, "54", {}, 123)
            assert(parts[slot .. mesh].variant == look[slot .. "Print"])
            assert(parts[slot .. mesh].color == Fabrics.palette[look[slot .. "Color"]])
            assert(parts[slot .. "Edge" .. mesh].variant == 1 and parts[slot .. "Trim" .. mesh].kind == 1)
            assert(look.swimTop and not legs or look.swimBottom and legs and legs == parts[slot .. "Legs" .. mesh])
        end
    end
end
assert(loads == 8)
print("PASS swimwear | " .. count .. " dye and print combinations, 63 shapes, separate stocking meshes")
