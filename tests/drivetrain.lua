local Game = require("games.linden")
local World = require("engine.world")
local Fleet = require("games.linden.vehicles")
local Air = require("games.linden.vehicles.air")
local Power = require("games.linden.vehicles.power")
local Ride = require("games.linden.vehicles.ride")
local Condition = require("games.linden.replication.condition")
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
    assert(Air.slip(car, 1, cross, mass) == 0 and Power.step(car, 0, false, 20, 1, -0.15, 1500) == 0)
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
        car.speed = math.min(car.spec.limit, 19.85)
        rows[i] = Packet.row(car)
        assert(#rows[i] == 24)
    end
    local packets = Packet.batch(9, rows, true)
    assert(#packets == 1 and #packets[1] < 1024 and receiver:receive(packets[1]))
    for id, car in ipairs(fleet.list) do
        local copy = receiver.cars[id]
        assert(copy.gear == car.gear and math.abs(copy.rpm - car.rpm) <= 2.5 and copy.driver == id)
        assert(copy.y == car.y and math.abs(copy.speed - car.speed) < 0.001)
    end
    local car, copy = fleet.list[1], receiver.cars[1]
    car.gear, car.rpm, car.speed = -1, 978, -2
    local update = Packet.batch(12, {Packet.row(car)})[1]
    assert(receiver:receive(update))
    receiver:update(0.125)
    assert(copy.gear == -1 and copy.rpm == 980 and copy.suspension and copy.speed == -2)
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
        car.damage, car.energy, car.dents = i/100, 1-i/100, i * 139
    end
    local car, copy = fleet.list[1], receiver.cars[1]
    car.damage, car.energy, car.dents = 1, 0, 65535
    local changed, join = Garage.diff(sender, 3, true)
    assert(changed == join and #join < 1024 and receiver:receive(join))
    assert(copy.energy == 0 and copy.damage == 1 and copy.dents == 65535)
    assert(not Garage.diff(sender, 6) and not receiver:receive(join))
    for id, source in ipairs(fleet.list) do
        assert(Condition.sample(receiver.cars[id]) == Condition.sample(source))
    end
    car.damage, car.energy, car.dents = 0, 1, 0
    local reset = Garage.diff(sender, 9)
    assert(not reset:find("!") and receiver:receive(reset))
    assert(copy.energy == 1 and copy.damage == 0 and copy.dents == 0)
    assert(not receiver:receive(join) and not receiver:receive(join:sub(1,-2)) and not receiver:receive(join:rep(4)))
    local newer = join:gsub("G3 ", "G10 ")
    local damaged = newer:sub(1,-7) .. Condition.write(1001 * 67108864)
    assert(not receiver:receive(damaged) and copy.damage == 0)
    assert(not Condition.read(Condition.write(1001 * 65536), 1))
    assert(receiver:receive(newer) and copy.damage == 1)
    assert(Condition.quantize(0.99999) == 999 and Condition.quantize(0.00001) == 1)
    receiver = Game.replication.receiver(peer)
    assert(copy.energy == 1 and copy.damage == 0 and copy.dents == 0 and not copy.suspension)
end

forces()
motion()
readings()
print("PASS drivetrain | sea breeze, gusts, grade, direction, 24-byte motion, fleet condition and rejoin")
