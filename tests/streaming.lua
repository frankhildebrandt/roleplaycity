local World = require("engine.world")
local Game = require("games.linden")
local Tiles = require("engine.client.tiles")

local world, active, released = World.new(Game.layout), 0, 0
local grid = world.grid
local function tile(cell, detail)
    assert(cell and detail >= 0 and detail <= 2)
    active = active + 1
    local alive = true
    local function release()
        assert(alive, "Double release")
        alive, active, released = false, active - 1, released + 1
    end
    return {release = release}
end

local function count(table)
    local n = 0
    for _ in pairs(table) do n = n + 1 end
    return n
end

local tiles = Tiles.new(grid, {tile = tile})
local size = grid.size
assert(grid.edge >= 20000 and not grid:get(grid.extent + 1, 0))
local origin = {x = 0, z = 1}
local door = world:nearDoor(origin, Game.reach)
assert(world:toggle(door, {}, Game.radius))

for i = -grid.extent, grid.extent do
    local point = {x = size * i, z = size * i}
    tiles:update(point, 5)
    assert(count(tiles.loaded) <= 49 and count(grid.cache) <= 49 and active == count(tiles.loaded))
    assert(tiles.loaded[grid:at(point.x, point.z).id].detail == 0)
end
assert(released > 1000)
tiles:update(origin, 5)
assert(active == 49)
assert(world.open[world:nearDoor(origin, Game.reach).id], "Open door lost when its geometry unloaded")
assert(Game.location(world, {x = size, z = 2}) == "Brunnenplatz")
assert(world:blocked(size, -5.5, Game.radius))

local i, j = grid.extent * size, -grid.extent * size
for _, point in ipairs({{x = i, z = j}, {x = j, z = i}}) do
    tiles:update(point, 5)
    assert(active == 16)
    assert(world:blocked(point.x, point.z + 4.8, Game.radius), "Offshore travel must stop at the coast")
end

-- One transition per cell even when the horizon and current view share its mesh.
tiles:release()
local original = clock.now
local now = 1
clock.now = function() return now end
tiles.transition = 0.32
tiles:update(origin, 5, true)
tiles:publish()
local neighbour = grid:get(1, 0).id
local function step(x, expected, fading, warmup)
    tiles:update({x = x, z = 1}, 5, warmup)
    tiles:publish()
    assert(tiles.loaded[neighbour].detail == expected)
    assert((tiles.fades[neighbour] ~= nil) == fading)
    assert(active == count(tiles.loaded) + count(tiles.fades))
end
step(0, 1, false)
step(12, 0, true)
now = 1.23
step(7, 0, true)
now = 1.34
step(7, 0, false)
local reusable = tiles.loaded[neighbour].mesh
step(2, 1, true)
now = 1.44
step(12, 0, true)
assert(tiles.loaded[neighbour].mesh == reusable)
now = 1.55
step(12, 0, false)
step(2, 1, true)
now = 1.69
tiles:setQuality(2, 2, 1.5)
step(2, 0, true)
step(34, 0, true)
step(34, 0, false, true)
tiles:setQuality(2, 2, 0.75)
step(0, 1, true)
tiles.transition = 0
step(0, 1, false)
tiles:release()
clock.now = original
assert(active == 0)
