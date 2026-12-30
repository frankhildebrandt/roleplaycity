local Riders = require("games.linden.vehicles.riders")
local Game = require("games.linden")
local World = require("engine.world")
local Slide = require("games.linden.vehicles.slide")
local pilot = require("tests.road_pilot")
local tick = 1 / 60

local function island()
    local world = World.new(Game.layout)
    world.vehicles = require("games.linden.vehicles").new(world)
    return world, world.vehicles
end

local function mount(fleet, kind, pose)
    local car
    for _, one in ipairs(fleet.list) do if one.kind == kind and not one.driver then car = one end end
    car.x, car.z, car.yaw = pose.x, pose.z, pose.yaw
    car.y = fleet.world:height(pose.x, pose.z)
    local me = Game.spawn(1, "Fahrer")
    me.x, me.z, me.standing = car.x, car.z, {x = car.x, z = car.z, floor = 0}
    Riders.board(car, me, 1)
    return car, me
end

-- Anybody can chase over the roads of the island: a plain driver reaches the other end at speed without a scratch.
for _, trip in ipairs({{"Talstraße", 16, 60, 195}, {"Mühlenweg", 2, 50, 160}, {"Kapstraße", 10, 55, 185}, {"Westbogen", 5, 45, 150}}) do
    local name, kind, fastest, reached = unpack(trip)
    local world, fleet = island()
    local start, drive = pilot(name, fastest)
    local car, me = mount(fleet, kind, start)
    local top, arrived = 0
    for _ = 1, 100 * 60 do
        local move
        move, arrived = drive(car)
        if arrived then break end
        assert(fleet:step(me, move, tick))
        top = math.max(top, car.speed * 3.6)
    end
    assert(arrived and car.damage == 0, name .. " ends early at " .. car.x .. "/" .. car.z .. " with damage " .. car.damage)
    assert(top > reached, name .. " only allows " .. top .. " km/h")
end

-- Ramming a parked car pushes it away, dents both and leaves the lighter one with more speed.
local world, fleet = island()
local place = {x = -108, z = 60, yaw = 0}
local car, me = mount(fleet, 5, place)
local target = fleet.list[1]
target.x, target.z, target.yaw = -108, 60 - 14, 0
target.y = world:height(target.x, target.z)
car.speed = 15
for _ = 1, 60 do
    fleet:step(me, {forward = 1}, tick)
    fleet:settle(tick)
end
assert(target.z < 45 and target.damage > 0 and car.damage > 0 and car.damage < 1, "The parked car does not move")
for _ = 1, 300 do fleet:settle(tick) end
assert(not next(fleet.loose) and target.speed == 0)

-- Somebody on the road is knocked over, and the car hardly slows down. At walking pace it only stops.
for _, speed in ipairs({12, 2}) do
    world, fleet = island()
    car, me = mount(fleet, 2, place)
    local walker = Game.spawn(2, "Fußgänger")
    walker.x, walker.z = place.x, place.z - 4
    world.players = {me, walker}
    car.speed = speed
    for _ = 1, 90 do fleet:step(me, {right = 0, forward = 0.1}, tick) end
    assert((walker.state.ragdoll ~= nil) == (speed == 12) and car.damage == 0)
    assert(speed == 2 and car.z > place.z - 4 or car.z < place.z - 8, "The driver does not get past")
end

-- Seen from outside, a slide shows in the places a car passes, and a jump over the map does not.
local seen = {x = 0, z = 0, yaw = 0, speed = 15, spec = car.spec}
for i = 1, 40 do
    seen.x, seen.z, seen.yaw = i * 0.13, -i * 0.21, 0
    Slide.observe(seen, tick)
end
assert(Slide.amount(seen) > 0.8)
for i = 1, 40 do
    seen.z = seen.z - 0.25
    Slide.observe(seen, tick)
end
assert(Slide.amount(seen) < 0.05)
seen.x = 900
Slide.observe(seen, tick)
assert(not seen.vx and Slide.amount(seen) == 0)
print("PASS vehicle_chase | four roads at speed, ramming, pedestrians and slides")
