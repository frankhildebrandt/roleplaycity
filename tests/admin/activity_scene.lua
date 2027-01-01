local Tiles = require("engine.client.tiles")
local Cache = require("engine.client.mesh_cache")
local Horizon = require("games.linden.scenery.horizon")

-- A view with known gaps: 9 cells, one of them missing and one still coarse, and 4 distant patches, 1 missing.
return function()
    local cells, loaded = {}, {}
    for id = 1, 9 do
        cells[id] = {id = id}
        if id > 1 then loaded[id] = {detail = 2} end
    end
    local queue = {{cell = cells[1], detail = 0}, {cell = cells[2], detail = 0}}
    local tiles = setmetatable({cells = cells, loaded = loaded, queue = queue, cache = Cache.new(8 * 1024 * 1024)}, Tiles)
    for id = 20, 21 do
        tiles.cache:keep({cell = {id = id}, detail = 0, mesh = {bytes = function() return 1024 * 1024 end, release = function() end}})
    end
    local scene = {tiles = tiles, lawns = {work = {}}, uploaded = 0}
    scene.horizon = setmetatable({patches = {}, required = {a = {}, b = {}, c = {}, d = {}}, queue = {{}}}, Horizon)
    scene.objects = {queue = {{}, {}, {}}, retired = {{}}, cache = {{}, {}, {}, {}, {}},
        groups = {batches = {tally = function() return 7, 10, 20, 30, 2 end}}}
    scene.renderer = {workload = function() return 20, 6, scene.uploaded end}
    return scene
end
