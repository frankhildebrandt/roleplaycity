local Folder = require("tests.world_cache.folder")
local Kiln = require("tests.world_cache.kiln")
local Bake = require("engine.bake")
-- A full disk or an exhausted budget only holds back what has to be written. Squares that have not changed stay in use.
local folder = Folder.new()
local world, none = folder.path .. "/world", folder.path .. "/none"
local source, make, outcome = folder:write("source.lua", "old"), WorldCache.bakery, WorldCache.outcome
package.loaded["engine.bake.sources"] = {list = {source}}
local count, larger, built = 12, 0, 0

local function bundle(block)
    local values = {block}
    if block < larger then for i = 2, 50 do values[i] = i / 13 end end
    local result = WorldBundle.new()
    result:numbers(values)
    return result
end

local plan = {count = count, index = none, builder = "tests.world_cache.fixture",
              name = function(block) return "48/" .. block .. "/0" end, square = function(block) return 48 * block, 0, 48 end}
package.preload[plan.builder] = function()
    return function(x)
        built = built + 1
        return bundle(x / 48)
    end
end

local function occupied()
    local total = 0
    for _, name in ipairs(folder:list("world/blocks/48")) do
        total = total + #folder:read("world/blocks/48/" .. name .. "/0")
    end
    return total
end

-- One start of the game. Returns how many squares can be read, how many were built and how often nothing could be written.
local function start(budget, reserve)
    local before, refused, ready = built, 0, 0
    package.loaded[plan.builder] = nil
    WorldCache.bakery = function(path, index, blocks) return make(path, index, blocks, budget, reserve) end
    Bake.run(world, plan, function() return 0, 0 end, function(_, result)
        if result ~= outcome.kept and result ~= outcome.written then refused = refused + 1 end
    end)
    collectgarbage()
    collectgarbage()
    local reader = WorldCache.open(world, none)
    for block = 0, count - 1 do
        local state, job = Kiln.read(reader, plan.name(block), block, 0)
        if state == "ready" then
            assert(#job:numbers() == (block < larger and 50 or 1), "A square shows an old state")
            ready = ready + 1
        end
    end
    return ready, built - before, refused
end

local plenty, reserve = 1e9, 1e6
assert(start(plenty, reserve) == count)
local limit = occupied()

-- The first squares grow. They do not fit, but all others stay. The next start does not build everything in vain again.
larger = 5
folder:write("source.lua", "new")
local ready, tried = start(limit, reserve)
assert(ready == count - larger and tried == count, "Unchanged squares are lost")
ready, tried = start(limit, reserve)
assert(ready == count - larger and tried <= 3 and occupied() <= limit, "A full cache keeps the baker busy")
assert(start(plenty, reserve) == count)

-- Below the reserve nothing is written at all, not even an index. The game goes on without the files.
folder:write("source.lua", "third")
larger = 2
local index, size = folder:read("world/index"), occupied()
local held, _, refused = start(plenty, 1e18)
assert(held == 0 and refused == 0 and folder:read("world/index") == index and occupied() == size)
os.remove(world .. "/index")
start(plenty, 1e18)
assert(not folder:read("world/index") and occupied() == size, "The index takes the last room")
assert(start(plenty, reserve) == count)
WorldCache.bakery = make
package.loaded["engine.bake.sources"], package.preload[plan.builder], package.loaded[plan.builder] = nil, nil, nil
