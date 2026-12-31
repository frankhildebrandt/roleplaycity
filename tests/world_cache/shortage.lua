local Folder = require("tests.world_cache.folder")
local Kiln = require("tests.world_cache.kiln")
local Bake = require("engine.bake")
-- The disk is full just when the generator meets a new source. Nothing that follows from this source may count before its
-- name is written down, and the next start with some room repairs everything.
local folder = Folder.new()
local world, shipped = folder.path .. "/world", folder:at("shipped")
local base, late = folder:write("base.lua", "base"), folder:write("late.lua", "1")
local sources, make, outcome = {list = {base}}, WorldCache.bakery, WorldCache.outcome
local count, built, written = 5, 0, {}
package.loaded["engine.bake.sources"] = sources

local function bundle(value)
    local result = WorldBundle.new()
    result:numbers({value})
    return result
end

local plan = {count = count, index = shipped, builder = "tests.world_cache.fixture",
              name = function(block) return "48/" .. block .. "/0" end, square = function(block) return 48 * block, 0, 48 end}

-- The late source shapes all squares but the first two.
local function value(block)
    return block < 2 and 7 or 10 * block + tonumber(folder:read("late.lua"))
end

package.preload[plan.builder] = function()
    return function(x)
        built = built + 1
        if x >= 96 then sources.list[2] = late end
        return bundle(value(x / 48))
    end
end

local function publish(list)
    local index = WorldIndex.new()
    assert(index:create(shipped, list, count))
    for block = 0, count - 1 do assert(index:note(block, bundle(value(block)))) end
    index:close()
end

-- Every square is right or missing. Returns how many can be read.
local function ready()
    collectgarbage()
    collectgarbage()
    local reader, found = WorldCache.open(world, shipped), 0
    for block = 0, count - 1 do
        local state, job = Kiln.read(reader, plan.name(block), block, 0)
        if state == "ready" then
            assert(job:numbers()[1] == value(block), ("Square %d shows an old state"):format(block))
            found = found + 1
        end
    end
    return found
end

-- One start of the game. The player may leave after some squares.
local function start(reserve, squares)
    local left = squares or math.huge
    package.loaded[plan.builder], sources.list = nil, {base}
    WorldCache.bakery = function(path, index, blocks, budget) return make(path, index, blocks, budget, reserve) end
    local done = Bake.run(world, plan, function()
        left = left - 1
        if left >= -1 then return 0, 0 end
    end, function(block, result)
        if result == outcome.written then written[block] = (written[block] or 0) + 1 end
    end)
    return done, ready()
end

local plenty, none = 1e6, 1e18
local function forget()
    for _, name in ipairs({"index", "extras", "../shipped"}) do os.remove(world .. "/" .. name) end
end

-- The files are there, but the index has only seen the first two squares when the disk fills up.
assert(start(plenty))
forget()
start(plenty, 2)
local before = built
local done, found = start(none)
assert(not done and found == 2 and built == before + 1, "The baker goes on without its sources")
folder:write("late.lua", "2")
assert(ready() == 2)
publish({base, late})
done, found = start(plenty)
assert(done and found == count, "The next start does not repair the cache")
assert(written[0] == 1 and written[1] == 1 and written[4] == 2, "Unchanged squares were written again")

-- The player leaves before a new index has met the source again. The first release does not list it, and it changes.
forget()
assert(start(plenty))
folder:write("base.lua", "neutral")
start(plenty, 2)
publish({base})
folder:write("late.lua", "3")
assert(ready() <= 2)
done, found = start(plenty)
assert(done and found == count and written[0] == 1)

-- An index that cannot be replaced or extended keeps what it knew.
local path, index = folder:at("single"), WorldIndex.new()
assert(index:create(path, {base}, 2) and index:note(0, bundle(1)))
assert(index:describe({late}) and index:note(1, bundle(2)))
index:close()
assert(os.ensureDirectory(path .. ".tmp"))
assert(not index:create(path, {base}, 2) and not index:note(0, bundle(5)))
index:close()
local known = WorldIndex.new()
assert(known:open(path) and #known:sources() == 2)
WorldCache.bakery = make
package.loaded["engine.bake.sources"], package.preload[plan.builder], package.loaded[plan.builder] = nil, nil, nil
