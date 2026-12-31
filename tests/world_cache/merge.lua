local Folder = require("tests.world_cache.folder")
local Index = require("engine.bake.index")
-- The index of a release appears complete or not at all.
local folder = Folder.new()
local source, target = folder:write("source.lua", "same"), folder:at("OSX-arm64.index")
local plan = {count = 4}

local function share(number, blocks, value, size)
    local path, index = folder:at("OSX-arm64.index." .. number), WorldIndex.new()
    assert(index:create(path, {source}, size or plan.count))
    for _, block in ipairs(blocks) do
        local bundle = WorldBundle.new()
        bundle:numbers({block + value})
        assert(index:note(block, bundle))
    end
    index:close()
    return path
end

local function fails(shares, reason)
    local works, message = pcall(Index.merge, target, plan, shares)
    assert(not works and message:find(reason), message)
end

local first = share(1, {0, 2}, 0)
fails({first, share(2, {1}, 0)}, "Square 3 has no label")
assert(not folder:read("OSX-arm64.index"), "Half an index looks like a whole one")
Index.merge(target, plan, {first, share(2, {1, 3}, 0)})
local complete = assert(folder:read("OSX-arm64.index"))
local index = WorldIndex.new()
assert(index:open(target) and index:size() == 4 and not folder:read("OSX-arm64.index.draft"))
index:close()

-- A later failure leaves the complete one alone, whichever way it comes about.
fails({first, share(2, {3}, 5)}, "Square 1 has no label")
fails({first, share(2, {1, 3}, 5, 5)}, "belongs to another world")
fails({first, folder.path .. "/lost"}, "belongs to another world")
assert(folder:read("OSX-arm64.index") == complete)
Index.merge(target, plan, {first, share(2, {1, 3}, 5)})
assert(folder:read("OSX-arm64.index") ~= complete)
folder:at("OSX-arm64.index.draft")
