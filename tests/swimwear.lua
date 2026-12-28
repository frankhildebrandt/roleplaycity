local Fabrics = require("games.linden.character.fabrics")
local Stockings = require("games.linden.character.stockings")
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

local loadSwimwear = assert(loadfile("games/linden/character/swimwear.lua"))
setfenv(loadSwimwear, setmetatable({Rig = Rig}, {__index = _G}))
local Swimwear = loadSwimwear()
for _, look in ipairs({{}, {swim = 1}, {swim = 0}, {swim = 24}}) do
    assert(Swimwear.fit(look) == nil)
end
assert(loads == 0 and #Swimwear.names == 20 and Swimwear.names[1] == "Keine Bademode")
local seen = {}
for _, name in ipairs(Swimwear.names) do
    assert(name:find("%S") and not seen[name])
    seen[name] = true
end
assert(Swimwear.names[18] == "Schnürbikini")
assert(Swimwear.names[19] == "Triangel-Bikini · Knapp" and Swimwear.names[20] == "Bandeau-Bikini · Knapp")

local animated = {"blink1", "speech", "smile", "brow"}
local function fit(look)
    local texture, calls = {}, 0
    local parts = {{color = 0xe9c5af}}
    local targets = {shape = look.build .. look.fitness}
    local function add(name, file, kind, color, shape, rig)
        local body = look.body == 1 and "male" or "female"
        assert(rig.path == "assets/characters/swimwear-" .. body .. ".glb")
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
    for swim = 2, #Swimwear.names do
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
assert(loads == 2 and count == 2 * (#Swimwear.names - 1) * #Fabrics.palette * #Fabrics.prints)
print("PASS swimwear | " .. count .. " dye and print combinations, 63 shapes, separate stocking meshes")
