if not ... then package.path = "./?/init.lua;" .. package.path end

local Plan = require("games.linden.island.streets.plan")
local avenues = require("games.linden.island.streets.avenues")
local Trees = require("games.linden.scenery.nature.trees")
local Species = require("games.linden.scenery.nature.species")
local Mesh = require("tests.nature_mesh")
local totals, species, count = {0, 0, 0}, {}, 0

-- Only branch tips reach this far above the root collar. Compare them across the two closer levels.
local function point(self, x, y, z, leaf)
    Mesh.point(self, x, y, z, leaf)
    if leaf then
        self.leaves = self.leaves + 1
        self.vertices[("%.4f/%.4f/%.4f"):format(x, y, z)] = true
    elseif y > self.root.h * 0.35 and x*x + z*z > self.reach then
        self.branch[("%.4f/%.4f/%.4f"):format(x, y, z)] = true
    end
end

local function size(set)
    local n = 0
    for _ in pairs(set) do n = n + 1 end
    return n
end

local function build(tree, form, detail)
    local g = Mesh.new()
    g.point, g.branch, g.vertices, g.leaves = point, {}, {}, 0
    g.reach = (tree.h * form.radius * 0.29)^2
    Trees.broadleaf(g, 0, 0, 0, tree, detail)
    local root = g.roots[1]
    assert(#g.roots == 1 and not g.root and root.bark and root.leaves)
    assert(root.h == tree.h and (root.card or root.flex == form.flex) and root.yaw == tree.yaw)
    assert(root.key == 1 + tree.variant + 64 * detail)
    assert(root.crown >= 2.08 and root.radius + root.h * root.flex * 0.028 <= root.h * 0.32)
    assert(root.card or size(g.vertices) > g.leaves / 2, "Leaf sprays collapsed into a closed hull")
    totals[detail + 1] = totals[detail + 1] + g.triangles
    return g
end

local function check(tree)
    local form = Species.forms.broadleaf[tree.variant]
    species[form.name] = true
    count = count + 1
    local near, middle, far = build(tree, form, 0), build(tree, form, 1), build(tree, form, 2)
    assert(near.triangles <= 630 and middle.triangles <= 250 and far.triangles == 2)
    assert(size(middle.branch) >= 3, "Missing main branches")
    for tip in pairs(middle.branch) do assert(near.branch[tip], "Branch moved between levels") end
end

for _, road in ipairs(Plan.roads) do avenues(road, check) end
assert(count == 205 and species.lime and species.birch and species.oak and species.alder)
assert(totals[1] < 115000 and totals[2] <= 45000 and totals[3] == 2 * count)
print(("%d avenue trees, %d / %d / %d triangles"):format(count, totals[1], totals[2], totals[3]))

-- The town, park and quay use the same cached branches above a rigid planter.
local Props = require("games.linden.scenery.props")
local Furniture = require("games.linden.scenery.city.furniture")
local townTrees, pots, blossoms = 0, 0, {}

local function probe()
    local g = Mesh.new()
    function g:box()
        assert(not self.root)
        self.triangles = self.triangles + 12
    end
    function g:still()
        local p = assert(self.root)
        if p.key then return Mesh.still(self) end
        assert(p.leaves and p.top > p.h * 0.75 and p.top <= p.h * 1.05)
        self.root = nil
    end
    function g:triangle(x, y, z, u, v, w, a, b, c, color)
        Mesh.triangle(self, x, y, z, u, v, w, a, b, c, color)
        if self.root and not self.root.key and color > 0x800000 and color < 0x1000000 then
            self.bloom = math.max(self.bloom or 0, y, v, b)
            blossoms[color] = true
        end
    end
    return g
end

require("games.linden.scenery.city.plan")(function(kind, x, z)
    if kind ~= "tree" and kind ~= "pot" then return end
    local item = {seed = math.floor(x * 13 + z * 17) % 97}
    for detail = 0, 2 do
        local g = probe()
        Furniture[kind](g, 0, 0, detail, item)
        local p = g.roots[1]
        assert(p and not g.root)
        if kind == "tree" then
            assert(p.y == 0.46 and p.bark and p.leaves and p.key and p.key > 64*detail)
            assert(p.key <= 64*detail + 30 and p.h >= 7 and p.h < 8)
            assert(g.triangles < ({760, 280, 40})[detail+1])
        else
            assert(#g.roots == 1 and not p.key and p.y > 0.68 and p.leaves)
            assert(g.bloom > 1.1 and g.triangles <= (detail == 0 and 620 or 70))
        end
    end
    if kind == "tree" then townTrees = townTrees + 1 else pots = pots + 1 end
end)
-- Collect the three quay tiles, including the park, at the furthest detail.
local world = require("engine.world").new(require("games.linden.layout"))
local street, park = require("games.linden.scenery.street"), require("games.linden.scenery.park")
local quay = 0
for i = -1, 1 do
    local cell, g = world.grid:get(i, 0), probe()
    function g:oval() assert(not self.root) end
    street(g, cell, 2)
    if cell.park then park(g, cell, 2) end
    for _, tree in ipairs(g.roots) do assert(tree.key and tree.bark and tree.leaves) end
    quay = quay + #g.roots
end
assert(quay == 24)

local indoor = probe()
Props.plant(indoor, 0, 1.13, 0, 0.56)
assert(#indoor.roots == 0 and indoor.triangles > 0)
assert(townTrees == 31 and pots == 12 and size(blossoms) >= 10)
print(("%d town trees, %d quay trees, %d planters"):format(townTrees, quay, pots))
