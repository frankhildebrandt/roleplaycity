-- Steps and wheels leave marks where the gait puts them, on the right ground and never more than the buffer holds.
local Marks = require("games.linden.scenery.marks")
local Kinds = require("games.linden.scenery.marks.kinds")
local Terrain = require("games.linden.island.terrain")
local models = require("games.linden.vehicles.catalog")
local pi = math.pi

local made = {}
local renderer = {mark = function(_, mark) made[#made + 1] = mark end}
local world = {environment = {weather = {0, 0, 0, 0, 0}}, height = function(_, x, z) return Terrain.height(x, z) end,
               grid = {at = function() end}}

local function foot(sign)
    return {planted = false, sign = sign, front = 0.12, sole = {tip = 0.08, heel = 0.06},
            at = {x = 0.09 * sign, y = 0, z = 0, yaw = 0, tilt = 0}}
end

local function figure(x, z, yaw)
    local y = Terrain.height(x, z)
    local actor = {x = x, z = z, yaw = yaw, speed = 1.5, state = {}}
    local root = {x = x, z = z, yaw = yaw, cos = math.cos(yaw), sin = math.sin(yaw), ground = y, scale = 1}
    local motion = {leap = {height = 0}, gait = {feet = {foot(-1), foot(1)}, root = root}, height = 1.8}
    return actor, {motion = motion, look = {}}
end

local function strike(marks, actor, avatar, side, time)
    local eye, feet = {x = actor.x, z = actor.z}, avatar.motion.gait.feet
    for _, down in ipairs({false, true, true}) do
        feet[side].planted = down
        marks:update(renderer, world, {actor}, {avatar}, eye, time or 0)
    end
end

local function last(count)
    assert(#made == count, "Expected " .. count .. " marks but got " .. #made)
    return made[count]
end

-- The beach at the bathing place. Left and right lie beside the path, the toes ahead of the ankle.
local marks = Marks.new()
local actor, avatar = figure(3285, -2070, 0)
marks:update(renderer, world, {actor}, {avatar}, actor, 0)
strike(marks, actor, avatar, 1)
local left = last(1)
strike(marks, actor, avatar, 2)
local right = last(2)
assert(left.matter == Kinds.matter.dent and left.shape == Kinds.shape.sole)
assert(math.abs(left.x - (3285 - 0.09)) < 1e-6 and math.abs(right.x - (3285 + 0.09)) < 1e-6)
assert(left.width < 0 and right.width > 0 and math.abs(left.length - 0.26) < 1e-6)
assert(math.abs(left.z - (-2070 - 0.07)) < 1e-6, "The print has to lie below the whole sole")
assert(left.exposure == 0 and left.above > 1.2, "No wave reaches the upper beach")

made = {}
actor, avatar = figure(3300, -2180, 0)
marks = Marks.new()
marks:update(renderer, world, {actor}, {avatar}, actor, 0)
strike(marks, actor, avatar, 1)
local shore = last(1)
assert(shore.exposure > 0 and shore.above > 0 and shore.above < 1.2, "The surf has to know the beach")

-- Turned by a quarter, the same foot points west.
actor, avatar = figure(3285, -2070, pi / 2)
marks = Marks.new()
marks:update(renderer, world, {actor}, {avatar}, actor, 0)
strike(marks, actor, avatar, 1)
local west = last(2)
assert(math.abs(west.x - (3285 - 0.07)) < 1e-6 and math.abs(west.z - (-2070 + 0.09)) < 1e-6)

-- Dry soles leave nothing on slabs. Wet ones leave a trail that ends.
actor, avatar = figure(-5, -52, 0)
marks = Marks.new()
marks:update(renderer, world, {actor}, {avatar}, actor, 0)
strike(marks, actor, avatar, 1)
last(2)
actor.wetness = {amount = 1}
avatar.look = {shoes = 4, shoeCut = 1}
strike(marks, actor, avatar, 1)
local wet = last(3)
assert(wet.matter == Kinds.matter.wet and wet.shape == Kinds.shape.foot and wet.open == 1 and wet.strength == 1)
actor.wetness = nil
for _ = 1, 40 do strike(marks, actor, avatar, 1) end
assert(#made > 12 and #made < 25, "Wet soles have to dry")
assert(made[#made].strength < 0.2)

-- Only the left shoe steps in earth at the verge. Its first print on stone is the strongest.
made, marks = {}, Marks.new()
actor, avatar = figure(-658.5, 800, 0)
world.environment.weather[4] = 0.35
strike(marks, actor, avatar, 1)
assert(last(1).matter == Kinds.matter.dent)
local root = avatar.motion.gait.root
actor.x, root.x, root.ground = -657.2, -657.2, Terrain.height(-657.2, 800)
world.environment.weather[4] = 0
strike(marks, actor, avatar, 2)
last(1)
for i = 1, 10 do strike(marks, actor, avatar, 1, i) end
assert(#made > 2 and #made < 7 and made[2].matter == Kinds.matter.dirt)
assert(made[2].strength > made[3].strength and made[2].life > made[3].life)

-- A wet pavement supplies water to just one foot. The other steps into fresh snow.
made, marks = {}, Marks.new()
actor, avatar = figure(-5, -52, 0)
world.environment.weather[4] = 1
strike(marks, actor, avatar, 1)
world.environment.weather[4] = 0
strike(marks, actor, avatar, 2)
last(0)
strike(marks, actor, avatar, 1)
assert(last(1).matter == Kinds.matter.wet)
world.environment.snow = 1
strike(marks, actor, avatar, 2)
assert(last(2).matter == Kinds.matter.dent and made[2].life == 240)
world.environment.snow = nil
strike(marks, actor, avatar, 2)
assert(last(3).matter == Kinds.matter.wet and made[3].strength < made[1].strength)

-- Wet clothing does not refill the soles forever. Neither a pause nor a teleport carries a fresh print across.
made, marks = {}, Marks.new()
actor, avatar = figure(-5, -52, 0)
actor.wetness = {amount = 1}
for i = 1, 20 do strike(marks, actor, avatar, 1, i) end
local steps = #made
assert(steps >= 5 and steps <= 9)
strike(marks, actor, avatar, 2, 40)
last(steps)
world.environment.weather[4] = 1
strike(marks, actor, avatar, 1, 41)
world.environment.weather[4] = 0
actor.x, avatar.motion.gait.root.x = -15, -15
strike(marks, actor, avatar, 1, 42)
last(steps)
print(("marks | soaked sole %d steps, strength %.3f -> %.3f"):format(steps, made[1].strength, made[steps].strength))

-- Nobody leaves a print in the air, in a seat or while swimming.
made = {}
marks = Marks.new()
actor, avatar = figure(3285, -2070, 0)
for _, state in ipairs({{car = 1}, {sitting = true}, {depth = 1}}) do
    actor.state = state
    strike(marks, actor, avatar, 1)
end
actor.state, avatar.motion.leap.height = {}, 0.2
strike(marks, actor, avatar, 1)
last(0)

-- A car rolls without marks on asphalt and leaves rubber when it brakes hard. On sand its tyres sink in.
local function drive(x, z, brake)
    made = {}
    marks = Marks.new()
    local car = {id = 1, x = x, z = z, y = 0, yaw = 0, speed = 14, steer = 0, wheel = 0, spec = models[1], suspension = nil}
    world.vehicles = {list = {car}, world = world}
    for i = 1, 60 do
        car.speed = math.max(0.1, car.speed - (brake and 9 / 60 or 0))
        car.z = car.z - car.speed / 60
        car.y = Terrain.height(car.x, car.z)
        marks:update(renderer, world, {}, {}, car, i / 60)
    end
    return made
end
assert(#drive(-108, 60, false) == 0, "Rolling leaves rubber")
local skid = drive(-108, 60, true)
assert(#skid > 10 and skid[1].matter == Kinds.matter.rubber and skid[1].shape == Kinds.shape.tyre)
for i = 3, #skid do
    local before, here = skid[i - 2], skid[i]
    assert(math.abs((before.z - here.z) - (before.length + here.length) / 2) < 0.001, "The track has gaps")
end
local sand = drive(3285, -2070, false)
assert(#sand > 10 and sand[1].matter == Kinds.matter.dent)
world.vehicles = nil
require("tests.marks_tyres")

-- Even 128 walkers stay within the buffer for as long as their prints last nearby.
made = {}
marks = Marks.new()
local actors, avatars = {}, {}
for id = 1, 128 do actors[id], avatars[id] = figure(3280 + id % 16 / 2, -2070 + math.floor(id / 16), 0) end
for step = 1, 8 do
    for id = 1, 128 do
        for side, one in ipairs(avatars[id].motion.gait.feet) do one.planted = (step + side) % 2 == 0 end
    end
    marks:update(renderer, world, actors, avatars, {x = 3284, z = -2066}, step / 2)
end
assert(#made == 7 * 128, "Every step leaves one mark, not " .. #made)
