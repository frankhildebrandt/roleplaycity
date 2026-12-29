local Fixture = require("tests.housing.fixture")
local Game = require("games.linden")
local Homes = require("games.linden.housing.homes")
local Collision = require("games.linden.vehicles.collision")
local Access = require("games.linden.vehicles.access")
local f, flat = Fixture.new(), Homes[1]
local owner, peer = f:join(1, "Nora"), f:join(2, "Emil")
local players, world = f.sim.players, f.world
local fleet, door = world.vehicles, f.service.doors[flat.id]
f:at(owner, -1.32, -3.05)
f:send(owner, flat, "rent", "rented")
assert(Game.action(world, owner, players, "use"))
f:at(owner, -5.24, -3.05)
Game.step(world, owner, nil, 1)
f:advance(60)

-- A runner steps into a panel that has already started closing. Let it reverse and retry once clear.
f.sim.tick = f.sim.tick+300
f.service:update(f.sim.tick)
assert(not world.open[door.id])
f:at(owner, flat.door.x, flat.door.z)
Game.updateDoors(world, players, 1, Game.radius)
assert(world.open[door.id])
f:at(owner, -5.24, -3.05)
f:advance(60)
f:advance(6)
assert(not world.open[door.id] and not f.service.closers[door])

-- Even a visit shorter than the exchange's six-tick update interval consumes its one admission.
f:at(peer, -1.33, -3.05)
f:send(peer, flat, "ring", "rang")
f:send(owner, flat, "admit " .. f.service.bell.visits[peer].ticket, "opened")
f:advance(60)
world:move(peer, 0, 1.32, Game.radius)
assert(Homes.at(peer.x, peer.z) == flat)
world:move(peer, 0, -1.32, Game.radius)
assert(not Homes.at(peer.x, peer.z))
world:move(peer, 0, 1.32, Game.radius)
assert(not Homes.at(peer.x, peer.z))
f:at(peer, -1.33, -3.05)
f:advance(6)

-- All four two-wheelers physically fit through the open slider. Check the rider's seat on both paths.
local cycles = 0
for _, car in ipairs(fleet.list) do
    if car.spec.cycle then
        cycles = cycles+1
        local x, z = Homes.point(flat.site, -2.96, -3.05)
        local y = world:height(x, z)
        local old = {car.x, car.y, car.z, car.yaw}
        car.x, car.y, car.z, car.yaw = x, y, z, math.pi
        f:at(owner, -2.96+car.spec.seatZ, -3.05+car.spec.halfWidth+.445)
        assert(fleet:nearest(owner) == car)
        f:at(owner, -5.24, -3.05)
        assert(not Access.available(world, car, 1, peer) and Access.available(world, car, 1, owner))
        assert(not fleet:nearest(peer))
        car.driver, car.riders[1], peer.state.car = peer.id, peer, car.id
        assert(Collision.blocked(fleet, car, x, y, z, car.yaw))
        car.driver, car.riders[1], peer.state.car = owner.id, owner, nil
        assert(not Collision.blocked(fleet, car, x, y, z, car.yaw))
        car.driver, car.riders[1] = nil, nil
        car.x, car.z = Homes.point(flat.site, -2.66, -1.68)
        f:send(owner, flat, "set 1 chair", "blocked")
        car.x, car.z = Homes.point(flat.site, -1.59, -3.05)
        car.yaw = math.pi/2
        for _, rider in ipairs({owner, peer}) do
            f:at(rider, -1.59, -3.05)
            car.driver, car.riders[1], fleet.aboard[rider.id] = rider.id, rider, car
            rider.state.seat, rider.state.car, rider.state.sitting = 1, car.id, true
            rider.standing = {x = rider.x, z = rider.z, door = car.spec.seats[1].door}
            assert(fleet:use(rider, players))
            assert((Homes.at(rider.x, rider.z) == flat) == (rider == owner))
            f:at(rider, rider == owner and -5.24 or -1.33, -3.05)
        end
        car.x, car.y, car.z, car.yaw = unpack(old)
    end
end
assert(cycles >= 4)

-- A driver's permission cannot move another occupant across a private threshold.
local car = fleet.list[1]
local x, z = Homes.point(flat.site, flat.door.x+.02, flat.door.z)
car.x, car.z, car.yaw = x, z, -math.pi/2
f:at(peer, -1.32, -3.05)
assert(Access.available(world, car, 1, peer))
assert(not Access.available(world, car, 2, peer))
assert(Access.available(world, car, 2, owner))
car.driver, car.riders[1], fleet.aboard[peer.id] = peer.id, peer, car
peer.state.car, peer.state.seat, peer.state.sitting = car.id, 1, true
peer.standing = {x = peer.x, z = peer.z, door = car.spec.seats[1].door}
assert(not fleet:change(peer, 2) and car.driver == peer.id and peer.state.seat == 1)
print("PASS housing thresholds, interrupted closure, instant return and two-wheelers")
