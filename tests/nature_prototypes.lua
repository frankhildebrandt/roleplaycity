local Mesh = require("tests.nature_mesh")
local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local Shrubs = require("games.linden.scenery.nature.shrubs")

local keys, treeCount = {}, 0
local function tree(kind, variant, detail)
    local form = Species.forms[kind][variant]
    local h = form.height * (form.name == "pine" and 0.74 or 1)
    local a, b, hit = Mesh.new(), Mesh.new(), Mesh.new()
    local plant = {variant = variant, h = h, yaw = 0}
    Trees[kind](a, 0, 0, 0, plant, detail)
    plant.h, plant.yaw = h * 1.62, 1.73
    Trees[kind](b, 11, 72, -15, plant, detail)
    hit.hit = true
    Trees[kind](hit, 1, 0, 2, plant, detail)
    local p, q = a.roots[1], b.roots[1]
    assert(not a.root and not b.root and not hit.root and #hit.roots == 1)
    assert((p.card or p.key > 0 and p.key <= 192 and not keys[p.key]) and p.key == q.key and q.key == hit.roots[1].key)
    assert(p.bark and (p.card or p.crown >= 2.08) and (kind == "fir" and p.needles or kind == "broadleaf" and p.leaves))
    assert(p.radius + p.h * p.flex * 0.028 <= p.h * (kind == "fir" and 0.19 or 0.32))
    assert(math.abs(p.signature - q.signature) < 0.00001 and a.triangles == b.triangles)
    if not p.card then keys[p.key] = true end
    treeCount = treeCount + 1
    return a.triangles
end

for _, kind in ipairs({"fir", "broadleaf"}) do
    for variant in pairs(Species.forms[kind]) do
        local near, middle, far = tree(kind, variant, 0), tree(kind, variant, 1), tree(kind, variant, 2)
        assert(near > 2.3 * middle and middle > far)
        assert(near <= 950 and middle <= 250 and far == 2, "A distant tree is a picture")
    end
end
assert(treeCount == 66 * 3)

-- Shrub silhouettes must fit both the hedge and the gust allowance at all scales.
local radius
local cell = {x = 48, z = -96, nature = {clear = function(_, _, r) radius = r return true end}}
local function height() return 7 end
local seen, limits = {}, {160, 20, 8}
for _, biome in ipairs({"forest", "grass", "field", "sand", "rock"}) do
    for i = 1, 32 do
        for detail = 0, 2 do
            local g = Mesh.new()
            Shrubs.place(g, cell, 41, -80, biome, i/33, detail, height)
            local p = g.roots[1]
            assert(not g.root and p and p.x == -7 and p.y == 7 and p.z == 16 and p.flex == 2)
            assert(p.radius + p.h * p.flex * 0.028 <= radius)
            assert(p.key >= 193 and p.key <= 252 and g.triangles <= limits[detail+1])
            if seen[p.key] then assert(math.abs(seen[p.key] - p.signature) < 0.00001) end
            seen[p.key] = p.signature
        end
    end
end
for key = 193, 252 do assert(seen[key], key) end
