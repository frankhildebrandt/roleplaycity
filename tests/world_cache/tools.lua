local Folder = require("tests.world_cache.folder")
local Plan = require("games.linden.baked")
-- The baker of a player and the one that makes the index of a release use the same sources. Otherwise the baker takes its
-- own ones for extras, and no release would ever count.
local folder = Folder.new()
local world = folder.path .. "/world"
local share = process.start({"index", folder.path, "--share", "1", "--shares", tostring(Plan.count)}, true)
local baker = process.start({"bake", world}, true)
assert(baker:write("0 0\n"))

local function list(path, ready)
    local index, limit = WorldIndex.new(), clock.now() + 60
    while not (ready() and index:open(path)) do
        assert(clock.now() < limit, "No index at " .. path)
        clock.sleep(20)
    end
    local sources = index:sources()
    index:close()
    return sources
end

local known = {}
for _, name in ipairs(list(folder:at(Plan.index:match("[^/]+$") .. ".1"), function() return share:status() == 0 end)) do
    known[name] = true
end
local sources = list(world .. "/index", function() return true end)
baker = nil
collectgarbage()
collectgarbage()
assert(#sources > 1000 and known["./games/linden/baked/builder.lua"])
for _, name in ipairs(sources) do assert(known[name] or not name:find("^%./engine/"), "Only the baker reads " .. name) end
