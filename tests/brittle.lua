local Game = require("games.linden")
local Brittle = require("games.linden.brittle")
local Drive = require("games.linden.vehicles.drive")
local Seats = require("games.linden.seats")
local Tiles = require("engine.client.tiles")
local Vehicles = require("games.linden.vehicles")
local world = require("engine.world").new(Game.layout)
world.vehicles = Vehicles.new(world)
world.vehicles.list = {}
local fleet = world.vehicles
local tick = 1 / 60
local bicycle
for kind, spec in ipairs(require("games.linden.vehicles.catalog")) do
    if spec.crank then bicycle = kind end
end

-- Collect one piece of every kind, and no two pieces may share a name.
local pieces, names, seats, count = {}, {}, nil, 0
for _, area in ipairs({{-336, 11688, 1056, 12264}, {-288, -240, 288, 240}}) do
    for x = area[1], area[3], 48 do
        for z = area[2], area[4], 48 do
            local cell = world.grid:at(x, z)
            for _, box in ipairs(cell.brittle or {}) do
                assert(not names[box.id] or names[box.id] == box, "Two pieces share a name")
                names[box.id], count = box, count + 1
                local kind = (box.item or box).kind or "post"
                pieces[kind] = pieces[kind] or box
            end
            for _, seat in ipairs(cell.seats) do seats = seats or seat.box and seat end
        end
    end
end
assert(count > 300)
for _, kind in ipairs({"hydrant", "mailbox", "news", "locks", "cafe", "refuge", "post", "bin"}) do
    assert(pieces[kind], "Missing " .. kind)
end

local function alone(box)
    return {world = {grid = world.grid, open = {}, solids = function(self, _, _, _, _, visit)
        return not self.open[box.id] and not (self.fallen and self.fallen[box.id]) and visit(box) or false
    end, height = function() return box.y or 0 end}, list = {}, loose = {}}
end

local function drive(range, box, kind, speed, seconds)
    local car = fleet:add(1, kind, {x = box.x, z = box.z + box.d/2 + 6, y = box.y or 0}, 0)
    car.driver, car.speed = 1, speed
    for _ = 1, seconds * 60 do Drive.tick(range, car, {x = 0, z = 0}, tick) end
    fleet.list = {}
    return car
end

-- Every car runs over the piece, loses a little speed and keeps its heading. A bicycle still has to steer around it.
for name, box in pairs(pieces) do
    local range = alone(box)
    local car = drive(range, box, 1, 16, 1.5)
    assert(car.z < box.z - 6 and math.abs(car.yaw) < 0.02, "Stopped by " .. name)
    assert(range.world.open[box.id] and car.speed > 11, "Too solid: " .. name)
    car = drive(alone(box), box, 1, 0.6, 1)
    assert(car.damage == 0)
    range = alone(box)
    drive(range, box, bicycle, 6, 2)
    assert(not next(range.world.open), "A bicycle knocked over " .. name)
end

-- The forecast of the driver opens the way on its own, without touching what the server has reported.
local box = pieces.news
local range = alone(box)
range.foretold = true
assert(drive(range, box, 1, 16, 1.5).z < box.z - 6 and not next(range.world.open))

-- Everybody nearby learns about it. People can walk where it stood, and it rises again once nobody is around.
assert(world:blocked(box.x, box.z, Game.radius))
local car = fleet:add(1, 1, {x = box.x, z = box.z}, 0)
car.vx, car.vz = 0, -10
Brittle.strike(fleet, car, {box = box, nx = 0, nz = -1})
assert(car.vz > -10 and car.vz < -8 and not world:blocked(box.x, box.z, Game.radius))
local reported = 0
world:openDoorsNear({x = box.x + 30, z = box.z}, Game.visibility, function(id)
    assert(id == box.id)
    reported = reported + 1
end)
assert(reported == 1)
local walker = {x = box.x + 20, z = box.z}
Brittle.step(world, {walker}, Brittle.lifetime + 1)
assert(world.open[box.id], "A piece rose in front of somebody")
walker.x = box.x + 60
Brittle.step(world, {walker}, tick)
assert(world.open[box.id], "A piece rose through a car")
fleet.list = {}
Brittle.step(world, {walker}, tick)
assert(not world.open[box.id] and not next(world.fallen) and world:blocked(box.x, box.z, Game.radius))

-- The chairs of an overturned table are gone with it.
local guest = {x = seats.x, z = seats.z + 0.9, state = {}}
assert(Seats.nearest(world, guest, {}).box == seats.box)
world.open[seats.box.id] = true
local other = Seats.nearest(world, guest, {})
assert(not other or other.box ~= seats.box)
world.open[seats.box.id] = nil

-- A changed cell gets a new mesh, and neither the old one nor its copies in the cache come back.
local built, released = 0, 0
local function mesh()
    built = built + 1
    local self = {bytes = function() return 1 end}
    function self.release() released = released + 1 end
    return self
end
local tiles = Tiles.new(world.grid, {tile = mesh, cacheBytes = 2^20})
clock = clock or {now = os.clock}
tiles:update({x = 0, z = 0}, 10, true)
local cell, before = world.grid:at(0, 0), built
local old = tiles.loaded[cell.id].mesh
tiles:renew(cell)
tiles:update({x = 0, z = 0}, 10)
assert(built == before + 1 and released == 1 and tiles.loaded[cell.id].mesh ~= old)
tiles:update({x = 0, z = 0}, 10)
assert(built == before + 1)
