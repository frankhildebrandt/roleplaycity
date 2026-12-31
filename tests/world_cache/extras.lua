local Folder = require("tests.world_cache.folder")
local Kiln = require("tests.world_cache.kiln")
local Bake = require("engine.bake")
-- The generator reads a source that the index of the release does not list. However that one changes, nobody may get what
-- belongs to an older state, no matter what the release says and how often the game starts again.
local folder = Folder.new()
local world, shipped = folder.path .. "/world", folder:at("shipped")
local base, late = folder:write("base.lua", "base"), folder.path .. "/late.lua"
local built = 0
local sources = {list = {base}}
package.loaded["engine.bake.sources"] = sources

local function bundle(value)
    local result = WorldBundle.new()
    result:numbers({value})
    return result
end

local plan = {count = 2, index = shipped, builder = "tests.world_cache.fixture",
              name = function(block) return "48/" .. block .. "/0" end, square = function(block) return block, 0, 48 end}
package.preload[plan.builder] = function()
    return function()
        built = built + 1
        sources.list[2] = late
        return bundle(tonumber(folder:read("late.lua")))
    end
end

-- A release that knows these sources has built this value.
local function publish(list, value)
    local index = WorldIndex.new()
    assert(index:create(shipped, list, 2))
    for block = 0, 1 do assert(index:note(block, bundle(value))) end
    index:close()
end

local function shown(block)
    local state, job = Kiln.read(WorldCache.open(world, shipped), plan.name(block), block, 0)
    return state == "ready" and job:numbers()[1] or nil
end

-- One start of the game with this late source: nothing wrong before, the right thing afterwards. The player may leave
-- after a few squares.
local function start(value, squares)
    if value then folder:write("late.lua", tostring(value)) end
    local expected, left = tonumber(folder:read("late.lua")), squares or 2
    package.loaded[plan.builder], sources.list = nil, {base}
    for block = 0, 1 do assert(not shown(block) or shown(block) == expected, "An old block before baking") end
    assert(Bake.run(world, plan, function()
        left = left - 1
        if left >= -1 then return 0, 0 end
    end))
    collectgarbage()
    collectgarbage()
    for block = 0, 1 do
        assert(shown(block) == expected or squares and not shown(block), ("Block %d is not %d"):format(block, expected))
    end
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

-- A release that lists the source speaks for this computer again.
publish({base, late}, 3)
start()
assert(built == before and not folder:read("world/extras"))
publish({base}, 1)
start()
start(1)
start(3)

-- Neither does the release count if its index has another size.
for _, name in ipairs({"index", "extras"}) do os.remove(world .. "/" .. name) end
local short = WorldIndex.new()
assert(short:create(shipped, {base, late}, 1) and short:note(0, bundle(3)))
short:close()
start()
local own = WorldIndex.new()
assert(own:open(world .. "/index") and own:size() == 2)
own:close()
for _, name in ipairs({"base.lua", "late.lua", "world/index", "world/lock", "world/extras"}) do folder:at(name) end
package.loaded["engine.bake.sources"], package.preload[plan.builder], package.loaded[plan.builder] = nil, nil, nil
