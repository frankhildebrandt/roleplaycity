local Folder = require("tests.world_cache.folder")
local Kiln = require("tests.world_cache.kiln")
local plan = require("games.linden.baked")
local Shelf = require("engine.client.shelf")
local World = require("engine.world")
local Layout = require("games.linden.layout")
local Scenery = require("games.linden.scenery")
local Ground = require("games.linden.scenery.ground")
-- Bakes a few real squares and compares every mesh with the one the game builds itself: the quay, Klint
-- with parked bicycles, a wood and the old town.
local places = {{0, 0}, {384, 12336}, {-2880, -2496}, {960, -1104}}

local function build(kind, item, objects)
    WorldCache.note(false)
    if kind == "tile" then return Scenery.tile(item.cell, item.detail) end
    return Ground.patch(item, objects), item.lamps
end

local function same(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do if math.abs(a[i] - b[i]) > 1e-3 * math.max(1, math.abs(a[i])) then return false end end
    return true
end

local function items(world, block)
    local x, z, size = plan.square(block)
    local list = {}
    if size == 48 then
        local cell = world.grid:at(x + 24, z + 24)
        for detail = 0, 2 do list[#list + 1] = {"tile", {cell = cell, detail = detail}} end
        list[#list + 1] = {"patch", {x = x, z = z, size = size, near = true}}
    end
    for _, full in ipairs({false, true}) do list[#list + 1] = {"patch", {x = x, z = z, size = size, full = full}} end
    return list
end

-- Order an item and pick it up when the loader is done.
local function fetch(baked, kind, item)
    local shelf = Shelf.new(baked, plan[kind])
    shelf:expect({item})
    for _, job in pairs(shelf.jobs) do Kiln.settle(job) end
    return shelf, item
end

local world, blocks = World.new(Layout), {}
for _, place in ipairs(places) do
    for _, size in ipairs({48, 192}) do
        local cell = {x = math.floor((place[1] + 24) / size) * size, z = math.floor((place[2] + 24) / size) * size}
        blocks[#blocks + 1] = assert(plan.patch({x = cell.x - 24, z = cell.z - 24, size = size}))
    end
end
local folder = Folder.new()
local bakery = assert(WorldCache.bakery(folder.path, folder.path .. "/none", plan.count, 1e9))
assert(bakery:describe({"engine/main.lua"}))
local builder = require(plan.builder)
WorldCache.note(true)
Geometry.clearPlants()
for _, block in ipairs(blocks) do
    assert(bakery:finish(plan.name(block), block, builder(plan.square(block))) == WorldCache.outcome.written)
end
WorldCache.note(false)
Geometry.clearPlants()

local baked = {world = WorldCache.open(folder.path, folder.path .. "/none"), plan = plan}
local meshes = 0
for _, block in ipairs(blocks) do
    for _, entry in ipairs(items(world, block)) do
        local kind, item = unpack(entry)
        local mesh, job = Shelf.mesh(fetch(baked, kind, item))
        assert(mesh and mesh ~= "waiting", "Missing " .. plan.name(block))
        local live, lamps = build(kind, item, world.objects)
        assert(mesh:fingerprint() == live:fingerprint(), ("Another %s in %s"):format(kind, plan.name(block)))
        assert(not lamps or same(lamps, job:numbers()))
        meshes = meshes + 1
    end
    local x, z, size = plan.square(block)
    local cell = size == 48 and world.grid:at(x + 24, z + 24)
    local lawn = cell and Scenery.lawn(cell)
    if lawn then
        repeat until lawn:grow()
        local job = Shelf.take(fetch(baked, "lawn", cell))
        assert(job and same(lawn.samples, job:numbers()), "Another lawn in " .. plan.name(block))
    end
end
Geometry.clearPlants()
print(("%d squares, %d identical meshes"):format(#blocks, meshes))
