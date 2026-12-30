local Chassis = require("games.linden.vehicles.chassis")
local Drive = require("games.linden.vehicles.drive")
local Helm = require("games.linden.replication.helm")
local Impact = require("games.linden.vehicles.dynamics.impact")
local Packet = require("games.linden.replication.packet")
local Range = require("tests.driving_range")
local Tumble = require("games.linden.vehicles.dynamics.tumble")
local tick = 1 / 60

local function energy(car)
    local v = (car.vx or 0)^2 + (car.vz or 0)^2 + (car.rise or 0)^2
    return v / 2 + 9.81 * math.max(0, car.y)
end

-- Drive the first car for some seconds. Return how high and how far over each one went, and how long it was off its
-- wheels. Nothing may gain energy while it tumbles.
local function run(range, cars, move, seconds)
    range.list = cars
    local logs = {}
    for i, car in ipairs(cars) do car.id, logs[i] = i, {peak = 0, tilt = 0, air = 0} end
    for _ = 1, seconds * 60 do
        local before = energy(cars[1])
        local loose = cars[1].tumbling
        Drive.step(range, cars[1], move, tick)
        if loose and #cars == 1 then assert(energy(cars[1]) < before + 0.12 * before + 1, "A wreck gains energy") end
        for car in pairs(range.loose) do
            if car == cars[1] or not Impact.coast(range, car, tick) then range.loose[car] = nil end
        end
        for i, car in ipairs(cars) do
            assert(car.x == car.x and car.y == car.y and car.damage >= 0 and car.damage <= 1)
            if car.tumbling then
                local log = logs[i]
                log.air = log.air + tick
                log.tilt = math.max(log.tilt, math.abs(car.roll), math.abs(car.pitch))
                log.peak = math.max(log.peak, car.y - range.world:height(car.x, car.z))
            end
        end
    end
    return logs
end

local function sideways(car, speed)
    car.vx, car.vz, car.turn, car.push, car.pull, car.spin = speed, -car.speed, 0, 0, 0, 0
    return car
end

-- A crest throws a fast car into the air and leaves a slow one on the road.
local function hill(_, z) return 3 * math.exp(-((z + 120) / 28)^2) end
local slow, fast = Range.car(3, 20), Range.car(3, 45)
local crawl = run(Range.new({height = hill}), {slow}, {forward = 0.3}, 6)[1]
local jump = run(Range.new({height = hill}), {fast}, {forward = 0.6}, 6)[1]
assert(crawl.peak < 0.15 and jump.peak > 0.5 and jump.peak < 2.5, crawl.peak .. " " .. jump.peak)
assert(not fast.tumbling and fast.damage < 0.1 and fast.speed > 20, "Lands on its wheels and drives on")

-- So does a ramp, and even a bus takes off from it.
local function ramp(_, z) return z < -40 and z > -52 and (-40 - z) * 0.25 or 0 end
for _, trial in ipairs({{2, 30, 3}, {9, 20, 1.5}}) do
    local car = Range.car(trial[1], trial[2])
    local log = run(Range.new({height = ramp}), {car}, {forward = 1}, 7)[1]
    assert(log.peak > trial[3] and log.air > 0.8 and not car.tumbling, car.spec.name .. " " .. log.peak)
end

-- A kerb trips what slides into it sideways. Tall and narrow bodies go first, a flat sports car stays down.
local function kerb(x) return x > 8 and 0.14 or 0 end
local function trip(kind, speed)
    local car = sideways(Range.car(kind, 8), speed)
    return run(Range.new({height = kerb}), {car}, {hand = true, run = true}, 5)[1].tilt, car
end
assert(trip(5, 6) < 1 and trip(8, 6) < 1)
local tall, lorry = trip(8, 12)
local flipped, compact = trip(2, 16)
local flat = trip(16, 10)
assert(tall > 1.4 and lorry.damage > 0.03 and flipped > 1.4 and flat < 0.8, ("%.2f %.2f %.2f %.2f"):format(tall, flipped, flat, lorry.damage))
assert(compact.dents > 0 and compact.damage > 0.06, "Rolling over leaves marks")

-- A hard blow into the side tips the car that takes it. Neither starts to move out of nothing.
local function broadside(speed)
    local a, b = Range.car(3, speed), Range.car(2, 0)
    b.z, b.yaw = -20, math.pi / 2
    local logs = run(Range.new(), {a, b}, {forward = 0.3}, 6)
    return logs[2], a, b
end
local mild, _, dented = broadside(14)
local hard, _, wreck = broadside(30)
assert(mild.tilt < 0.6 and hard.tilt > 1.2 and wreck.damage > dented.damage and dented.damage > 0)

-- On its roof a car comes to rest. Then nothing changes any more until somebody sets it up again.
local range, car = Range.new(), Range.car(3, 0)
range.list = {car}
car.vx, car.vz, car.turn, car.y = 0, 0, 0, 1.7
Tumble.start(car, 0, 2.8, 0, 0, 0)
for _ = 1, 480 do Drive.step(range, car, {forward = 1}, tick) end
assert(Tumble.stranded(car) and math.abs(car.roll) > 2.6 and car.speed == 0)
local x, y, z, roll = car.x, car.y, car.z, car.roll
for _ = 1, 60 do Drive.step(range, car, {forward = 1}, tick) end
assert(car.x == x and car.y == y and car.z == z and car.roll == roll)
car.righting = true
local turns = 0
while car.tumbling do
    Drive.step(range, car, nil, tick)
    turns = turns + 1
    assert(turns < 200)
end
assert(turns > 40 and math.abs(car.y) < 0.05 and not car.righting)
assert(Range.sprint(range, car, 5) < 4, "It drives again")

-- Both packets carry the attitude. The driver also gets the rates, to calculate on.
car = Range.car(3, 20)
sideways(car, 5)
car.clock, car.driver, car.x, car.y, car.z = 7, 3, 12.5, 2.25, -40
Tumble.start(car, 0.4, -2.2, 1.5, 0.7, -1.9)
car.hover = 0.3
local _, state = Helm.read(Helm.write(car, 90))
assert(state.tumbling)
for _, key in ipairs({"x", "y", "z", "pitch", "roll", "rise", "wx", "wz", "hover", "vx", "vz"}) do
    assert(math.abs(state[key] - car[key]) < 0.005, key)
end
local receiver = {cars = {[car.id] = car}, bodies = {}, edge = 24600}
local _, changes = Packet.decode(Packet.batch(90, {Packet.row(car)})[1], receiver)
local seen = assert(changes and changes[car])
assert(seen.tumbling and math.abs(seen.pitch - 0.4) < 0.002 and math.abs(seen.roll + 2.2) < 0.002)
assert(math.abs(Chassis.angle(seen.yaw - car.yaw)) < 0.002 and math.abs(seen.y - 2.25) < 0.02)
print(("PASS vehicle_rollover | crest %.1f m high, lorry %.0f°, compact %.0f°, struck car %.0f°, back up in %.1f s"):format(
    jump.peak, math.deg(tall), math.deg(flipped), math.deg(hard.tilt), turns / 60))
