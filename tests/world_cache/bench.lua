local Shelf = require("engine.client.shelf")
local Scenery = require("games.linden.scenery")
local World = require("engine.world")
local Layout = require("games.linden.layout")
local Tiles = require("engine.client.tiles")
local Horizon = require("games.linden.scenery.horizon")
local plan = require("games.linden.baked")
-- Streams the static world along a straight way without a window: "live" or from a directory. Prints the processor time
-- of the first view and of each frame. Nothing reaches a graphics card.
local route = {x = 0, z = 10, dx = 14 / 60, frames = 1800}

local function percentile(values, share)
    return values[math.max(1, math.ceil(#values * share))]
end

return function(directory, quality)
    quality = tonumber(quality) or 2
    local baked = directory ~= "live" and {
        plan = plan, world = WorldCache.open(directory, plan.index),
        shelf = function(self, address) return Shelf.new(self, address) end,
    } or nil
    local built, original, tile = 0, Scenery.tile, nil
    tile = function(...) built = built + 1 return original(...) end
    local world = World.new(Layout)
    local tiles = Tiles.new(world.grid, setmetatable({tile = tile}, {__index = Scenery}), baked)
    local horizon = Horizon.new(baked)
    tiles.transition = 0.3
    tiles:setQuality(quality, quality)
    horizon:setQuality(quality, quality)
    local player = {x = route.x, z = route.z}
    local function frame(warmup)
        local start = clock.now()
        local deadline = tiles:update(player, warmup and 10 or nil, warmup)
        horizon:update(player, warmup, tiles, deadline, world.objects)
        return (clock.now() - start) * 1000
    end
    local first = clock.now()
    repeat frame(true) until tiles.synchronized and not tiles.pending and not horizon.required
    first = (clock.now() - first) * 1000
    local warm, times = built, {}
    for i = 1, route.frames do
        player.x = player.x + route.dx
        times[i] = frame(false)
        clock.sleep(math.max(0, math.floor(8 - times[i])))
    end
    table.sort(times)
    local sum = 0
    for _, time in ipairs(times) do sum = sum + time end
    print(("%s %d first view %.0f ms (%d tiles built), %d frames: sum %.0f ms, p50 %.3f, p95 %.2f, p99 %.2f, max %.1f ms, %d tiles built")
        :format(baked and "baked" or "live", quality, first, warm, #times, sum, percentile(times, 0.5), percentile(times, 0.95),
                percentile(times, 0.99), times[#times], built - warm))
end
