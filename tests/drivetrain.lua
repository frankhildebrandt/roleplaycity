local Helm = require("games.linden.replication.helm")
local Game = require("games.linden")
local World = require("engine.world")
local Fleet = require("games.linden.vehicles")
local Air = require("games.linden.vehicles.air")
local Power = require("games.linden.vehicles.power")
local Ride = require("games.linden.vehicles.ride")
local Condition = require("games.linden.replication.condition")
local Doors = require("games.linden.vehicles.doors")
local Garage = require("games.linden.replication.garage")
local Packet = require("games.linden.replication.packet")
local world = World.new(Game.layout)
local fleet = Fleet.new(world)
local peer = {vehicles = Fleet.new(world), dynamic = {list = {}}, height = function() return 0 end}
local receiver = Game.replication.receiver(peer)

-- Reproduce the same travelling wind front at both sides of the network.
local function forces()
    local storm = {seconds = 14, weather = {1,1,1,1}}
    local calm = {seconds = 14, weather = {0,0,0,0}}
    local car = fleet.list[1]
    local mass = Power.spec(car).mass
    car.yaw, car.speed = math.pi/2, 14
    local drag, side = Air.forces(car)
    assert(drag < 0 and side == 0)
    local following = Air.forces(car, storm)
    assert(following > Air.forces(car, calm) and following > drag)
    car.yaw = -math.pi/2
    assert(Air.forces(car, storm) < drag)
    car.yaw = 0
    local _, cross = Air.forces(car, storm)
    assert(cross < 0 and Air.slip(car, 0.1, cross, mass) < 0)
    local _, again = Air.forces(car, storm)
    assert(again == cross)
    storm.seconds = storm.seconds + 2
    local _, gust = Air.forces(car, storm)
    assert(gust ~= cross)
    car.speed = 0
    assert(Air.slip(car, 1, cross, mass) == 0)
    car.yaw = math.pi
    local _, opposite = Air.forces(car, storm)
    assert(opposite > 0)
end

-- Engine telemetry stays inside a single legacy-size pose row, even across a gear change.
local function motion()
    local rows = {}
    for i, car in ipairs(fleet.list) do
        local p = Power.spec(car)
        car.driver, car.gear, car.rpm = i, p.gears, p.redline
        car.y = i % 2 == 0 and -3.275 or 67.439
        car.speed = math.min(car.spec.limit or 60, 60)
        rows[i] = Packet.row(car)
        assert(#rows[i] == 24)
    end
    local packets = Packet.batch(9, rows, true)
    assert(#packets == 2)
    for _, packet in ipairs(packets) do assert(#packet <= 1024 and receiver:receive(packet)) end
    for id, car in ipairs(fleet.list) do
        local copy = receiver.cars[id]
        assert(copy.gear == car.gear and math.abs(copy.rpm - car.rpm) <= 2.5 and copy.driver == id)
        assert(copy.y == car.y and math.abs(copy.speed - car.speed) < 0.002)
    end
    local car, copy = fleet.list[1], receiver.cars[1]
    car.gear, car.rpm, car.speed = -1, 978, -2
    local update = Packet.batch(12, {Packet.row(car)})[1]
    assert(receiver:receive(update))
    receiver:update(0.25)
    assert(copy.gear == -1 and copy.rpm == 980 and copy.suspension and math.abs(copy.speed+2) < 0.002)
    assert(not receiver:receive(packets[1]))
    local bad = rows[1]:sub(1,1) .. string.char(254) .. rows[1]:sub(3)
    assert(not receiver:receive(Packet.batch(13, {rows[2],bad})[1]))
    assert(copy.gear == -1 and copy.rpm == 980)
    local slope = {height = function(_, x, z) return -0.10*z end}
    copy.suspension, copy.yaw, copy.x, copy.y, copy.z = nil, 0, 0, 0, 0
    assert(math.abs(Ride.grade(slope, copy) - 0.10) < 1e-4)
end

-- Condition changes use the reliable lane. New peers see dents, existing peers see only changes.
local function readings()
    local sender = {fleet = fleet, garage = {}}
    Garage.diff(sender, 1)
    for i, car in ipairs(fleet.list) do
        car.damage, car.energy, car.dents, car.doors = i/100, 1-i/100, i * 139, i % 4^#Doors.of(car.spec)
    end
    local car, copy = fleet.list[1], receiver.cars[1]
    car.damage, car.energy, car.dents, car.doors = 1, 0, 2^20 - 1, 4^4 - 1
    local changed, join = Garage.diff(sender, 3, true)
    assert(#changed == #join)
    for i, page in ipairs(join) do assert(page == changed[i] and #page <= 1024 and receiver:receive(page)) end
    join = join[1]
    assert(copy.energy == 0 and copy.damage == 1 and copy.dents == 2^20 - 1 and copy.doors == 4^4 - 1)
    assert(not Garage.diff(sender, 6) and not receiver:receive(join))
    for id, source in ipairs(fleet.list) do
        assert(Condition.sample(receiver.cars[id]) == Condition.sample(source))
        assert(receiver.cars[id].doors == source.doors)
    end
    car.damage, car.energy, car.dents, car.doors = 0, 1, 0, 0
    local reset = Garage.diff(sender, 9)[1]
    assert(not reset:find("!") and receiver:receive(reset))
    assert(copy.energy == 1 and copy.damage == 0 and copy.dents == 0)
    assert(not receiver:receive(join) and not receiver:receive(join:sub(1,-2)) and not receiver:receive(join:rep(4)))
    local newer = join:gsub("G3 ", "G10 ")
    local damaged = newer:sub(1,-11) .. Condition.write(1001 * 2^30) .. "00"
    assert(not receiver:receive(damaged) and copy.damage == 0)
    assert(not Condition.read(Condition.write(1001 * 2^20), 1))
    assert(not receiver:receive(newer:sub(1,-3) .. "__"), "More doors than the car has")
    assert(receiver:receive(newer) and copy.damage == 1)
    assert(Condition.quantize(0.99999) == 999 and Condition.quantize(0.00001) == 1)
    receiver = Game.replication.receiver(peer)
    assert(copy.energy == 1 and copy.damage == 0 and copy.dents == 0 and not copy.suspension)
end

-- Fill all public and temporary slots. A high number must neither look like a bed nor reach another car.
local function fullFleet()
    local Temporary = require("games.linden.admin.fleet")
    local limit = require("games.linden.posture").maxCar
    local source = {vehicles = Fleet.new(world), dynamic = {list = {}}}
    local sender = Game.replication.sender(source)
    local cars = source.vehicles
    local first = #cars.list + 1
    assert(limit - #cars.list >= 50 * #require("games.linden.vehicles.catalog"), "Too few cars of one model")
    for id = first, limit do
        Temporary.add(cars, id, {x = 0, y = 0, z = id, yaw = 0})
    end
    cars.changed = true
    local state = Game.spawn(1, "Guest").state
    for id, car in ipairs(cars.list) do
        car.damage, car.dents = id%200/200, id
        car.off, car.locked, car.driver = id%2 == 0, id%3 == 0, id%128 + 1
        if id%5 == 0 then car.tumbling, car.pitch, car.roll = true, 0.5, -1 end
        state.sitting, state.car = true, id
        assert(Game.state.decode(Game.state.encode(state)).car == id)
        car.clock = id%256
        local _, own = Helm.read(Helm.write(car, 3))
        assert(own.id == id and own.clock == car.clock)
    end
    state.sitting, state.car, state.bed = false, nil, 1
    assert(Game.state.decode(Game.state.encode(state)).bed == 1)
    local function receive(_, data, reliable)
        assert(reliable and #data <= 1024 and receiver:receive(data))
    end
    local observer = {{x = 0, z = 0}}
    sender:step(3, observer, receive)
    for id, car in ipairs(cars.list) do
        local copy = receiver.cars[id]
        assert(copy.kind == car.kind and copy.damage == car.damage and copy.dents == id)
        assert(copy.off == car.off and copy.locked == car.locked and copy.driver == car.driver)
        assert(copy.tumbling == car.tumbling and math.abs(copy.z - car.z) < 0.001)
    end
    cars.list[64].damage = 0.1
    cars.list[limit].damage = 0.2
    sender:step(6, observer, receive)
    assert(receiver.cars[64].damage == 0.1 and receiver.cars[limit].damage == 0.2)
    assert(receiver.cars[limit-64].damage == (limit-64)%200/200)
end

forces()
motion()
readings()
fullFleet()
print("PASS drivetrain | sea breeze, gusts, grade, direction, 24-byte motion, fleet condition and rejoin")
