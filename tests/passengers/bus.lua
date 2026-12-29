local Chassis = require("games.linden.vehicles.chassis")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local sim = Simulation.new(Game)
local fleet = sim.world.vehicles
local bus = fleet.list[11]
local seats, doors = bus.spec.seats, bus.spec.doors

-- Fill both entrances first. Give the driver the last slot in the simulation.
local function board(id, door)
    local p = assert(sim:join(id, "Gast"..id))
    p.x, p.z = Chassis.point(bus, door.side*(bus.spec.halfWidth+0.445), door.z)
    assert(sim:action(p, "use") and p.state.car == bus.id and seats[p.state.seat])
    return p
end
for id = 1, #seats-1 do board(id, doors[2+id%2]) end
local driver = board(#seats, doors[1])
local rear, front = bus.riders[#seats], bus.riders[2]
assert(driver.id == bus.driver and not fleet:change(rear) and not fleet:change(driver))
assert(Game.voice.gain(sim.world, driver, rear) > 0)
driver.state.mode = 1
assert(Game.voice.gain(sim.world, driver, rear) == 0 and Game.voice.gain(sim.world, driver, front) > 0)

-- The bus straddles the boundary at z = 0. No passenger should be a tick behind it.
local origin = rear.bin
for _ = 1, 150 do
    sim:input(driver, {x = 0, z = -1})
    sim:input(rear, {x = 1, z = 1, run = true})
    sim:step()
    for i, seat in ipairs(seats) do
        local p = bus.riders[i]
        local x, z = Chassis.point(bus, seat.x, seat.z)
        assert(p.x == x and p.z == z and p.yaw == bus.yaw and p.speed == 0)
        assert(p.bin == sim.interest:index(x, z) and sim.interest.bins[p.bin][p.id] == p)
    end
end
assert(bus.speed > 1 and rear.bin ~= origin and bus.steer == 0)
assert(not sim:action(rear, "use") and not sim:action(driver, "seat"))
sim:leave(driver.id)
assert(not bus.driver and bus.speed == 0 and not bus.riders[1])
assert(sim:action(rear, "seat") and rear.state.seat == 1 and bus.driver == rear.id and not rear.move)
assert(not sim:action(front, "seat:1") and sim:action(front, "seat:19"))
assert(front.state.seat == 19 and not bus.riders[2])
sim:step()
assert(bus.speed == 0 and bus.steer == 0)
print("PASS island bus | 19 occupied seats, cell crossing, voice range and driver handover")
