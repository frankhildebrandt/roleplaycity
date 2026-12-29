local Chassis = require("games.linden.vehicles.chassis")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Tuning = require("games.linden.vehicles.tuning")
local f = Fixture.new()
local sim = f.sim
local world, players = sim.world, sim.players
local fleet = world.vehicles
local car = fleet.list[1]
local passenger = f:join(1, "Nora")
local rear = f:join(2, "Emil")
local driver = f:join(3, "Jule")

local function beside(p, index)
    local door = car.spec.doors[index]
    p.x, p.z = Chassis.point(car, door.side*(car.spec.halfWidth+0.445), door.z)
    world.occupants:update(p)
    sim.interest:update(p)
end

local function action(p, verb)
    return Game.action(world, p, players, verb)
end

-- The earliest accepted claim wins. A second player at the same handle stays outside.
beside(passenger, 2)
beside(rear, 2)
assert(sim:action(passenger, "use") and not sim:action(rear, "use"))
assert(not car.driver and not rear.state.car and passenger.state.seat == 2)
assert(not action(passenger, "seat:2") and not action(passenger, "seat:99"))
for _, bad in ipairs({"seat:0", "seat:01", "seat:-1", "seat:1:2", "seat:1 "}) do
    assert(not action(passenger, bad))
end
beside(rear, 4)
assert(sim:action(rear, "use") and rear.state.seat == 4)
sim:input(passenger, {x = 0.6, z = -0.8})
sim:step()
assert(car.speed == 0 and car.steer == 0 and not car.driver)
local fit = Tuning.decode(car.spec, Tuning.stock)
fit.paint, fit.motor = 3, 1
local tuned = Tuning.encode(fit)
driver.economy.garage = {[1] = tuned}
beside(driver, 1)
assert(sim:action(driver, "use") and car.code == tuned)
assert(not action(passenger, "seat:1") and not action(rear, "seat:1"))
assert(action(rear, "seat") and rear.state.seat == 3 and car.code == tuned)
f:action(passenger, "tune 1 000000 cash", "busy")
assert(car.code == tuned and car.driver == driver.id)

-- Move the last player slot. Earlier slots and their snapshots must follow on the very same tick.
local first, base = Protocol.snapshot(sim, passenger)
local initial = assert(Protocol.readSnapshot(first, Game))
assert(initial.players[rear.id].state.seat == 3)
for i = 1, 45 do
    sim:input(driver, {x = 0, z = -1})
    sim:input(passenger, {x = 1, z = 1, run = true})
    sim:step()
    local seat = car.spec.seats[2]
    local x, z = Chassis.point(car, seat.x, seat.z)
    assert(passenger.x == x and passenger.z == z and passenger.bin == sim.interest:index(x, z))
end
assert(car.speed > 3 and car.steer == 0 and rear.speed == 0)
assert(not action(passenger, "use") and not action(driver, "seat") and not action(passenger, "seat:4"))
local delta = Protocol.snapshot(sim, passenger, Protocol.rows(sim), base)
local view = assert(Protocol.readSnapshot(delta, Game, {[initial.tick] = initial}))
assert(view.players[passenger.id].state.seat == 2 and math.abs(view.players[rear.id].x-rear.x) < 0.001)
local speed = car.speed
assert(not action(passenger, "travel:invalid") and passenger.state.seat == 2)
local blocked = world.blocked
world.blocked = function() return true end
assert(not action(passenger, "travel:kap") and passenger.state.seat == 2 and car.speed == speed)
world.blocked = blocked
assert(sim:action(rear, "travel:kap") and not rear.state.seat and not car.riders[3] and car.speed == speed)

-- Slot reuse, loss of a driver and an explicit takeover cannot transfer controls or garage purchases.
sim:leave(driver.id)
assert(not car.driver and car.speed == 0 and car.steer == 0 and passenger.state.seat == 2)
local replacement = f:join(driver.id, "Rene")
assert(not replacement.state.car and not fleet:riding(replacement) and not fleet:riding(driver))
assert(sim:action(passenger, "seat:1") and car.driver == passenger.id and not passenger.move)
assert(car.code == Tuning.stock and not car.riders[2])
beside(replacement, 2)
assert(sim:action(replacement, "use"))
car.speed, car.steer, car.shift = 5, 0.2, 0.17
sim:leave(replacement.id)
assert(car.speed == 5 and car.steer == 0.2 and car.shift == 0.17 and car.driver == passenger.id)
local back = f:join(replacement.id, "Rene")
assert(not back.state.car and not back.state.sitting and not fleet:blocked(back.x, back.z, Game.radius))
assert(not action(back, "use"), "Boarded a moving car")
assert(action(passenger, "travel:kap") and not car.driver and car.speed == 0 and not car.shift)
assert(not passenger.state.car and not passenger.state.seat and not passenger.standing)
assert(not next(fleet.aboard) and not next(car.riders))
print("PASS journey | door race, moving passengers, seat authority, disconnects, travel and garage isolation")
