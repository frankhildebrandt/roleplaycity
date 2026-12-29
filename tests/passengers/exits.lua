local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Needs = require("games.linden.economy.needs")
local Simulation = require("engine.simulation")
local sim = Simulation.new(Game)
local fleet = sim.world.vehicles

local function approach(car, door, p, offset)
    p.x, p.z = Chassis.point(car, door.side*(car.spec.halfWidth+0.445), door.z+(offset or 0))
end

-- Passengers cannot leave through the bus driver's side when the pavement is crowded.
local bus = fleet.list[11]
local doors = bus.spec.doors
local rider = sim:join(1, "Nora")
approach(bus, doors[2], rider)
assert(sim:action(rider, "use") and rider.state.seat == 2)
for i = 1, 6 do
    local visitor = sim:join(i+1, "Gast"..i)
    approach(bus, doors[i <= 3 and 2 or 3], visitor, (i%3-1)*0.68)
end
for _ = 1, 8 do sim:step() end
assert(not sim:action(rider, "use") and bus.riders[2] == rider and rider.state.seat == 2)
sim:leave(5)
assert(sim:action(rider, "use") and not rider.state.seat and not bus.riders[2])
local x, z = Chassis.point(bus, bus.spec.halfWidth+0.445, doors[3].z)
assert((x-rider.x)^2 + (z-rider.z)^2 < 0.0001)
assert(not sim.world.occupants:occupied(rider, x, z, sim.world:height(x, z)))

-- Keep the mounting side on a two-wheeler. A high drop or obstructed door must select a safe alternative.
local bike = fleet.list[17]
approach(bike, bike.spec.doors[2], rider)
x, z = rider.x, rider.z
assert(fleet:use(rider) and fleet:use(rider) and rider.x == x and rider.z == z)
local truck = fleet.list[12]
approach(truck, truck.spec.doors[2], rider)
assert(fleet:use(rider) and rider.state.seat == 2)
local surface = sim.world.height
function sim.world:height(u, v)
    if u < truck.x-truck.spec.halfWidth then return truck.y-1 end
    return surface(self, u, v)
end
assert(fleet:use(rider) and rider.x > truck.x)
sim.world.height = surface

-- Recovery only releases the affected passenger, even in a moving vehicle.
local f = Fixture.new()
local guest, driver = f:join(1, "Greta"), f:join(2, "Emil")
local car = f.sim.world.vehicles.list[1]
approach(car, car.spec.doors[1], driver)
approach(car, car.spec.doors[2], guest)
assert(f.sim:action(driver, "use") and f.sim:action(guest, "use"))
car.speed = 5
guest.economy.thirst, guest.economy.ticks = Needs.thirst-1, 59
f.sim:step()
assert(guest.state.ragdoll and not guest.state.seat and not guest.state.car and not guest.standing)
assert(car.driver == driver.id and not car.riders[2] and car.speed > 4)
assert(not f.sim.world.vehicles:blocked(guest.x, guest.z, Collision.proneRadius))
print("PASS cabin exits | occupied doors, height limit, mounting side and recovery")
