local Look = require("games.linden.character.look")
local Posture = require("games.linden.posture")
local Range = require("tests.driving_range")
local Riders = require("games.linden.vehicles.riders")
local Seating = require("games.linden.vehicles.seating")
local Setup = require("games.linden.vehicles.dynamics.setup")
local State = require("games.linden.state")
local Weight = require("games.linden.character.weight")
local Chassis = require("games.linden.vehicles.chassis")
local Fleet = require("games.linden.vehicles")
local World = require("engine.world")
local models = require("games.linden.vehicles.catalog")

local function close(a, b, e) return math.abs(a - b) < (e or 1e-6) end

local function look(changes)
    local result = Look.neutral()
    for key, value in pairs(changes or {}) do result[key] = value end
    return result
end

-- Weights of the figure: ordinary people, and both ends of the sliders.
assert(close(Weight.of(look()), 70, 0.5) and close(Weight.of(look({body = 2})), 57.5, 0.5))
local slim = Weight.of(look({body = 2, height = 1, build = 1, fullness = 1, belly = 1, thighSize = 1}))
local heavy = Weight.of(look({height = 9, build = 9, fullness = 9, belly = 9, thighSize = 9}))
assert(slim > 28 and slim < 45 and heavy > 150 and heavy < 230, slim .. " " .. heavy)
for _, key in ipairs({"build", "fullness", "belly", "hipWidth", "glutes", "thighSize", "armSize", "calfSize", "height"}) do
    local last = 0
    for step = 1, 9 do
        local kg = Weight.of(look({[key] = step}))
        assert(kg > last, key)
        last = kg
    end
end

-- Seats per model, all inside the body and on both sides of it.
local counts = {4, 4, 4, 4, 5, 2, 7, 2, 19, 2, 2, 1, 1, 1, 1, 2, 4, 2, 2, 2}
for kind, spec in ipairs(models) do
    local seats = Seating.of(spec)
    assert(#seats == counts[kind], spec.name)
    assert(seats[1].x == spec.seatX and seats[1].y == spec.seatY and seats[1].z == spec.seatZ)
    for i, place in ipairs(seats) do
        assert(math.abs(place.x) < spec.halfWidth - 0.2 and math.abs(place.z) < spec.halfLength - 0.2)
        for j = 1, i - 1 do
            local other = seats[j]
            assert((place.x - other.x)^2 + (place.z - other.z)^2 > 0.37^2, spec.name .. " seats overlap")
        end
    end
end

-- The seat travels with the state of a player.
local code = Look.encode(Look.neutral())
for _, seat in ipairs({1, 2, 19, 32}) do
    local state = State.decode(State.encode({look = code, sitting = true, wave = 0, mode = 1, floor = 0, walk = 1,
                                             car = Posture.maxCar, seat = seat > 1 and seat or nil}))
    assert(state.car == Posture.maxCar and (state.seat or 1) == seat and not state.carry and not state.bed)
end

local world = World.new({size = 48, extent = 400, generate = function() end})
local fleet = setmetatable({world = world, list = {}, loose = {}, ajar = {}}, Fleet)
local function person(id, x, z, changes)
    return {id = id, x = x, z = z, yaw = 0, speed = 0, state = {look = Look.encode(look(changes)), floor = 0}}
end

-- A family gets in one after the other. The first one drives, a fifth person finds no seat.
local car = fleet:add(1, 3, {x = 0, z = 0}, 0)
local people = {}
for id, spot in ipairs({{-1.5, 0}, {1.5, 0}, {1.5, 0.8}, {-1.5, 0.8}, {1.5, 0.3}}) do people[id] = person(id, spot[1], spot[2]) end
for id = 1, 4 do assert(fleet:use(people[id], people), id) end
assert(not fleet:use(people[5], people) and car.driver == 1)
for id, seat in ipairs({1, 2, 3, 4}) do
    local p, place = people[id], Seating.place(car, seat)
    assert(car.riders[seat] == p and (p.state.seat or 1) == seat and p.state.car == 1)
    assert(close(p.x, place.x) and close(p.z, place.z))
end

-- They all go where the car goes, and only the driver steers it.
for _ = 1, 180 do
    for id = 1, 4 do assert(fleet:step(people[id], {right = 0, forward = id == 1 and 1 or -1}, 1/60)) end
end
assert(car.speed > 8 and car.z < -10)
for id = 2, 4 do
    local x, z = Chassis.point(car, Seating.place(car, id).x, Seating.place(car, id).z)
    assert(close(people[id].x, x) and close(people[id].z, z))
end
assert(not fleet:use(people[3], people), "Nobody jumps out of a moving car")

-- The car stays for the others when the driver leaves, and the next person takes the wheel.
car.speed, car.vx, car.vz, car.turn = 0, 0, 0, 0
assert(fleet:use(people[1], people) and not car.driver and car.riders[2] == people[2])
people[5].x, people[5].z = car.x - 1.5, car.z
people[1].x = people[1].x - 5
assert(fleet:use(people[5], people) and car.driver == 5)
fleet:clear(car)
assert(not next(car.riders) and not car.load and not car.driver)
for id = 1, 5 do assert(not people[id].state.car and not people[id].state.sitting and not people[id].state.seat) end

-- Only the keeper drives a rented car. Others ride along once the keeper sits in it.
local host, guest = person(11, car.x - 1.5, car.z), person(12, car.x + 1.5, car.z)
car.keeper = host
assert(not fleet:use(guest, {}) and fleet:use(host, {}) and fleet:use(guest, {}) and guest.state.seat == 2)
fleet:clear(car)
car.keeper = nil

-- A bus: in at the front and in the middle, and out again through the nearer door.
local bus = fleet:add(2, 9, {x = 30, z = 0}, 0)
local crew = {}
for i = 1, 19 do
    crew[i] = person(20 + i, 30 + 1.8, i == 1 and -3.3 or 0.89)
    assert(fleet:use(crew[i], {}), "Seat " .. i)
end
assert(not fleet:use(person(50, 31.8, 0.89), {}))
assert(fleet:use(crew[19], {}) and close(crew[19].z, 0.89, 1.1) and crew[19].x > 31)

-- A client reads the same seats and the same load from the states alone.
local mirror = setmetatable({world = world, list = {}, loose = {}, ajar = {}}, Fleet)
local copy = mirror:add(2, 9, {x = 30, z = 0}, 0)
Riders.observe(mirror, crew)
assert(copy.load.count == 18 and close(copy.load.mass, bus.load.mass) and close(copy.load.high, bus.load.high))
local before = copy.load
Riders.observe(mirror, crew)
assert(copy.load == before, "The load is only measured when it changes")
Riders.observe(mirror, {})
assert(not copy.load)

-- Weight changes the drive: slower off the line, longer to stop, and heavier at the rear axle.
local function drive(kind, riders)
    local range, c = Range.new(), Range.car(kind)
    for seat, changes in pairs(riders) do Riders.board(c, person(seat, 0, 0, changes), seat) end
    local setup = not c.spec.cycle and Setup.read(c)
    return setup, Range.sprint(range, c, c.spec.cycle and 10 or 80 / 3.6), Range.stop(range, c), c
end
local big = {height = 7, fullness = 9, belly = 9}
local light, quick, short = drive(2, {{}})
local full, sluggish, long = drive(2, {big, big, big, big})
assert(full.mass > light.mass + 400 and full.ahead < light.ahead - 0.05 and full.lever > light.lever)
assert(sluggish > quick * 1.2 and long > short, sluggish .. " " .. quick .. " " .. long .. " " .. short)
local _, spry = drive(14, {{body = 2, height = 1}})
local _, tired = drive(14, {big})
assert(tired > spry * 1.15, "The moped feels its rider")

-- The body sinks and leans to the side where people sit.
local _, _, _, loaded = drive(2, {{}, big})
local s = loaded.suspension
assert(s.laden > s.mass + 60 and s.bank < -0.001)
print(("PASS passengers | %d kg to %d kg, 80 km/h in %.1f s alone and %.1f s with four heavy people, %.1f and %.1f m to stop"):format(
    slim, heavy, quick, sluggish, short, long))
