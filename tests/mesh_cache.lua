local Grid = require("engine.world.grid")
local Tiles = require("engine.client.tiles")
local Cache = require("engine.client.mesh_cache")
local Horizon = require("games.linden.scenery.horizon")

-- Numeric detail keys and distant patch keys may be active at the same time.
local function pressure(mesh, live)
    local unit = 32768
    local cache = Cache.new(3 * unit)
    local function entry(id, level, bytes)
        local g = mesh("tile")
        function g:bytes() return bytes end
        local tile = {cell = {id = id}, detail = level, mesh = g}
        cache:keep(tile)
        return tile
    end
    local first, middle, last = entry(0, 0, 0), entry(0, 1, unit), entry(1, 0, 64)
    assert(cache:take(middle) == middle.mesh and not cache:take(middle))
    middle.mesh:release()
    local large = entry(0, 2, unit + 1)
    assert(not live[first.mesh] and live[last.mesh] and cache.bytes == 2 * unit + 1)
    local replaced = entry(0, 2, unit)
    assert(not live[large.mesh] and live[replaced.mesh] and cache.bytes == 2 * unit)
    assert(not live[entry(2, 0, 4 * unit).mesh] and live[last.mesh])
    cache:clear()
    assert(cache.bytes == 0 and not live[last.mesh] and not live[replaced.mesh])
end

-- Travel back after abandoning a partial view. Reuse only geometry, never pruned cells or door state.
local function returnTrip(mesh, live)
    local grid = Grid.new(48, 512, function() end)
    local scenery = {cacheBytes = 128 * 1024 * 1024, tile = function() return mesh("tile") end}
    local tiles, horizon = Tiles.new(grid, scenery), Horizon.new()
    local function visit(x, partial)
        local point = {x = x, z = 0}
        local deadline = tiles:update(point, partial and 0 or 10)
        horizon:update(point, true, tiles, deadline)
        assert((tiles.pending ~= nil) == (partial or false))
        for _, tile in pairs(tiles.loaded) do assert(live[tile.mesh]) end
        for _, patch in pairs(horizon.patches) do assert(live[patch.mesh]) end
    end

    visit(0)
    local id = grid:get(0, 0).id
    local first = tiles.loaded[id]
    local key = "-24/24/0"
    local ground = assert(horizon.patches[key]).mesh
    visit(480, true)
    visit(960)
    assert(not tiles.loaded[id] and not grid.cache[id] and not horizon.patches[key])
    visit(0)
    local nextTile = tiles.loaded[id]
    assert(nextTile.cell ~= first.cell and nextTile.mesh == first.mesh)
    assert(horizon.patches[key].mesh == ground)
    visit(-480)
    tiles:release()
    assert(tiles.cache.bytes == 0 and not live[ground] and not live[first.mesh])
end

return function(mesh, live)
    pressure(mesh, live)
    returnTrip(mesh, live)
end
