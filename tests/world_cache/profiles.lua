local Shelf = require("engine.client.shelf")
local Tiles = require("engine.client.tiles")
local Grid = require("engine.world.grid")
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
-- Another graphics profile and back while the old tiles still fade out. Their meshes return without the disk, and orders
-- that nobody needs any more must not keep the others waiting.
local now, clockNow, quiet = 0, clock.now, function() end
-- Each look at the clock takes a moment, so a frame only has time for some of the tiles.
clock.now = function()
    now = now + 0.0001
    return now
end

local function mesh()
    return {upload = quiet, bytes = function() return 32768 end, release = quiet}
end

-- The disk answers after one frame.
local function disk(state)
    local function request()
        local due = now + 1 / 60
        return {state = function() return now < due and "waiting" or state end, mesh = mesh, drop = quiet}
    end
    local plan = {name = tostring, tile = function(tile) return tile.cell.id, tile.detail end}
    return {world = {request = request}, plan = plan, shelf = function(self, address) return Shelf.new(self, address) end}
end

local function size(list)
    local count = 0
    for _ in pairs(list) do count = count + 1 end
    return count
end

local profiles = {}
for i = 2, 3 do
    local options = Options.read()
    Presets.apply(options, i)
    profiles[i] = Options.graphics(options)
end
local medium, high = profiles[2], profiles[3]

-- Arrive at one place, walk a few steps, then switch to medium for some frames and back, once or several times.
local function switch(state, from, to, frames, times)
    local grid = Grid.new(48, 100, function(cell) cell.doors = {} end)
    local tiles = Tiles.new(grid, {tile = mesh, cacheBytes = 128 * 1024^2}, disk(state))
    local function play(count, profile, x, warmup)
        for _ = 1, count do
            now = now + 1 / 60
            tiles.transition = profile.transition
            tiles:setQuality(profile.range, profile.detail, profile.lod)
            tiles:update({x = x, z = 0}, warmup and 10 or nil, warmup)
        end
    end
    play(60, high, from, true)
    play(5, high, to)
    for _ = 1, times do
        play(frames, medium, to)
        play(frames, high, to)
    end
    play(300, high, to)
    local label = ("%s, from %.1f to %.1f, %d times %d frames"):format(state, from, to, times, frames)
    assert(#tiles.queue == 0 and size(tiles.loaded) == 81, size(tiles.loaded) .. " of 81 tiles: " .. label)
    assert(tiles.shelf.count == 0, "An order without a tile stays: " .. label)
end

-- Some places lie right where the level of detail changes. From 8.4 to 5 many tiles do so at once.
for _, state in ipairs({"ready", "absent"}) do
    for _, way in ipairs({{0, 0}, {8.4, 5}, {8.4, 8.4}, {20, 17.5}, {27.9, 24}}) do
        for _, frames in ipairs({1, 2, 3, 5, 9, 20, 40}) do
            for _, times in ipairs({1, 4}) do switch(state, way[1], way[2], frames, times) end
        end
    end
end
clock.now = clockNow
