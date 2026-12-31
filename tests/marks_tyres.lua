-- Feed the real rear hubs and terrain to the mark renderer, one contact per wheel at most.
local Marks = require("games.linden.scenery.marks")
local Kinds = require("games.linden.scenery.marks.kinds")
local Terrain = require("games.linden.island.terrain")
local models = require("games.linden.vehicles.catalog")
local matter = Kinds.matter

local function route(x, z, yaw, kind)
    local marks, made, time = Marks.new(), {}, 0
    local car = {id = 1, x = x, z = z, y = Terrain.height(x, z), yaw = yaw, speed = 10, steer = 0, spec = models[kind or 1]}
    local world = {environment = {weather = {0, 0, 0, 0}}, height = function(_, u, v) return Terrain.height(u, v) end,
                   grid = {at = function() end}, open = {}}
    world.vehicles = {list = {car}, world = world}
    local renderer = {mark = function(_, mark)
        assert(mark.shape == Kinds.shape.tyre and mark.length > 0 and mark.length <= 6)
        assert(mark.strength > 0 and mark.strength <= 1 and mark.life > 0)
        if mark.matter == matter.rubber or mark.matter == matter.dent then assert(not mark.falloff) end
        made[#made + 1] = mark
    end}
    marks:update(renderer, world, {}, {}, car, time)

    local function roll(frames, moisture, turn, dt)
        dt = dt or 0.1
        world.environment.weather[4] = moisture
        for i = 1, frames do
            car.yaw = car.yaw + (turn or 0) * dt
            car.vx, car.vz = -math.sin(car.yaw) * car.speed, -math.cos(car.yaw) * car.speed
            car.x, car.z = car.x + car.vx * dt, car.z + car.vz * dt
            car.y, time = Terrain.height(car.x, car.z), time + dt
            marks:update(renderer, world, {}, {}, car, time)
        end
    end
    return car, made, roll, world, marks
end

require("tests.marks_stops")(route)
require("tests.marks_film")(route)

-- Carry water off the wet road. Shorter time steps change chord lengths but not the amount of water.
local function drying(dt)
    local _, made, roll = route(-108, 60, 0)
    roll(math.floor(0.3 / dt + 0.5), 1, 0, dt)
    assert(#made == 0, "A wet road already has a film of water")
    roll(2 / dt, 0, 0, dt)
    local length, water = 0, 0
    for i = 1, #made, 2 do
        local mark = made[i]
        assert(mark.matter == matter.wet and mark.open == 1 and mark.x < -108 and made[i+1].x > -108)
        if i > 1 then
            local previous = made[i-2]
            assert(mark.strength < previous.strength and mark.life < previous.life)
        end
        length, water = length + mark.length, water + mark.length * mark.strength
    end
    assert(length > 8 and length < 13 and made[#made].strength < 0.18)
    print(("marks | dt %.3f s, wet %.2f m, integrated strength %.3f m"):format(dt, length, water))
    return water
end
assert(math.abs(drying(0.1) - drying(0.025)) < 0.1)

-- The same field crossing leaves more mud after rain than dust on a dry day.
local function crossing(moisture)
    local _, made, roll = route(-660, 800, -math.pi / 2)
    roll(12, moisture)
    assert(made[1].matter == matter.dent)
    local length, first = 0, nil
    for i = 1, #made, 2 do
        local mark = made[i]
        if mark.matter == matter.dirt then
            first = first or mark
            length = length + mark.length
        end
    end
    assert(first and length < 7 and made[#made].strength < first.strength)
    return length, first
end
local dust, dry = crossing(0)
local mud, damp = crossing(0.35)
local washed, rain = crossing(1)
assert(mud > dust and damp.strength > dry.strength)
assert(washed < mud and rain.strength < damp.strength and rain.life < damp.life)
print(("marks | dust %.2f m, mud %.2f m, rinsed %.2f m"):format(dust, mud, washed))

-- Turning alone scuffs no asphalt. Spinning widens and darkens the outside tyre, less so on a damp road.
local function corner(spin, moisture)
    local car, made, roll = route(-108, 60, 0)
    car.spin = spin
    roll(3, moisture, 0.6)
    return made
end
assert(#corner(0, 0) == 0 and #corner(7, 1) == 0)
local light, hard, dampSkid = corner(4, 0), corner(7, 0), corner(7, 0.25)
assert(hard[1].matter == matter.rubber and hard[2].strength > hard[1].strength and hard[2].width > hard[1].width)
assert(hard[1].strength > light[1].strength and hard[1].strength > dampSkid[1].strength)
assert(hard[2].life > dampSkid[2].life and hard[1].yaw < hard[3].yaw)
print(("marks | inside %.3f, outside %.3f, damp outside %.3f"):format(hard[1].strength, hard[2].strength, dampSkid[2].strength))

-- A rolling tyre quickly stops shedding rubber once grip returns.
local sliding, tail, coast = route(-108, 60, 0)
sliding.spin = 7
coast(2, 0)
sliding.spin = 0
coast(10, 0)
assert(#tail > 4 and #tail <= 8 and tail[5].strength < tail[3].strength)

-- The covered part of a wet road receives water and the rain cannot wash it off.
local _, covered, drive, world = route(-108, 60, 0)
local roof = {x = -108, z = 53, w = 5, d = 8, y = 3, h = 0.1}
local cell = {shops = {}, solids = {roof}}
world.grid.at = function() return cell end
drive(5, 1)
assert(#covered > 0 and covered[1].matter == matter.wet and covered[1].open == 0)

-- A short snap at walking speed, a large teleport and an abrupt change of heading all break the trail.
for _, jump in ipairs({{x = 4}, {z = 20}, {yaw = math.pi}}) do
    local car, made, roll = route(-108, 60, 0)
    roll(2, 1)
    car.speed = 3
    for field, offset in pairs(jump) do car[field] = car[field] + offset end
    roll(12, 0)
    assert(#made == 0, "A snap carries water or looks like hard braking")
end

-- A cycle must forget its wet rear contact even when the correction is shorter than the six metre segment limit.
for kind = 12, 15 do
    for _, change in ipairs({"position", "heading", "clock"}) do
        local cycle, made, roll = route(-108, 60, 0, kind)
        assert(cycle.spec.cycle)
        cycle.speed = 6
        roll(4, 1)
        roll(1, 0)
        assert(#made == 1 and made[1].matter == matter.wet)
        if change == "position" then cycle.x = cycle.x + 4
        elseif change == "heading" then cycle.yaw = math.pi / 2
        else roll(1, 0, 0, -0.1) end
        roll(4, 0)
        assert(#made == 1, ("%s left %d stale marks after %s correction"):format(cycle.spec.name, #made - 1, change))
        roll(2, 1)
        roll(1, 0)
        assert(#made == 2 and made[2].matter == matter.wet and math.abs(made[2].length - 0.6) < 0.01)
    end
end

-- A bicycle has one centred track. Rear load affects pressure, and lifting the wheel ends the wet trail.
local bike, single, pedal = route(-108, 60, 0, 12)
assert(bike.spec.cycle and bike.spec.crank)
bike.speed = 6
pedal(2, 1)
pedal(1, 0)
assert(#single == 1 and single[1].width < 0.08 and single[1].x == bike.x)
pedal(1, 0, 0.6)
pedal(2, 0, -0.6)
assert(#single == 4)
for i = 2, #single do assert(single[i].strength < single[i-1].strength and single[i].width == single[1].width) end
local rear = {contact = true, load = 250}
bike.suspension = {pitch = 0, roll = 0, y = 0, laden = 90, wheels = {{}, rear}}
pedal(2, 1)
pedal(1, 0)
rear.load = 550
pedal(2, 1)
pedal(1, 0)
assert(single[5].strength < single[6].strength and single[5].width < single[6].width)
rear.contact = false
pedal(1, 0)
rear.contact = true
pedal(4, 0)
assert(#single == 6, "A lifted rear wheel carried old water past its landing")

local _, motor, ride = route(-108, 60, 0, 15)
ride(2, 1)
ride(4, 0)
assert(#motor == 4 and motor[1].width > 2 * single[1].width)
local car, grounded, roll = route(-108, 60, 0)
local left, right = {contact = false, load = 1700}, {contact = true, load = 3200}
car.suspension = {pitch = 0, roll = 0, y = 0, laden = 1000, wheels = {{}, left, {}, right}}
car.spin = 7
roll(4, 0)
assert(#grounded == 4 and grounded[1].x > car.x)
left.contact = true
roll(2, 0)
assert(#grounded == 7 and grounded[6].strength < grounded[7].strength)
