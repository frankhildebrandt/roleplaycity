local matter = require("games.linden.scenery.marks.kinds").matter
local Chassis = require("games.linden.vehicles.chassis")
local slope = require("games.linden.vehicles.slope")

-- Reconstruct the end of the rendered chord under the rear hub, including the road grade.
local function reaches(mark, car, world, side)
    local pitch, bank = slope(world.vehicles, car)
    local x, y, z = Chassis.hub(car, pitch, bank, side * car.spec.track, car.spec.axle)
    local half = mark.length / 2
    assert(math.abs(mark.x - math.sin(mark.yaw) * half - x) < 1e-6)
    assert(math.abs(mark.z - math.cos(mark.yaw) * half - z) < 1e-6)
    assert(math.abs(mark.y + mark.rise * half - (y - car.spec.radius)) < 1e-6)
end

-- A stop on the road must not scrub a tyre clean or deposit marks while it stands.
local function trafficLight(route, kind)
    local car, made, roll, world = route(-660, 800, -math.pi / 2, kind)
    roll(4, 0.35)
    roll(1, 0, 0, 0.025)
    local before = #made
    assert(made[before].matter == matter.dirt)
    car.speed = 0
    roll(1, 0)
    local stopped = #made
    assert(stopped - before == (car.spec.cycle and 1 or 2), "The last quarter metre was lost at the stop")
    assert(made[stopped].matter == matter.dirt and math.abs(made[stopped].length - 0.25) < 0.01)
    reaches(made[stopped], car, world, car.spec.cycle and 0 or 1)
    roll(49, 0)
    assert(#made == stopped, "Parked tyres kept shedding dirt")
    car.speed = 10
    roll(1, 0)
    assert(#made > stopped and made[#made].matter == matter.dirt, "A stop lost the carried dirt")
    assert(made[#made].strength < made[stopped].strength)
    assert(math.abs(made[#made].length - 1) < 0.01)
    return made[before].strength, made[#made].strength
end

local function wetStop(route)
    local car, made, roll, world, marks = route(-108, 60, 0)
    roll(2, 1)
    car.speed = 0
    roll(1, 0)
    assert(#made == 0)
    return car, made, roll, world, marks
end

-- The same slot may disappear, move out of sight, or receive a different car before the next update.
local function lost(route, change)
    local car, made, roll, world, marks = wetStop(route)
    if change == "jump" then
        car.x = car.x + 4
        roll(1, 0)
        car.x = car.x - 4
    elseif change == "remove" then
        world.vehicles.list[1] = nil
    elseif change == "replace" then
        world.vehicles.list[1] = {id = 1, x = car.x, y = car.y, z = car.z - 1, yaw = 0, speed = 10, spec = car.spec}
    elseif change == "model" then
        car.spec = require("games.linden.vehicles.catalog")[2]
    elseif change == "range" then
        marks:update(nil, world, {}, {}, {x = 0, z = 0}, 0.4)
    elseif change == "tumble" then
        car.tumbling = true
    end
    roll(1, 0)
    world.vehicles.list[1], car.tumbling, car.speed = car, false, 10
    roll(3, 0)
    assert(#made == 0, "A stale contact survived " .. change)
end

-- Stop on a bend in Klint. Both wet tracks end at the hubs, but only the grounded tyre keeps its water.
local function wetBend(route)
    local car, made, roll, world = route(314, 11934, 0)
    roll(2, 1)
    roll(1, 0, 0.6, 0.03)
    car.speed = 0
    roll(1, 0)
    assert(#made == 2 and made[1].matter == matter.wet and made[2].matter == matter.wet)
    reaches(made[1], car, world, -1)
    reaches(made[2], car, world, 1)

    local left = {contact = false}
    car.suspension = {pitch = 0, roll = 0, y = 0, wheels = {{}, left, {}, {contact = true}}}
    car.x = car.x + 0.12
    roll(1, 0)
    assert(#made == 2, "A stationary pose correction left a streak")
    left.contact, car.speed = true, 0.3
    roll(1, 0)
    car.speed = 0
    roll(1, 0)
    assert(#made == 2, "Three centimetres of creep left a new streak")
    car.speed = 10
    roll(2, 0)
    assert(#made == 4 and made[3].x > car.x and made[4].x > car.x)
end

return function(route)
    local before, after = trafficLight(route, 1)
    trafficLight(route, 12)
    trafficLight(route, 15)
    print(("marks | dirt before and after a 5 s stop %.3f -> %.3f"):format(before, after))
    local car, made, roll = wetStop(route)
    roll(10, 0)
    car.speed = 10
    roll(1, 0)
    assert(#made == 2 and made[1].matter == matter.wet, "A brief stop dried the tyres completely")
    car.speed = 0
    roll(1, 0)
    roll(1, 1, 0, 120)
    car.speed = 10
    roll(3, 0)
    assert(#made == 2, "Wet tyres never dried while parked")
    for _, change in ipairs({"jump", "remove", "replace", "model", "range", "tumble"}) do lost(route, change) end

    wetBend(route)

    local skid, rubber, coast = route(-108, 60, 0)
    skid.spin = 7
    coast(2, 0)
    coast(1, 0, 0, 0.03)
    assert(#rubber == 4)
    skid.speed, skid.spin = 0, 0
    coast(1, 0)
    assert(#rubber == 6 and rubber[5].matter == matter.rubber and rubber[5].strength < rubber[3].strength)
    skid.speed = 4
    coast(4, 0)
    assert(#rubber == 6, "A complete stop left a braking sample or carried a skid")

    local parked, _, wait, world, state = wetStop(route)
    world.vehicles.list[1] = {id = 1, x = parked.x, y = parked.y, z = parked.z, yaw = 0, speed = 0, spec = parked.spec}
    wait(2, 1)
    assert(next(state.cars) == nil, "A parked replacement inherited the previous car's track")
end
