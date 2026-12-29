local Chassis = require("games.linden.vehicles.chassis")
local Fleet = require("games.linden.vehicles")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Protocol = require("engine.protocol")
local World = require("engine.world")
local capacity = {4, 4, 4, 4, 5, 2, 7, 2, 19, 2, 2, 1, 1, 1, 1}
local world = World.new(Game.layout)
local fleet = Fleet.new(world)
world.vehicles = fleet
Game.updateDoors(world, {}, 0, Game.radius)

local function approach(car, door, id)
    local p = Game.spawn(id, "Gast"..id)
    p.x, p.z = Chassis.point(car, door.side*(car.spec.halfWidth+0.445), door.z)
    assert(not world:blocked(p.x, p.z, Game.radius) and not fleet:blocked(p.x, p.z, Game.radius), car.id)
    return p
end

local function check(car, index, rider)
    local seat, state = car.spec.seats[index], rider.state
    assert(state.sitting and state.car == car.id and state.seat == index and not state.lift)
    local x, z = Chassis.point(car, seat.x, seat.z)
    assert(math.abs(rider.x-x) < 1e-8 and math.abs(rider.z-z) < 1e-8 and rider.yaw == car.yaw)
    assert(car.riders[index] == rider and fleet:riding(rider) == car)
    local decoded = assert(Game.state.decode(Game.state.encode(state)))
    assert(decoded.car == car.id and decoded.seat == index and not decoded.lift)
end

-- Board every real seat through a reachable door, including the shared entrances on the bus and van.
for _, car in ipairs(fleet.list) do
    local spec = car.spec
    assert(#spec.seats == capacity[car.kind])
    local players, exits = {}, {}
    for _, door in ipairs(spec.doors) do
        for _, index in ipairs(door) do
            if not car.riders[index] then
                local p = approach(car, door, index)
                players[index] = p
                exits[index] = spec.saloon and spec.seats[index].door or door
                assert(fleet:use(p, players), "Unreachable seat "..index.." at bay "..car.id)
                check(car, index, p)
            end
        end
        local extra = approach(car, door, 100)
        assert(not fleet:use(extra, players) and not extra.state.car)
    end
    for index, p in ipairs(players) do
        assert(not fleet:change(p) and not fleet:change(p, 1))
        assert(not fleet:change(p, 0) and not fleet:change(p, #spec.seats+1))
        check(car, index, p)
        assert(Game.profile.encode(p))
    end
    for i = #players, 1, -1 do
        local p = players[i]
        assert(fleet:use(p, players) and not p.state.car and not p.state.seat and not p.standing)
        assert(not world:blocked(p.x, p.z, Game.radius) and not fleet:blocked(p.x, p.z, Game.radius))
        local door = exits[i]
        local x, z = Chassis.point(car, door.side*(spec.halfWidth+0.445), door.z)
        assert((p.x-x)^2 + (p.z-z)^2 < 0.001)
        players[i] = nil
    end
    assert(not next(car.riders) and not car.driver and not next(fleet.aboard))
end

-- The two saloon entrances prefer different rows. Neither can enter the driver's cab.
local bus = fleet.list[11]
for _, door in ipairs({bus.spec.doors[2], bus.spec.doors[3]}) do
    local p = approach(bus, door, 1)
    assert(fleet:use(p) and not bus.driver and bus.spec.seats[p.state.seat].door == door)
    assert(fleet:leave(p))
end
local p = Game.spawn(1, "Nora")
p.x, p.z = Chassis.point(bus, -bus.spec.halfWidth-0.44, 1)
assert(not fleet:use(p), "Boarded through the left saloon wall")
local truck = fleet.list[12]
p.x, p.z = Chassis.point(truck, truck.spec.halfWidth+0.45, 1.5)
assert(not fleet:use(p), "Boarded through the cargo box")

-- A seat is a mutually exclusive use of the lift field, even with the longest wardrobe.
local look = {}
for _, key in ipairs(Look.fields) do look[key] = Look.limits[key] end
local state = {car = bus.id, sitting = true, look = Look.encode(look), walk = 6, device = 3,
               floor = 0, duty = 10, wave = 0, mode = 3}
local driver = Game.state.encode(state)
state.seat = 1
assert(Game.state.encode(state) == driver)
state.seat = 19
local data = Game.state.encode(state)
local decoded = assert(Game.state.decode(data))
assert(#data == #driver and #data <= Protocol.stateLimit-4)
assert(decoded.seat == 19 and not decoded.lift and decoded.device == 3 and decoded.duty == 10)
for _, bad in ipairs({{11,20}, {1,5}, {17,2}, {63,1}}) do
    state.car, state.seat = unpack(bad)
    assert(not Game.state.decode(Game.state.encode(state)))
end
print(("PASS boarding | 24 bays, 15 layouts, 18 bus passengers, state %d / %d bytes"):format(#data, Protocol.stateLimit))
