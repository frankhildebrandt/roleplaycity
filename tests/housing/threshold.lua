local Fixture = require("tests.housing.fixture")
local Game = require("games.linden")
local Homes = require("games.linden.housing.homes")
local Collision = require("games.linden.vehicles.collision")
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
        f:at(owner, -4.25, -3.05)
        assert(fleet:nearest(owner) == car)
        f:at(owner, -5.24, -3.05)
        assert(not fleet:nearest(peer))
        car.driver, peer.state.car = peer.id, car.id
        assert(Collision.blocked(fleet, car, x, y, z, car.yaw))
        car.driver, peer.state.car = owner.id, nil
        assert(not Collision.blocked(fleet, car, x, y, z, car.yaw))
        car.driver = nil
        car.x, car.z = Homes.point(flat.site, -2.66, -1.68)
        f:send(owner, flat, "set 1 chair", "blocked")
        car.x, car.z = Homes.point(flat.site, -1.59, -3.05)
        car.yaw = math.pi/2
        for _, rider in ipairs({owner, peer}) do
            f:at(rider, -1.59, -3.05)
            car.driver, rider.state.car, rider.state.sitting = rider.id, car.id, true
            assert(fleet:use(rider, players))
            assert((Homes.at(rider.x, rider.z) == flat) == (rider == owner))
            f:at(rider, rider == owner and -5.24 or -1.33, -3.05)
        end
        car.x, car.y, car.z, car.yaw = unpack(old)
    end
end
assert(cycles >= 4)
print("PASS housing thresholds, interrupted closure, instant return and two-wheelers")
