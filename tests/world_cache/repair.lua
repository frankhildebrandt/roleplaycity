local Folder = require("tests.world_cache.folder")
local Kiln = require("tests.world_cache.kiln")
local red, blue = 0xcc2211, 0x1122cc
local folder, outcome = Folder.new(), WorldCache.outcome
local world, none, shipped = folder.path .. "/world", folder.path .. "/none", folder:at("shipped")
local source = folder:write("source.lua", "red")
local bakery

-- Only one baker works at a time, so let the last one go first.
local function close()
    bakery = nil
    collectgarbage()
    collectgarbage()
end

local function open(index, budget)
    close()
    bakery = assert(WorldCache.bakery(world, index, 3, budget or 1e9))
    assert(bakery:describe({source}))
    return bakery
end

local function shows(index, name, block, color)
    local state, job = Kiln.read(WorldCache.open(world, index), name, block, 0)
    return state == "ready" and job:mesh():fingerprint() == Kiln.live(color)
end

-- Another processor may have rounded differently where the index of a release was made. A block that does not match it
-- never carries its label. It counts under its own, on this computer only.
local index = WorldIndex.new()
assert(index:create(shipped, {source}, 3))
assert(index:note(0, Kiln.bundle(red)) and index:note(1, Kiln.bundle(red)))
open(shipped)
assert(bakery:finish("1/0/0", 0, Kiln.bundle(red)) == outcome.written and not folder:read("world/index"))
assert(bakery:finish("1/0/1", 1, Kiln.bundle(blue)) == outcome.written)
assert(bakery:fresh("1/0/0", 0) and bakery:fresh("1/0/1", 1))
assert(shows(shipped, "1/0/0", 0, red) and shows(shipped, "1/0/1", 1, blue))
close()
assert(os.remove(world .. "/index"))
assert(Kiln.read(WorldCache.open(world, shipped), "1/0/1", 1, 0) == "absent", "A block passes for one it does not match")
open(shipped)
assert(bakery:fresh("1/0/0", 0) and not bakery:fresh("1/0/1", 1))

-- The generator may use a source that the index of the release does not list. What this computer has learnt then ends with
-- the next change of that source, and a new index of a release counts.
local late, first = folder:write("late.lua", "1"), folder:at("first")
index = WorldIndex.new()
assert(index:create(first, {source}, 3) and index:note(2, Kiln.bundle(red)))
open(first)
assert(bakery:describe({source, late}) and bakery:finish("1/0/2", 2, Kiln.bundle(blue)) == outcome.written)
open(first)
assert(bakery:fresh("1/0/2", 2))
folder:write("late.lua", "2")
open(first)
assert(not bakery:fresh("1/0/2", 2) and not shows(first, "1/0/2", 2, blue), "A changed source goes unnoticed")
assert(bakery:finish("1/0/2", 2, Kiln.bundle(red)) == outcome.written)
close()
for _, name in ipairs({"blocks/1/0/2", "index", "extras"}) do os.remove(world .. "/" .. name) end

-- What this computer knows about an older world goes away when a release brings its own index.
close()
folder:write("world/index", "old")
open(shipped)
assert(not folder:read("world/index"))

-- A damaged model takes the blocks along that need it, so the next baker restores both.
open(none)
assert(bakery:finish("1/0/0", 0, Kiln.bundle(red)) == outcome.kept)
local models = folder:list("world/shared")
assert(#models >= 4)
for _, name in ipairs(models) do
    local path = "world/shared/" .. name
    local intact = folder:read(path)
    for _, text in ipairs({"", intact:sub(1, -2), intact:sub(1, -2) .. string.char((intact:byte(-1) + 1) % 256)}) do
        folder:write(path, text)
        assert(not shows(none, "1/0/0", 0, red))
        assert(not folder:read("world/blocks/1/0/0"), "The baker would skip a block that nobody can read")
        open(none)
        assert(not bakery:fresh("1/0/0", 0) and bakery:finish("1/0/0", 0, Kiln.bundle(red)) == outcome.written)
        assert(folder:read(path) == intact and shows(none, "1/0/0", 0, red))
    end
end

-- The files never take more than allowed. A full cache still replaces a block by one that fits.
local function occupied()
    local total = 0
    for _, name in ipairs(folder:list("world/blocks/1/0")) do total = total + #folder:read("world/blocks/1/0/" .. name) end
    for _, name in ipairs(folder:list("world/shared")) do total = total + #folder:read("world/shared/" .. name) end
    return total
end
folder:write("world/holiday.jpg", ("x"):rep(20000))
local full, size = occupied(), #folder:read("world/blocks/1/0/0")
open(none, full + size - 100)
assert(bakery:finish("1/0/2", 2, Kiln.bundle(red)) == outcome.refused and not folder:read("world/blocks/1/0/2"))
local function small()
    local bundle = WorldBundle.new()
    bundle:numbers({1, 2, 3})
    return bundle
end
open(none, full)
assert(bakery:finish("1/0/0", 0, small()) == outcome.written and occupied() < full)
assert(bakery:finish("1/0/0", 0, Kiln.bundle(red)) == outcome.written and occupied() == full)
open(none, 1000)
assert(bakery:finish("1/0/2", 2, Kiln.bundle(red)) == outcome.refused)
assert(bakery:finish("1/0/0", 0, small()) == outcome.written, "A smaller block always helps")
assert(#folder:read("world/holiday.jpg") == 20000)
Geometry.clearPlants()
