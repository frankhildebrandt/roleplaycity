-- Writes the index that goes with a release: the label of every square for exactly these sources. Several processes
-- share the squares, and one merges their results.
local Index = {}

-- Label every square whose number leaves this remainder. Nothing but the index is written. The process that asked for
-- it holds the other end of the input, so an abandoned share stops.
function Index.share(path, plan, remainder, shares)
    local sources, build = require("engine.bake.sources").list, require(plan.builder)
    local index = WorldIndex.new()
    assert(index:create(path, sources, plan.count), "Cannot write " .. path)
    local known = #sources
    for block = remainder, plan.count - 1, shares do
        assert(not WorldCache.abandoned(), "Nobody waits for this share any more")
        local bundle = build(plan.square(block))
        if #sources > known then
            assert(index:describe(sources))
            known = #sources
        end
        assert(index:note(block, bundle))
    end
end

-- Every share must speak for the present sources, and together they must know every square. The file gets its name only once
-- it is complete, so whatever fails leaves the one before or none.
function Index.merge(path, plan, shares)
    local parts, sources = {}, {}
    for i, name in ipairs(shares) do
        parts[i] = WorldIndex.new()
        assert(parts[i]:open(name) and parts[i]:size() == plan.count, name .. " belongs to another world")
        for _, source in ipairs(parts[i]:sources()) do sources[#sources + 1] = source end
    end
    local index, draft = WorldIndex.new(), path .. ".draft"
    assert(index:create(draft, sources, plan.count), "Cannot write " .. draft)
    for block = 0, plan.count - 1 do
        assert(index:adopt(block, parts[block % #parts + 1]), "Square " .. block .. " has no label")
    end
    index:close()
    os.remove(path)
    assert(os.rename(draft, path))
end

-- Run all shares side by side and leave a single file.
function Index.write(directory, path, game, plan, count)
    local names, children = {}, {}
    for i = 1, count do
        names[i] = path .. "." .. i
        children[i] = process.start({"index", directory, "--game", game, "--share", tostring(i), "--shares", tostring(count)}, true)
    end
    for i, child in ipairs(children) do
        while not child:status() do clock.sleep(50) end
        assert(child:status() == 0, "Share " .. i .. " of the world index failed")
    end
    Index.merge(path, plan, names)
    for _, name in ipairs(names) do os.remove(name) end
end

return Index
