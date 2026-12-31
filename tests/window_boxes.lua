if not ... then package.path = "./?/init.lua;" .. package.path end

local Mexico = require("games.linden.klint.quarters.mexico")
local Moscow = require("games.linden.klint.quarters.moscow")
local Skyline = require("games.linden.klint.civic.skyline")
local dressing = require("games.linden.klint.oldtown.dressing")
local draw = require("tests.plant_probe")

-- One flat with a balcony or a window is enough to draw the box of its street.
local function balcony(address)
    local plans = {[0] = {doors = {}}, {spaces = {}}, {spaces = {{kind = "balcony", x1 = -1.5, x2 = 1.5, z1 = 1, z2 = 0}}}}
    plans[2].spaces[2], plans[2].spaces[1] = plans[2].spaces[1], {kind = "room"}
    return function(k) Moscow[address](k, {homes = {top = 2, d = 0, heights = {0, 0}, plans = plans}}) end
end
local function window(address)
    local plans = {[0] = {openings = {{face = "front", at = 0, width = 1.6, low = 1, high = 2.6}}}, {openings = {}}, {openings = {}}}
    return function(k) Mexico[address](k, {homes = {plans = plans}}) end
end
local function casa(k)
    Skyline.shelter(k, {address = "1 Chain Street", w = 17.9, d = 32, h = 26, face = 1, trim = 2, stone = 3})
end
local function facade(k, seed)
    dressing(k, {seed = seed, w = 12, d = 0, floors = 2}, {pitch = 3, width = 0.56, height = 1.8, side = 1, accent = "planters"})
end

-- The wall lies behind the box at the given depth. The limits are the triangles of the balls that stood
-- for plants before, less those of the new earth and trough.
local windows = {
    {name = "36 Chain Street", draw = balcony("36 Chain Street"), earth = 1.206, wall = -0.36, limits = {214, 70}},
    {name = "47 East Cut Avenue", draw = balcony("47 East Cut Avenue"), earth = 1.206, wall = -0.36, limits = {214, 70}},
    {name = "3 Chain Street", draw = window("3 Chain Street"), earth = 0.97, wall = 0, limits = {408, 168}},
    {name = "6 Chain Street", draw = window("6 Chain Street"), earth = 0.97, wall = 0, limits = {408, 168}},
    {name = "5 Chain Street", draw = Mexico["5 Chain Street"], earth = 4.89, wall = 0.72, limits = {408, 168}},
    {name = "Casa del Sol", draw = casa, earth = 5.432, wall = 16, boxes = 7, limits = {1414, 1666}},
    {name = "oldtown", draw = facade, wall = 0.11, limits = {190}},
}

local function checkBox(name, root, box)
    assert(#root.stems >= 6 and #root.stems % 3 == 0, name .. ": too few flowers")
    assert(root.low < root.y and root.back > box.wall, name .. ": plants leave the box towards the wall")
    for _, p in ipairs(root.stems) do
        assert(p.foot < root.y, name .. ": a stem starts above the earth")
        assert(p.y > root.y + 0.12, name .. ": a stem has to carry its flower clear of the earth")
    end
    for _, petal in ipairs(root.petals) do
        local best = math.huge
        for _, p in ipairs(root.stems) do
            best = math.min(best, (petal.x-p.x)^2 + (petal.y-p.y)^2 + (petal.z-p.z)^2)
        end
        assert(best < 0.17^2, ("%s: a petal floats %.0f mm away from its stem"):format(name, 1000*best^0.5))
    end
end

local palettes = {}
for _, box in ipairs(windows) do
    local shapes, colors = {}, {}
    for seed = 0, 24 do
        for detail = 0, #box.limits - 1 do
            local g = draw(box.draw, seed, detail)
            assert(g.planted <= box.limits[detail + 1],
                ("%s: %d triangles at level %d"):format(box.name, g.planted, detail))
            assert(not g.ball, box.name .. ": a blossom needs petals instead of a ball")
            assert(#g.roots == (box.boxes or 1), box.name)
            for _, root in ipairs(g.roots) do
                assert(not box.earth or math.abs(root.y - box.earth) < 0.002, box.name .. ": the root misses the earth")
                assert(root.sway < 0.03 and #root.petals > 0)
                if detail == 0 then checkBox(box.name, root, box) end
                for _, petal in ipairs(root.petals) do colors[petal.color] = true end
            end
            if detail == 0 then
                assert(not shapes[g.sum], box.name .. ": two windows share one planting")
                shapes[g.sum] = true
            end
        end
    end
    local names = {}
    for color in pairs(colors) do names[#names + 1] = color end
    table.sort(names)
    palettes[table.concat(names, " ")] = true
end
local kinds = 0
for _ in pairs(palettes) do kinds = kinds + 1 end
assert(kinds >= 5, "Every neighbourhood grows its own colours")
print("PASS window_boxes • rooted flowers, clear walls, no twin windows, own colours and old budgets")
