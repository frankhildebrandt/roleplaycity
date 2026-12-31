local Grid = require("engine.world.grid")
local Tiles = require("engine.client.tiles")
local Lawns = require("engine.client.lawns")
local Shelf = require("engine.client.shelf")
-- Streams an empty plain from a disk that answers when the test wants it to.
local disk = {jobs = {}, dropped = 0}
local built, uploaded = 0, 0

local function mesh(origin)
    return {origin = origin, upload = function() uploaded = uploaded + 1 end, bytes = function() return 1 end, release = function() end}
end

function disk:request(name, block, part)
    local job = {name = name, block = block, part = part, answer = "waiting"}
    function job:state() return self.answer end
    function job:mesh() return mesh("disk") end
    function job:numbers() return {block, part} end
    function job:drop() disk.dropped = disk.dropped + 1 end
    self.jobs[#self.jobs + 1] = job
    return job
end

function disk:answer(state)
    for _, job in ipairs(self.jobs) do job.answer = state end
    self.jobs = {}
end

local plan = {name = tostring}
function plan.tile(tile) return tile.cell.id, tile.detail end
function plan.lawn(cell) return cell.id, 6 end
local baked = {world = disk, plan = plan, shelf = function(self, address) return Shelf.new(self, address) end}
local grid = Grid.new(48, 40, function(cell) cell.doors = {} end)
local scenery = {tile = function() built = built + 1 return mesh("live") end}
local player = {x = 0, z = 0}

local function count(tiles, origin)
    local n = 0
    for _, tile in pairs(tiles.loaded) do if not origin or tile.mesh.origin == origin then n = n + 1 end end
    return n
end

-- The first scene never waits for a disk that is silent.
local tiles = Tiles.new(grid, scenery, baked)
tiles:update(player, 5, true)
tiles:publish()
assert(count(tiles, "live") == 49 and built == 49 and disk.dropped == Shelf.ahead and tiles.shelf.count == 0)

-- While the game builds one end of it, a working disk delivers the other one.
tiles, built, uploaded = Tiles.new(grid, setmetatable({tile = function(...)
    disk:answer("ready")
    return scenery.tile(...)
end}, {__index = scenery}), baked), 0, 0
disk.jobs = {}
tiles:update(player, 5, true)
tiles:publish()
assert(count(tiles) == 49 and count(tiles, "disk") == uploaded and built <= 5 and built + uploaded == 49)
assert(tiles.loaded[grid:at(0, 0).id].mesh.origin == "disk")

-- A hurry ends with its budget as well, whatever the disk does.
local slow = Tiles.new(grid, scenery, baked)
slow:update(player, 0, true)
assert(#slow.queue == 48 or #slow.queue == 49)
slow:release()
tiles = Tiles.new(grid, scenery, baked)
tiles.shelf.world = {request = function(_, ...)
    local job = disk:request(...)
    job.answer = "ready"
    return job
end}
tiles:update(player, 5, true)
tiles:publish()
tiles.shelf.world = disk
assert(count(tiles, "disk") >= 45)
built = 0

-- Later nobody waits. The old view stays complete until the new meshes have arrived.
disk.jobs = {}
player.x = 60
tiles:update(player, 5)
assert(#disk.jobs > 0 and #disk.jobs <= Shelf.ahead and #tiles.queue > 0 and count(tiles) == 49 and built == 0)
local requested = #disk.jobs
tiles:update(player, 5)
assert(#disk.jobs == requested, "The same meshes were ordered twice")
for _ = 1, 20 do
    disk:answer("ready")
    tiles:update(player, 5)
end
assert(#tiles.queue == 0 and built == 0)
tiles:publish()
assert(count(tiles) == 49 and count(tiles, "disk") >= 45)

-- Whatever the disk does not have comes from the generator.
player.x = 120
tiles:update(player, 5)
for _ = 1, 20 do
    disk:answer("absent")
    tiles:update(player, 5)
end
assert(#tiles.queue == 0 and built > 0)
tiles:publish()
assert(count(tiles) == 49 and count(tiles, "live") >= built)

-- A changed cell leaves the baked world for good, also after a visit elsewhere.
local cell = grid:at(player.x, player.z)
built = 0
tiles:renew(cell)
tiles:update(player, 5)
assert(built == 1 and tiles.loaded[cell.id].mesh.origin == "live")
local function visit(point)
    for _ = 1, 20 do
        tiles:update(point, 5)
        disk:answer("ready")
    end
    assert(#tiles.queue == 0)
    tiles:publish()
end
visit({x = 960, z = 960})
tiles.cache = nil
built = 0
visit(player)
assert(built == 1 and tiles.loaded[cell.id].mesh.origin == "live" and count(tiles, "disk") == 48)

-- Turning round drops the orders for the way ahead.
disk.jobs, disk.dropped = {}, 0
tiles:update({x = 400, z = 0}, 5)
assert(#disk.jobs > 0)
local ordered = #disk.jobs
tiles:update({x = -400, z = 0}, 5)
assert(disk.dropped == ordered and tiles.shelf.count <= Shelf.ahead)

-- Without a baked world nothing changes.
built = 0
local plain = Tiles.new(grid, scenery)
plain:update(player, 5, true)
plain:publish()
assert(built == 49 and count(plain, "live") == 49)

-- Grass under the feet cannot wait. The tiles around it can.
disk.jobs = {}
local grown, described = {}, 0
local lawns = Lawns.new(function() described = described + 1 return nil end, baked)
local renderer = {lawn = function(_, x, z, samples) grown[#grown + 1] = samples end}
lawns:expect(grid, {x = 0, z = 0})
disk:answer("ready")
lawns:update(renderer, grid, {x = 0, z = 0})
assert(#grown == 1 and grown[1][2] == 6 and described == 0)
lawns:update(renderer, grid, {x = 0, z = 0})
assert(#grown == 1)
for _ = 1, 8 do
    disk:answer("ready")
    lawns:update(renderer, grid, {x = 0, z = 0})
end
assert(#grown == 9 and described == 0)
lawns:forget()
lawns:update(renderer, grid, {x = 0, z = 0})
assert(described == 1, "The game waits for the grass under the feet")
