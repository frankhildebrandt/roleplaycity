local Chassis = require("games.linden.vehicles.chassis")
local Condition = require("games.linden.replication.condition")
local Doors = require("games.linden.vehicles.doors")
local Fleet = require("games.linden.vehicles")
local Hinges = require("games.linden.vehicles.doors.hinges")
local Look = require("games.linden.character.look")
local Passage = require("games.linden.vehicles.passage")
local Seating = require("games.linden.vehicles.seating")
local Swing = require("games.linden.vehicles.doors.swing")
local World = require("engine.world")
local Zones = require("games.linden.vehicles.damage.zones")
local models = require("games.linden.vehicles.catalog")
local tick = 1 / 60
local world = World.new({size = 48, extent = 400, generate = function() end})

local function garage()
    return setmetatable({world = world, list = {}, loose = {}, ajar = {}}, Fleet)
end

local function person(id, x, z)
    return {id = id, x = x, z = z, yaw = 0, speed = 0, state = {look = Look.encode(Look.neutral()), floor = 0}}
end

local function wait(fleet, seconds, done)
    for i = 1, seconds * 60 do
        fleet:settle(tick)
        if done and done() then return i * tick end
    end
end

-- Every seat of every car has a door, and every door fits into the two symbols of the garage packet.
for _, spec in ipairs(models) do
    assert(#Doors.of(spec) <= 6 and (#Doors.of(spec) == 0) == (spec.cycle ~= nil), spec.name)
    for seat = 1, #Seating.of(spec) do
        local entry = Seating.door({spec = spec}, seat)
        local door = Doors.of(spec)[entry.door]
        assert(spec.cycle or door.side == entry.side, spec.name)
    end
end

-- A door opens shortly before somebody gets in, and shuts behind them.
local fleet = garage()
local car = fleet:add(1, 2, {x = 0, z = 0}, 0)
local me = person(1, -1.9, 1)
assert(fleet:use(me, {}) and me.state.car == 1 and Doors.read(car, 1) == Doors.shut)
local opened = wait(fleet, 2, function() return Doors.read(car, 1) == Doors.open end)
local shut = wait(fleet, 3, function() return Doors.read(car, 1) == Doors.shut end)
assert(opened and opened < 0.6 and shut and shut > 0.9 and not next(fleet.ajar) and car.doors == 0)

-- Whoever changes their mind while the door is still open keeps it open, and it shuts after the last of them.
Hinges.swing(fleet, car, 1, 0, 1)
wait(fleet, 0.5)
Hinges.swing(fleet, car, 1, 0.3, 1)
assert(Doors.read(car, 1) == Doors.open and wait(fleet, 3, function() return Doors.read(car, 1) == Doors.shut end) > 0.9)
assert(not next(fleet.ajar))

-- A bent door stays shut. The driver slides over and leaves on the other side.
local function hurt(target, zone, amount, z)
    target.dents = amount * zone
    Hinges.strike(target, zone, z)
end
hurt(car, Zones.left, 3, 0)
assert(Doors.read(car, 1) == Doors.shut)
hurt(car, Zones.left, 5, 0)
assert(Doors.read(car, 1) == Doors.jammed and Doors.read(car, 2) == Doors.shut)
assert(fleet:use(me, {}) and me.x > 1 and Doors.read(car, 1) == Doors.jammed)
assert(wait(fleet, 2, function() return Doors.read(car, 2) == Doors.open end))
wait(fleet, 3)

-- From outside it does not open either, and the other side leads to the wheel.
local outside = person(2, -1.9, 0.2)
local near, seat, jams = fleet:nearest(outside)
assert(near == car and not seat and jams and not fleet:use(outside, {}))
outside.x = 1.9
assert(fleet:use(outside, {}) and car.driver == 2 and (outside.state.seat or 1) == 1)

-- With somebody on the next seat the driver kicks the bent door off its hinges.
local mate = person(3, 1.9, 0.2)
wait(fleet, 3)
assert(fleet:use(mate, {}) and mate.state.seat == 2)
wait(fleet, 3)
assert(fleet:use(outside, {}) and outside.x < -1 and Doors.read(car, 1) == Doors.gone)
fleet:clear(car)
car.doors = 0
Doors.write(car, 1, Doors.jammed)
Doors.write(car, 2, Doors.jammed)
outside.x, outside.z = -1.9, 0.2
assert(fleet:use(outside, {}) and Doors.read(car, 1) == Doors.gone, "One of two bent doors gives way")
fleet:clear(car)

-- A hard blow takes the door off at once, a light one only if it stands open. Blows elsewhere spare it.
car.doors = 0
hurt(car, Zones.right, 10, 0)
assert(Doors.read(car, 2) == Doors.gone and Doors.read(car, 1) == Doors.shut)
car.doors = Doors.open
hurt(car, Zones.left, 4, 0)
assert(Doors.read(car, 1) == Doors.gone)
car.doors = 0
hurt(car, Zones.front, 15, 0)
hurt(car, Zones.left, 12, -car.spec.halfLength)
assert(car.doors == 0)

-- Drive past another car with an open door: it is torn off. At walking pace it only shuts.
local function pass(speed)
    local yard = garage()
    local a, b = yard:add(1, 2, {x = 0, z = 0}, 0), yard:add(2, 2, {x = -2.45, z = -6}, 0)
    Hinges.swing(yard, a, 1, 0, 30)
    yard:settle(tick)
    assert(Doors.read(a, 1) == Doors.open)
    for _ = 1, 9 / speed * 60 do
        b.speed, b.z = -speed, b.z + speed * tick
        yard:settle(tick)
    end
    return Doors.read(a, 1)
end
assert(pass(8) == Doors.gone and pass(1) == Doors.shut)

-- Next to a wall the door opens only as far as there is room.
local tight = garage()
local inner = tight:add(1, 2, {x = 0, z = 0}, 0)
assert(Hinges.room(tight, inner, 1) == 1)
tight:add(2, 2, {x = -2.5, z = 0}, 0)
assert(Hinges.room(tight, inner, 1) < 0.8 and Hinges.room(tight, inner, 2) == 1)

-- The repair hangs all doors in again.
car.doors, car.damage = 3 + 4 * 2, 0.5
require("games.linden.vehicles.damage").repair(car)
assert(car.doors == 0 and Condition.sample(car) == Condition.new)

-- The seen way begins where the player stood, ends on the seat, and never jumps.
local function watch(kind, x, z, seats, prepare)
    local view = garage()
    local c = view:add(1, kind, {x = 0, z = 0}, 0.7)
    if prepare then prepare(c) end
    local u, v = Chassis.point(c, x, z)
    local p = person(1, u, v)
    local players = {[1] = p}
    Passage.observe(view, players, tick)
    assert(view:use(p, players) and (p.state.seat or 1) == seats, c.spec.name)
    local function run(from, to)
        local lastX, lastZ, count, shifted = from[1], from[2], 0, false
        Passage.observe(view, players, tick)
        while view.passages[1] do
            local px, pz, _, seated = view.passages[1]:sample()
            assert(p.boarding and seated >= 0 and seated <= 1)
            assert((px - lastX)^2 + (pz - lastZ)^2 < 0.16^2, c.spec.name .. " jumps")
            lastX, lastZ, count, shifted = px, pz, count + 1, shifted or view.passages[1].shift ~= nil and view.passages[1].cross > 0
            Passage.observe(view, players, tick)
        end
        assert(not p.boarding and count > 40 and (lastX - to[1])^2 + (lastZ - to[2])^2 < 0.1^2, c.spec.name)
        return shifted
    end
    local place = Seating.place(c, seats)
    local sx, sz = Chassis.point(c, place.x, place.z)
    local slides = run({u, v}, {sx, sz})
    assert(view:use(p, players) and not p.state.car)
    return slides, run({sx, sz}, {p.x, p.z})
end
for _, kind in ipairs({1, 2, 3, 5, 6, 7, 8, 10, 11, 16, 18, 19, 20}) do
    local left = -models[kind].halfWidth - 0.7
    local slides, back = watch(kind, left, models[kind].seatZ + 0.3, 1)
    assert(not slides and not back)
    slides = watch(kind, -left, models[kind].seatZ + 0.3, 1)
    assert(slides, "Over the next seat to the wheel")
    _, back = watch(kind, -left, models[kind].seatZ + 0.3, 1, function(c) Doors.write(c, 1, Doors.jammed) end)
    assert(back, "And back out the same way when the own door is bent")
end
watch(9, models[9].halfWidth + 0.7, -3.1, 1)
watch(9, models[9].halfWidth + 0.7, 1.1, 2)

-- The drawn door follows the state. A lost one flies off for those who see it happen.
local stage = garage()
local shown = stage:add(1, 2, {x = 0, z = 0}, 0)
shown.doors = Doors.open
for _ = 1, 15 do Swing.step(stage, tick, false) end
local half = Swing.amount(shown, 1)
for _ = 1, 15 do Swing.step(stage, tick, false) end
assert(half > 0.2 and half < 0.8 and Swing.amount(shown, 1) == 1)
shown.doors = Doors.gone
Swing.step(stage, tick, false)
assert(#stage.debris == 1 and not shown.swing)
for _ = 1, 240 do Swing.step(stage, tick, false) end
assert(stage.debris[1].rest and stage.debris[1].y > 0 and stage.debris[1].y < 0.2 and math.abs(stage.debris[1].x) < 6)
for _ = 1, 3600 do Swing.step(stage, tick, false) end
assert(#stage.debris == 0)
local old = stage:add(2, 2, {x = 9, z = 0}, 0)
old.doors = Doors.gone
Swing.step(stage, tick, true)
assert(#stage.debris == 0, "A wreck from before does not lose its door again")
