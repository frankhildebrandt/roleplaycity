local Horizon = require("games.linden.scenery.horizon")
local Ground = require("games.linden.scenery.ground")
local Plan = require("games.linden.baked")
local Shelf = require("engine.client.shelf")
local Tiles = require("engine.client.tiles")
local Grid = require("engine.world.grid")
-- The place changes again and again before the meshes for the last one have arrived. The new view has to appear anyway.
local jobs, quiet = {}, function() end
TerrainBatch = TerrainBatch or {new = function() return {add = quiet} end}

local function mesh()
    return {upload = quiet, bytes = function() return 1 end, release = quiet}
end

local function request()
    local job = {answer = "waiting"}
    function job:state() return self.answer end
    function job:mesh() return Geometry.new() end
    function job:numbers() return {} end
    job.drop = quiet
    jobs[#jobs + 1] = job
    return job
end

local function answer(state)
    for _, job in ipairs(jobs) do job.answer = state end
    jobs = {}
end

local patch = Ground.patch
Ground.patch = mesh
local baked = {world = {request = request}, plan = Plan, shelf = function(self, address) return Shelf.new(self, address) end}

for _, state in ipairs({"ready", "absent"}) do
    local grid = Grid.new(48, 100, function(cell) cell.doors = {} end)
    local tiles, horizon = Tiles.new(grid, {tile = mesh}, baked), Horizon.new(baked)
    tiles.batch = {}
    local function update(x)
        local deadline = tiles:update({x = x, z = 0}, 1)
        horizon:update({x = x, z = 0}, false, tiles, deadline, {})
    end
    repeat
        update(0)
        answer("ready")
    until not horizon.required and not tiles.pending and tiles.cx == 0
    for _ = 1, 3 do
        update(48)
        answer(state)
    end
    for _ = 1, 100 do
        update(96)
        answer(state)
    end
    assert(tiles.cx == 96 and not horizon.required and not tiles.pending, "The view never arrives: " .. state)
    assert(tiles.shelf.count == 0 and horizon.shelf.count == 0)
end
Ground.patch = patch
