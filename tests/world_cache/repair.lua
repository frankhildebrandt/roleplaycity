local Folder = require("tests.world_cache.folder")
local Kiln = require("tests.world_cache.kiln")
local red, blue = 0xcc2211, 0x1122cc
local folder, outcome = Folder.new(), WorldCache.outcome
local world, none, shipped = folder.path .. "/world", folder.path .. "/none", folder:at("shipped")
local source = folder:write("source.lua", "red")
local bakery

-- Only one baker works at a time, so let the last one go first.
local function open(index, budget)
    bakery = nil
    collectgarbage()
    collectgarbage()
    bakery = assert(WorldCache.bakery(world, index, 3, budget or 1e9))
    if not bakery:informed() then assert(bakery:begin({source})) end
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
os.remove(world .. "/index")
assert(Kiln.read(WorldCache.open(world, shipped), "1/0/1", 1, 0) == "absent", "A block passes for one it does not match")
open(shipped)
assert(bakery:fresh("1/0/0", 0) and not bakery:fresh("1/0/1", 1))

-- What this computer knows about an older world goes away when a release brings its own index.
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
assert(bakery:finish("1/0/2", 2, Kiln.bundle(red)) == outcome.failed and not folder:read("world/blocks/1/0/2"))
local function small()
    local bundle = WorldBundle.new()
    bundle:numbers({1, 2, 3})
    return bundle
end
open(none, full)
assert(bakery:finish("1/0/0", 0, small()) == outcome.written and occupied() < full)
assert(bakery:finish("1/0/0", 0, Kiln.bundle(red)) == outcome.written and occupied() == full)
open(none, 1000)
assert(bakery:finish("1/0/2", 2, Kiln.bundle(red)) == outcome.failed)
assert(bakery:finish("1/0/0", 0, small()) == outcome.written, "A smaller block always helps")
assert(#folder:read("world/holiday.jpg") == 20000)
Geometry.clearPlants()
