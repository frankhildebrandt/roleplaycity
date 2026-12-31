if not ... then package.path = "./?/init.lua;" .. package.path end

local Frame = require("games.linden.scenery.city.frame")
local Mesh = require("games.linden.scenery.streets.mesh")
local Refuge = require("games.linden.scenery.streets.refuge")
local Rails = require("games.linden.klint.furniture.rails")
local Ireland = require("games.linden.klint.quarters.ireland")
local apartments = require("games.linden.klint.breakers.apartments")
local draw = require("tests.plant_probe")

-- Find a local function that a module keeps to itself.
local function inner(owner, name)
    for i = 1, 60 do
        local key, value = debug.getupvalue(owner, i)
        if key == name then return value end
    end
    error("Missing " .. name)
end

local landing = inner(inner(require("games.linden.klint.transit.stops"), "build"), "landing")
local terrace = inner(apartments, "terrace")
local palette = setmetatable({}, {__index = function() return 0xb0a590 end})

-- The island follows the road in world axes, so it only takes the place of the frame.
local function refuge(k, seed)
    local mesh = Mesh.new(k.g, {x = 0, z = 0}, k.detail)
    local sign = seed % 2 == 0 and 1 or -1
    mesh.ground = function() return k.y end
    Refuge.draw(mesh, {x = k.x, y = k.y, z = k.z, sign = sign, w = 1.54, d = 3.95, item = {fallen = true}})
end

local function terraces(k, seed)
    terrace(k, {palette = palette, d = 6, variant = 1, floors = 2, seed = 3*seed}, 2, 5.6, 1.8)
end

local function planter(k, seed)
    Rails.planter.draw(k, {seed = seed})
end

-- Every box names the height of its earth, the reach of its plants from the middle of each bed along and across it, and
-- the triangles its plants had as closed balls. New earth counts as part of the plants it carries.
local beds = {
    {name = "refuge", draw = refuge, earth = 0.114, along = 1.84, across = 0.62, stems = 12, fixed = true,
        limits = {384, 144, 144, 144}},
    {name = "planter", draw = planter, earth = 0.70, along = 1.90, across = 0.52, stems = 18, limits = {636, 224, 224}},
    {name = "bus stop", draw = function(k) landing(k) end, earth = 0.658, along = 3.96, across = 1.60, stems = 0,
        limits = {144, 144}},
    {name = "terrace", draw = terraces, earth = 0.444, along = 2.8, across = 2.85, stems = 0, limits = {70}},
}
for _, address in ipairs({"126 Anchor Street", "133 Anchor Street"}) do
    local count = address == "126 Anchor Street" and 2 or 3
    beds[#beds + 1] = {name = address, along = 7.5, across = 1.6, stems = 18*count, wall = 0.06,
        draw = function(k) Ireland[address](k, {w = 14}) end, limits = {318*count, 38*count}}
end

local function check(bed, g)
    for _, root in ipairs(g.roots) do
        assert(not bed.earth or math.abs(root.y - bed.earth) < 0.005, bed.name .. ": the root misses the earth")
        assert(root.low < root.y, bed.name .. ": a plant floats above the earth")
        assert(root.sway < 0.05, bed.name .. ": too much wind")
        assert(not bed.wall or root.back > bed.wall, bed.name .. ": a plant grows into the wall")
        for _, p in ipairs(root.stems) do
            assert(p.foot < root.y, bed.name .. ": a stem starts above the earth")
            assert(p.y > root.y + 0.12, bed.name .. ": a stem has to carry its flower clear of the earth")
        end
    end
    -- A road runs north and south, whatever the heading of the probe.
    local along, across = g.along, g.across
    if bed.fixed then along, across = math.max(along, across), math.min(along, across) end
    assert(along <= bed.along and across <= bed.across,
        ("%s: reaches %.2f along and %.2f across"):format(bed.name, along, across))
end

for _, bed in ipairs(beds) do
    local shapes = {}
    for seed = 0, 40 do
        for detail = 0, #bed.limits - 1 do
            local g = draw(bed.draw, seed, detail)
            assert(g.planted <= bed.limits[detail + 1],
                ("%s: %d triangles at level %d"):format(bed.name, g.planted, detail))
            assert(not g.ball, bed.name .. ": leaves and flowers are no balls")
            assert(#g.roots > 0)
            check(bed, g)
            if detail == 0 then
                local stems = 0
                for _, root in ipairs(g.roots) do stems = stems + #root.stems end
                assert(stems >= bed.stems, bed.name .. ": too few flowers")
                assert(not shapes[g.sum], bed.name .. ": two beds share one planting")
                shapes[g.sum] = true
            end
        end
    end
end
print("PASS street_beds • refuge, planters, bus stop, terraces and Irish boxes rooted within old budgets")
