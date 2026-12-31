if not ... then package.path = "./?/init.lua;" .. package.path end

local Garden = require("games.linden.scenery.city.garden")
local Planting = require("games.linden.klint.planting")
local draw = require("tests.plant_probe")

-- The limits are the triangles of the same beds before their plants had roots.
local beds = {
    {name = "hedge", earth = 0.19, sway = 0.05, limits = {422, 212, 212},
        draw = function(k, seed) Garden.hedge(k, {seed = seed}) end},
    {name = "lime", earth = 0.486, sway = 0.02, skip = 1, limits = {765, 314, 314},
        draw = function(k, seed) Garden.lime(k, {seed = seed}) end},
    {name = "park bed", earth = 0, sway = 0.09, limits = {724, 120},
        draw = function(k, seed) Planting.border(k, 6.8, seed) end},
    {name = "lot", earth = 0, sway = 0.09, limits = {3615, 500},
        draw = function(k, seed) Planting.border(k, 30, seed, true) end},
}
for _, bed in ipairs(beds) do
    local shapes = {}
    for seed = 0, 40 do
        for detail = 0, #bed.limits - 1 do
            local g = draw(bed.draw, seed, detail)
            assert(g.count <= bed.limits[detail + 1], ("%s: %d triangles at level %d"):format(bed.name, g.count, detail))
            for i = 1 + (bed.skip or 0), #g.roots do
                local root = g.roots[i]
                assert(math.abs(root.y - bed.earth) < 0.002, bed.name .. ": the root misses the earth")
                assert(root.low < root.y, bed.name .. ": a plant floats above the earth")
                assert(root.top - root.y < 1.4*root.h and root.sway <= bed.sway, bed.name .. ": too much wind")
            end
            if detail == 0 then
                assert(#g.roots >= 5 and not shapes[g.sum], bed.name .. ": two seeds share one planting")
                shapes[g.sum] = true
            end
        end
    end
end
print("PASS rooted_beds • hedges, limes and Klint beds with masked leaves, roots in the earth, calm feet and old budgets")
