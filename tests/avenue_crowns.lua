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
    assert(root.h == tree.h and root.flex == form.flex and root.yaw == tree.yaw)
    assert(root.key == 1 + tree.variant + 64 * detail)
    assert(root.crown >= 2.08 and root.radius + root.h * root.flex * 0.028 <= root.h * 0.32)
    assert(size(g.vertices) > g.leaves / 2, "Leaf sprays collapsed into a closed hull")
    totals[detail + 1] = totals[detail + 1] + g.triangles
    return g
end

local function check(tree)
    local form = Species.forms.broadleaf[tree.variant]
    species[form.name] = true
    count = count + 1
    local near, middle, far = build(tree, form, 0), build(tree, form, 1), build(tree, form, 2)
    assert(near.triangles <= 630 and middle.triangles <= 120 and far.triangles <= 23)
    assert(size(middle.branch) >= 3, "Missing main branches")
    for tip in pairs(middle.branch) do assert(near.branch[tip], "Branch moved between levels") end
end

for _, road in ipairs(Plan.roads) do avenues(road, check) end
assert(count == 205 and species.lime and species.birch and species.oak and species.alder)
assert(totals[1] < 115000 and totals[2] <= 22020 and totals[3] <= 4715)
print(("%d avenue trees, %d / %d / %d triangles"):format(count, totals[1], totals[2], totals[3]))
