local Folder = require("tests.world_cache.folder")
local Kiln = require("tests.world_cache.kiln")
local Bake = require("engine.bake")
-- The generator reads a source that the index of the release does not list. However that one changes, nobody may get what
-- belongs to an older state, no matter what the release says and how often the game starts again.
local folder = Folder.new()
local world, shipped = folder.path .. "/world", folder:at("shipped")
local base, late = folder:write("base.lua", "base"), folder.path .. "/late.lua"
local sources, outcome = {list = {base}}, WorldCache.outcome
local reads, built, neighbour, written = true, 0, 7, 0
package.loaded["engine.bake.sources"] = sources

local function bundle(value)
    local result = WorldBundle.new()
    result:numbers({value})
    return result
end

local plan = {count = 2, index = shipped, builder = "tests.world_cache.fixture",
              name = function(block) return "48/" .. block .. "/0" end, square = function(block) return block, 0, 48 end}

-- The late source only shapes the first square. The other one never changes.
local function value(block)
    return block == 0 and reads and tonumber(folder:read("late.lua")) or neighbour
end

package.preload[plan.builder] = function()
    return function(block)
        built = built + 1
        if reads and block == 0 then sources.list[2] = late end
        return bundle(value(block))
    end
end

-- A release that knows these sources has built this value for the first square.
local function publish(list, first)
    local index = WorldIndex.new()
    assert(index:create(shipped, list, 2))
    assert(index:note(0, bundle(first)) and index:note(1, bundle(neighbour)))
    index:close()
end

local function shown(block)
    local state, job = Kiln.read(WorldCache.open(world, shipped), plan.name(block), block, 0)
    return state == "ready" and job:numbers()[1] or nil
end

-- One start of the game with this late source: nothing wrong before, the right thing afterwards. The player may leave
-- after a few squares.
local function start(number, squares)
    if number then folder:write("late.lua", tostring(number)) end
    local left = squares or math.huge
    package.loaded[plan.builder], sources.list = nil, {base}
    for block = 0, 1 do assert(not shown(block) or shown(block) == value(block), "An old block before baking") end
    assert(Bake.run(world, plan, function()
        left = left - 1
        if left >= -1 then return 0, 0 end
    end, function(block, result) if block == 1 and result == outcome.written then written = written + 1 end end))
    collectgarbage()
    collectgarbage()
    for block = 0, 1 do
        assert(shown(block) == value(block) or squares and not shown(block), ("Block %d is not %d"):format(block, value(block)))
    end
end

local function clear()
    for _, name in ipairs({"index", "extras"}) do os.remove(world .. "/" .. name) end
end

publish({base}, 1)
start(2)
start(1)
start(3)
start()
start(1)
start(3, 0)
start(1, 0)
start(3)
local before = built
start()
assert(built == before, "Nothing has changed, but the baker builds again")

-- A release that lists the source speaks for this computer again. The next one may leave it out once more.
publish({base, late}, 3)
start()
assert(built == before)
start(4)
publish({base}, 4)
start(5)
publish({base}, 5)
start(6, 0)
start(5, 0)
start(7)

-- Nobody had an index until now. The first one comes without the source, just when that one changes.
clear()
os.remove(shipped)
start(2)
publish({base}, 2)
start(3)
start(2, 0)
start(3)

-- The unchanged neighbour has kept its file all along.
assert(written == 1, "An unchanged square was written again")

-- The generator no longer needs the source. After one full comparison the releases count again, whatever happens to it.
reads = false
folder:write("base.lua", "simple")
publish({base}, 7)
start()
assert(folder:read("world/extras") == "" and not folder:read("world/index"), "An old doubt never ends")
before = built
start(9)
assert(built == before, "The release does not count")
reads = true

-- Neither does the release count if its index has another size.
clear()
local short = WorldIndex.new()
assert(short:create(shipped, {base, late}, 1) and short:note(0, bundle(3)))
short:close()
start()
local own = WorldIndex.new()
assert(own:open(world .. "/index") and own:size() == 2)
own:close()
package.loaded["engine.bake.sources"], package.preload[plan.builder], package.loaded[plan.builder] = nil, nil, nil
