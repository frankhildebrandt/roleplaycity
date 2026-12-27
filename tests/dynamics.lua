package.path = "./?.lua;./?/init.lua;" .. package.path

local World = require("engine.world")
local Dynamics = require("engine.world.dynamics")
local Collision = require("engine.world.collision")
local Objects = require("engine.world.objects")
local Occupants = require("engine.world.occupants")
local Layout = require("games.linden.layout")
local Levels = require("games.linden.levels")
local Catalog = require("games.linden.props.catalog")
local Seats = require("games.linden.seats")
local radius, half = 0.32, math.sqrt(0.5)

local function close(a, b)
    assert(math.abs(a - b) < 1e-6, ("Expected %.8f, got %.8f"):format(b, a))
end

local function island()
    local world = World.new(Layout)
    world.dynamic = Dynamics.new(world, Catalog)
    return world
end

local world, other = island(), island()
local d, copy = world.dynamic, other.dynamic
local function prop(name, floor)
    for _, body in ipairs(d.list) do
        if body.item.shape.id == name and body.floor == (floor or 0) then return body end
    end
    error("Missing island prop " .. name)
end

-- Check scaled, off-centre and upper-floor bodies against the placement geometry.
local defs = Catalog.list(Layout.objects)
assert(#d.list == #defs and #d.moved == 0 and not next(d.hidden))
for id, def in ipairs(defs) do
    local body, peer = d.list[id], copy.list[id]
    local box = Objects.volume(def.item, def.box)
    assert(body ~= peer and body.box ~= peer.box and body.children ~= peer.children)
    assert(body.id == id and d.ids[def.item] == id and body.item == peer.item and body.box.object == def.item)
    assert(body.floor == def.floor and body.mass == def.mass and body.asleep == true and not body.held)
    close(body.w, box.w)
    close(body.h, box.h)
    close(body.d, box.d)
    close(body.x, box.x)
    close(body.y, box.y + box.h/2)
    close(body.z, box.z)
    close(body.qy, math.sin(def.item.yaw/2))
    close(body.qw, math.cos(def.item.yaw/2))
    for _, child in ipairs(def.children) do assert(d.ids[child] == id) end
    d:set(id, body.x, body.y, body.z, body.qx, body.qy, body.qz, body.qw, nil, true)
end
assert(#d.moved == 0 and not next(d.hidden))

-- Tip a planter across a cell boundary. The trunk has its own collider and authored yaw.
local pot = prop("pflanzkuebel")
local tree, home = pot.children[1], copy.list[pot.id]
local lift = tree.y - home.y
local angle = (tree.yaw - pot.item.yaw)/2
local top, foot = {x = tree.x, y = tree.y + 1.25, z = tree.z}, {x = tree.x, y = tree.y + 0.1, z = tree.z}
assert(world:trace(top, foot) < 1)
d:set(pot.id, 24, 1, 12, half, 0, 0, half, 7, false)
assert(pot.held == 7 and pot.asleep == false and d.hidden[pot.item] and d.hidden[tree])
assert(#d.moved == 2 and #copy.moved == 0 and not next(copy.hidden))
local root, child = d.moved[1], d.moved[2]
assert(root.object == pot.item and child.object == tree and child.shape == tree.shape)
close(root.z, 12 + pot.item.y - home.y)
close(child.z, 12 + lift)
close(child.qx, half*math.cos(angle))
close(child.qz, half*math.sin(angle))
close(child.cz, child.z + tree.shape.bounds.y*tree.scale)
close(pot.box.y, 1 - pot.d/2)
close(pot.box.h, pot.d)
close(pot.box.d, pot.h)
local trunkZ = child.z + tree.shape.colliders[1].y*tree.scale
local hits = 0
assert(d:visit(24, 12, 24, 14, function() hits = hits + 1 return true end) and hits == 1)
assert(not d:visit(24, trunkZ, 24, trunkZ, function(box)
    hits = hits + 1
    assert(box.object == tree and box.volume and Collision.overlaps(box, 24, trunkZ, radius))
    assert(Collision.trace(box, {x = 24, y = 2, z = trunkZ}, {x = 24, y = 0, z = trunkZ}, 0) < 1)
end))
assert(hits == 2 and not d:visit(-10, -10, 10, 10, error))

-- Move an offset chair without disturbing its original grid seat in the second world.
local chair = prop("motel_sessel")
local source = copy.list[chair.id]
local stationary = prop("stuhl")
local untouched = assert(Seats.nearest(world, stationary, {}))
local original = assert(Seats.nearest(world, source, {}))
assert(original.object == chair.item and Seats.nearest(other, source, {}) == original)
local player = {id = 7, x = 0.95, z = 10, yaw = 0.4, state = {}}
local function place(qx, qy, qw, held)
    d:set(chair.id, 0, chair.h/2, 10, qx, qy, 0, qw, held, not held)
end
place(0, half, half, player.id)
assert(not Seats.nearest(world, player, {}))
place(math.sin(0.1), 0, math.cos(0.1))
assert(not Seats.nearest(world, player, {}))
place(half, 0, half)
assert(not Seats.nearest(world, player, {}))
place(0, half, half)
assert(#d.moved == 3 and chair.box.object == chair.item)
close(chair.box.rx, chair.d/2)
close(chair.box.rz, chair.w/2)
world.grid:prune({}, 0)
assert(world:trace(top, foot) == 1 and other:trace(top, foot) < 1)
assert(Seats.nearest(world, stationary, {}) == untouched and world:blocked(stationary.x, stationary.z, 0.01))
assert(Seats.nearest(world, source, {}) ~= original and Seats.nearest(other, source, {}) == original)
assert(not world:blocked(source.x, source.z, 0.01) and other:blocked(source.x, source.z, 0.01))
assert(world:blocked(0, 10, radius) and not other:blocked(0, 10, radius))
local from, to = {x = 0, y = 0.5, z = 9}, {x = 0, y = 0.5, z = 11}
assert(world:trace(from, to) < 1 and other:trace(from, to) == 1)
local walker = {x = 0, z = 9, state = {}}
world:move(walker, 0, 2, radius)
assert(walker.z > 9 and walker.z < 10 - radius)
local seat = assert(Seats.nearest(world, player, {}))
local shape = chair.item.shape
assert(seat.object == chair.item)
close(seat.x, (shape.seats[1].z - shape.colliders[1].z)*chair.item.scale)
close(seat.z, 10)
close(seat.yaw, -math.pi/2)
Seats.sit(player, seat)
assert(player.seatObject == chair.item and not Seats.nearest(world, player, {player}))

-- A completely blocked exit keeps the claim. An occupied return point redirects the player.
local origin = player.standing
world.vehicles = {blocked = function() return true end}
assert(not Seats.stand(player, world, {}, radius) and player.standing == origin and player.seatObject == chair.item)
world.vehicles = nil
local guest = {x = origin.x, z = origin.z, state = {}}
world.occupants = Occupants.new(radius)
world.occupants:begin({guest}, function(_, x, z) return world:height(x, z) end)
assert(Seats.stand(player, world, {}, radius) and not player.state.sitting and not player.seatObject)
assert((player.x - guest.x)^2 + (player.z - guest.z)^2 >= (2*radius)^2)
assert(not world:blocked(player.x, player.z, radius))
world.occupants = nil
guest.x, guest.z = player.x, player.z
Seats.sit(player, seat)
assert(Seats.stand(player, world, {player, guest}, radius))
assert((player.x - guest.x)^2 + (player.z - guest.z)^2 >= (2*radius)^2)

-- Returning a whole group with the equivalent negated quaternion leaves the render list dense.
local function reset(body)
    local b = copy.list[body.id]
    d:set(body.id, b.x, b.y, b.z, 0, -b.qy, 0, -b.qw, nil, true)
end
reset(pot)
assert(#d.moved == 1 and d.moved[1].object == chair.item and not d.hidden[tree] and not d.hidden[pot.item])
reset(chair)
assert(#d.moved == 0 and not next(d.hidden) and Seats.nearest(world, source, {}) == original)
assert(world:blocked(source.x, source.z, 0.01) and not world:blocked(0, 10, radius))

-- A stationary bench shares its object reference but each seat remains independent.
local bench = {x = 1298, z = -2405}
local fixed = assert(Seats.nearest(world, bench, {}))
Seats.sit(player, fixed)
assert(player.seatObject == fixed.object and not d.ids[fixed.object])
assert(Seats.nearest(world, bench, {player}).object == fixed.object)
assert(Seats.stand(player) and not player.seatObject)

-- A moved chair is available only through the view of its storey.
local upstairs = prop("polizei_stuhl", 1)
local view = Levels.view(world, 1)
d:set(upstairs.id, upstairs.x + 0.08, upstairs.y, upstairs.z, 0, 0, 0, 1, nil, true)
view.grid:prune({}, 0)
local upperSeat = assert(Seats.nearest(view, upstairs, {}))
assert(upperSeat.object == upstairs.item)
close(upperSeat.yaw, -math.pi)
local below = Seats.nearest(world, upstairs, {})
assert(not below or below.object ~= upstairs.item)
world.vehicles = {blocked = error}
player.state.floor, player.x, player.z = 1, upperSeat.x - 0.9, upperSeat.z
Seats.sit(player, upperSeat)
assert(Seats.stand(player, view, {player}, radius))
close(player.x, upperSeat.x - 0.9)
