package.path = "./?.lua;./?/init.lua;" .. package.path

local Game = require("games.linden")
local World = require("engine.world")
local Atlas = require("games.linden.island.atlas")
local Levels = require("games.linden.levels")
local Fleet = require("games.linden.vehicles")
local Lanes = require("games.linden.island.lanes")
local Plan = require("games.linden.island.streets.plan")
local Surface = require("games.linden.island.streets.surface")
local Refuges = require("games.linden.island.streets.refuges")
local world = World.new(Game.layout)
local floor = Levels.view(world, 0)
local sample, base = world.terrain.sampler(), world.terrain.sampler(true)
world.vehicles = Fleet.new(world)
local crossings, entrances, trees, heads = 0, 0, 0, 0

-- Walk three parallel paths through every cut, with all ten bays occupied.
local function walk(r, t)
    local left, right = -r.radius - 2.1, r.radius + 2.1
    if r.quay and math.abs(t) < 72 then left, right = -4.5, 6.1 end
    if t == r.refuge then right = right + Refuges.flare(0) end
    for _, shift in ipairs({-1.3, 0, 1.3}) do
        local x, z = Plan.point(r, t + shift, left)
        local player = {x = x, z = z, state = {floor = 0}}
        local u, v = Plan.point(r, t + shift, right)
        floor:move(player, u - x, v - z, Game.radius)
        assert(math.abs(player.x - u) + math.abs(player.z - v) < 0.001, "Blocked crossing on " .. r.road.name)
        for offset = left, right, 0.10 do
            local a, b = Plan.point(r, t + shift, offset)
            local y = floor:height(a, b)
            assert(math.abs(y - sample(a, b)) < 0.00001)
            assert(y - base(a, b) < 0.016, "Raised lip across " .. r.road.name)
        end
    end
    crossings = crossings + 1
end

for _, r in ipairs(Plan.roads) do
    for t = r.a, r.b, 2 do
        local x, z = Plan.point(r, t, 0)
        assert(Lanes.nearest(x, z) <= -r.radius + 0.001, "Detached pavement")
        assert(Surface.lift(x, z) < 0.016, "Kerb across carriageway")
    end
    for _, t in ipairs(r.cross) do walk(r, t) end
    if r.refuge then walk(r, r.refuge) end
    for _, drive in ipairs(r.drives or {}) do
        for t = drive[2] - drive[3], drive[2] + drive[3], 0.25 do
            local x, z = Plan.point(r, t, drive[1] * (r.radius + 0.045))
            assert(math.abs(Surface.lift(x, z) - 0.015) < 0.0001, "High kerb at driveway")
        end
        entrances = entrances + 1
    end
end

-- Collect the real streamed cells once, even where two or more streets meet.
local seen, tiles = {}, {}
local function collect(cell)
    if not cell.streets or seen[cell.id] then return end
    seen[cell.id] = true
    tiles[#tiles + 1] = cell
end
for _, r in ipairs(Plan.roads) do
    local x, z = Plan.point(r, r.a, 0)
    local u, v = Plan.point(r, r.b, 0)
    world.grid:visit(x - 10, z - 10, u + 10, v + 10, collect)
end

-- Keep arrivals open and put a collider in every cell touched by the footprint.
local function solid(item)
    local x, z, w, d = item.x, item.z, item.w / 2, item.d / 2
    if item.kind == "avenue" then
        trees = trees + 1
        assert(Lanes.nearest(x, z) > 0.8)
        assert(math.abs(Surface.lift(x, z) - 0.115) < 0.0001)
    else
        heads = heads + 1
        assert(not world:blocked(x - Refuges.offset, z, Game.radius))
    end
    for _, target in pairs(Atlas.targets) do
        assert(math.abs(x - target.x) > w + 2 or math.abs(z - target.z) > d + 2, target.id)
    end
    assert(world:blocked(x, z, Game.radius))
    world.grid:visit(x - w, z - d, x + w, z + d, function(cell)
        for _, box in ipairs(cell.solids) do if box == item then return end end
        error("Missing " .. item.kind .. " collision in neighbouring cell")
    end)
end

for _, cell in ipairs(tiles) do
    for _, item in ipairs(cell.streets) do
        if item.kind == "avenue" or item.kind == "refuge" then solid(item) end
    end
end
assert(crossings >= 20 and entrances >= 10 and trees > 150 and heads >= 4)
assert(Surface.lift(-960, -6480) == 0 and not world.grid:at(-960, -6480).streets)
print(("%d crossings, %d driveways, %d trees, %d refuge heads"):format(crossings, entrances, trees, heads))
require("tests.street_drive")(world)
require("tests.street_geometry")(world, tiles)
