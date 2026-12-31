local Grid = require("engine.world.grid")
local Layout = require("games.linden.layout")
local Scenery = require("games.linden.scenery")
local Ground = require("games.linden.scenery.ground")
-- Runs the generators of the game for one square. The order of the meshes follows games/linden/baked/init.lua.
local grid = Grid.new(Layout.size, Layout.extent, Layout.generate)

local function patch(bundle, square)
    bundle:add(Ground.patch(square, Layout.objects), square.lamps)
end

local function lawn(bundle, cell)
    local work = Scenery.lawn(cell)
    if not work then return bundle:skip() end
    repeat until work:grow()
    bundle:numbers(work.samples)
end

return function(x, z, size)
    local bundle = WorldBundle.new()
    local cell = size == grid.size and grid:at(x + size / 2, z + size / 2)
    if cell then
        for detail = 0, 2 do bundle:add(Scenery.tile(cell, detail)) end
        patch(bundle, {x = x, z = z, size = size, near = true})
    end
    patch(bundle, {x = x, z = z, size = size, near = false})
    patch(bundle, {x = x, z = z, size = size, near = false, full = true})
    if cell then lawn(bundle, cell) end
    grid:prune({}, 0)
    return bundle
end
