local Folder = require("tests.world_cache.folder")
local Kiln = require("tests.world_cache.kiln")
local live, bundle, read = Kiln.live, Kiln.bundle, Kiln.read
local red, blue = 0xcc2211, 0x1122cc
local expected = {[red] = live(red), [blue] = live(blue)}
assert(expected[red] ~= expected[blue] and expected[red] == live(red))

local folder = Folder.new()
local source = folder:write("source.lua", "red")
local missing = folder.path .. "/later.lua"
local world = folder.path .. "/world"
local kept, written = WorldCache.outcome.kept, WorldCache.outcome.written
local none = folder.path .. "/none"

-- A new directory holds nothing. The baker starts an index, and one baker at a time is enough.
local first = WorldCache.open(world, none)
assert(read(first, "1/0/0", 0, 0) == "absent")
local bakery = assert(WorldCache.bakery(world, none, 3, 1e9))
assert(not WorldCache.bakery(world, none, 3, 1e9), "Two bakers share a directory")
assert(not bakery:informed() and not bakery:fresh("1/0/0", 0))
assert(bakery:describe({source, missing}) and bakery:informed())
assert(bakery:finish("1/0/0", 0, bundle(red)) == written)
assert(bakery:finish("1/0/1", 1, bundle(blue)) == written)
assert(bakery:fresh("1/0/0", 0) and not bakery:fresh("1/0/1", 0) and not bakery:fresh("1/0/2", 2))

-- The same buffers come back, with their numbers, also for a game that has been running all along.
local function check(reader, name, block, color)
    local state, job = read(reader, name, block, 0)
    assert(state == "ready" and job:mesh():fingerprint() == expected[color])
    local lamps = job:numbers()
    assert(#lamps == 3 and lamps[1] == 1.5 and lamps[3] == 0xffeedd)
end
local reader = WorldCache.open(world, none)
check(reader, "1/0/0", 0, red)
check(reader, "1/0/1", 1, blue)
local state, empty = read(reader, "1/0/0", 0, 1)
assert(state == "ready" and empty:mesh():triangles() == 0 and #empty:numbers() == 0)
state, empty = read(reader, "1/0/0", 0, 2)
assert(state == "ready" and empty:mesh():triangles() == 0 and empty:numbers()[3] == 5)
assert(read(reader, "1/0/1", 0, 0) == "absent", "A block took the file of another one")
assert(read(reader, "1/0/2", 2, 0) == "absent" and read(reader, "1/0/9", 9, 0) == "absent")
clock.sleep(2050)
check(first, "1/0/0", 0, red)

-- An unchanged world stays valid across runs. New sources that turn up late do not disturb it.
bakery = nil
collectgarbage()
collectgarbage()
bakery = assert(WorldCache.bakery(world, none, 3, 1e9))
assert(bakery:informed() and bakery:fresh("1/0/0", 0))
local late = folder:write("late.lua", "late")
reader = WorldCache.open(world, none)
check(reader, "1/0/0", 0, red)
assert(bakery:describe({source, missing, late}) and bakery:fresh("1/0/0", 0))
check(WorldCache.open(world, none), "1/0/1", 1, blue)
read(reader, "1/0/0", 0, 0)
clock.sleep(2050)
check(reader, "1/0/0", 0, red)

-- Nobody trusts the files after any source has changed, until the baker has compared them. It only writes the others.
local function rebake(change, second)
    bakery = nil
    collectgarbage()
    collectgarbage()
    change()
    assert(read(WorldCache.open(world, none), "1/0/0", 0, 0) == "absent", "Old files survived a change")
    bakery = assert(WorldCache.bakery(world, none, 3, 1e9))
    assert(not bakery:informed() and bakery:describe({source, missing, late}))
    assert(bakery:finish("1/0/0", 0, bundle(red)) == kept)
    assert(read(WorldCache.open(world, none), "1/0/1", 1, 0) == "absent")
    return bakery:finish("1/0/1", 1, bundle(second))
end
assert(rebake(function() folder:write("source.lua", "RED") end, red) == written)
check(WorldCache.open(world, none), "1/0/1", 1, red)
assert(rebake(function() folder:write("later.lua", "") end, red) == kept)
assert(rebake(function() os.remove(late) end, blue) == written)
check(WorldCache.open(world, none), "1/0/1", 1, blue)

-- Damage of any kind leads back to the generator and makes room for a new file.
local intact = folder:read("world/blocks/1/0/0")
local function damage(text)
    folder:write("world/blocks/1/0/0", text)
    assert(read(WorldCache.open(world, none), "1/0/0", 0, 0) == "absent")
    assert(not folder:read("world/blocks/1/0/0") and not bakery:fresh("1/0/0", 0))
    assert(bakery:finish("1/0/0", 0, bundle(red)) == written and folder:read("world/blocks/1/0/0") == intact)
end
damage("")
damage(intact:sub(1, 100))
damage(intact:sub(1, 300))
for _, place in ipairs({5, 20, math.floor(#intact / 2)}) do
    damage(intact:sub(1, place - 1) .. string.char((intact:byte(place) + 1) % 256) .. intact:sub(place + 1))
end

-- An index that came with the game knows every block, so nothing has to be built only to compare it.
local index, shipped = WorldIndex.new(), folder:at("shipped")
assert(index:create(shipped, {source, missing, late}, 3, 1e9))
assert(index:note(0, bundle(red)) and index:note(1, bundle(red)))
bakery, reader, first = nil, nil, nil
collectgarbage()
collectgarbage()
assert(os.remove(world .. "/index"))
bakery = assert(WorldCache.bakery(world, shipped, 3, 1e9))
assert(bakery:informed() and bakery:fresh("1/0/0", 0) and not bakery:fresh("1/0/1", 1))
reader = WorldCache.open(world, shipped)
check(reader, "1/0/0", 0, red)
assert(read(reader, "1/0/1", 1, 0) == "absent")
assert(bakery:finish("1/0/1", 1, bundle(red)) == written)
check(reader, "1/0/1", 1, red)

-- A mesh that nobody wants any more leaves the memory at once, not when the collector finds its job.
local unwanted = select(2, read(reader, "1/0/1", 1, 0))
assert(unwanted:state() == "ready")
unwanted:drop()
assert(not pcall(unwanted.mesh, unwanted), "A dropped mesh stays")
folder:write("source.lua", "other")
assert(not WorldIndex.new():open(shipped))

-- A model from before the notes began has none. Baking must stop there instead of leaving something out.
local early = Geometry.new()
early:box(0, 0, 0, 1, 1, 1, 1)
WorldCache.note(true)
local noted = Geometry.new()
local works, reason = pcall(noted.stamp, noted, early, 0, 0, 0, 0, {red})
assert(not works and reason:find("Geometry without notes"))
assert(not pcall(function() WorldBundle.new():add(early) end))
WorldCache.note(false)
noted = Geometry.new()
noted:stamp(early, 0, 0, 0, 0, {red})
assert(noted:triangles() == 12)

-- An order always gets an answer, even if the reader goes away first.
local job = WorldCache.open(world, none):request("1/0/0", 0, 0)
collectgarbage()
collectgarbage()
Kiln.settle(job)

-- Without a place to write the game goes on without baked meshes.
assert(not WorldCache.bakery(source .. "/world", none, 3, 1e9))
assert(read(WorldCache.open(source .. "/world", none), "1/0/0", 0, 0) == "absent")
Geometry.clearPlants()
