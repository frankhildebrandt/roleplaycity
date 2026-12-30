-- Feet, backs and wheels press plants down where they really are. Roads keep no trace, and nobody treads on plants who
-- drives, swims or lives upstairs. The list never outgrows the buffer of the renderer.
local Trodden = require("games.linden.scenery.trodden")
local Terrain = require("games.linden.island.terrain")
local Motion = require("games.linden.character.motion")
local Game = require("games.linden")
local models = require("games.linden.vehicles.catalog")
local rig = Rig.new("assets/characters/male.glb")
local world = {height = function(_, x, z) return Terrain.height(x, z) end, grid = {at = function() end}}
local meadow, street = {x = -3000, z = -605}, {x = -108, z = 60}
local frame

-- The stamps of a frame, split into those of the moment and the ones that stay.
local renderer = {tread = function(_, list)
    assert(#list % 7 == 0, "A stamp has seven numbers")
    for at = 1, #list, 7 do
        local stamp = {}
        for i, name in ipairs({"ax", "az", "bx", "bz", "radius", "strength", "life"}) do stamp[name] = list[at + i - 1] end
        table.insert(stamp.life > 0 and frame.lasting or frame.now, stamp)
    end
end}

local function update(trodden, actors, avatars, cars, eye)
    frame = {now = {}, lasting = {}}
    world.vehicles = {list = cars, world = world}
    trodden:update(renderer, world, actors, avatars, eye)
    return frame
end

local function person(place)
    local actor = Game.spawn(1, "Anne")
    actor.x, actor.z, actor.yaw, actor.speed = place.x, place.z, 0, 0
    actor.y = Terrain.height(place.x, place.z)
    local motion = Motion.new(rig:pose(), 1)
    motion:apply(actor, 0)
    return actor, {motion = motion}
end

local function strongest(stamps)
    local most = 0
    for _, stamp in ipairs(stamps) do most = math.max(most, stamp.strength) end
    return most
end

-- Someone who stands has both feet on the ground, close to where the body is.
local actor, avatar = person(meadow)
local standing = update(Trodden.new(), {actor}, {avatar}, {}, meadow).now
local flat = 0
for _, stamp in ipairs(standing) do
    if stamp.strength == 1 then
        flat = flat + 1
        assert(math.abs(stamp.ax - meadow.x) < 0.3 and math.abs(stamp.az - meadow.z) < 0.4, "A foot beside the figure")
    end
end
assert(flat == 2, "Two feet stand on the grass")

-- A walk leaves traces of single steps, on the meadow only.
local function walk(place, speed)
    local trodden, traces, feet = Trodden.new(), 0, 0
    local walker, shown = person(place)
    for i = 1, 120 do
        walker.speed, walker.distance = speed, i * speed / 60
        walker.z = place.z - walker.distance
        shown.motion:apply(walker, i / 60)
        local made = update(trodden, {walker}, {shown}, {}, walker)
        traces, feet = traces + #made.lasting, math.max(feet, strongest(made.now))
        for _, stamp in ipairs(made.lasting) do assert(stamp.life >= 10 and stamp.life <= 60) end
    end
    return traces, feet
end
local steps, pressed = walk(meadow, 1.5)
assert(steps >= 3 and steps <= 20 and pressed == 1, "Two seconds of walking leave " .. steps .. " traces")
assert(walk(street, 1.5) == 0, "A street keeps footprints in the grass")

-- Those who touch no plant leave the list empty. Distant ones cost nothing.
for key, value in pairs({car = 1, bed = 1, depth = 0.5, floor = 1}) do
    local other, look = person(meadow)
    other.state[key] = value
    assert(#update(Trodden.new(), {other}, {look}, {}, meadow).now == 0, "Someone with " .. key .. " treads on plants")
end
assert(#update(Trodden.new(), {actor}, {avatar}, {}, {x = meadow.x + 60, z = meadow.z}).now == 0)
actor.lift = 0.6
assert(strongest(update(Trodden.new(), {actor}, {avatar}, {}, meadow).now) == 0, "A jump presses the grass")
actor.lift = nil

-- The rear wheels leave two lines on the meadow and none on the street. Cycles leave a single one.
local function drive(place, kind)
    local trodden, car, widest = Trodden.new(), {id = 1, kind = kind, x = place.x, z = place.z, yaw = 0, speed = 8, steer = 0,
                                                 wheel = 0, driver = 1, spec = models[kind]}, 0
    local lines = 0
    for _ = 1, 120 do
        car.z = car.z - car.speed / 60
        car.y = Terrain.height(car.x, car.z)
        for _, stamp in ipairs(update(trodden, {}, {}, {car}, car).lasting) do
            if stamp.life > 60 then
                lines = lines + 1
                widest = math.max(widest, math.abs(stamp.ax - car.x))
            end
        end
    end
    return lines, widest
end
local cycle
for kind, spec in ipairs(models) do cycle = cycle or spec.cycle and kind end
local lines, apart = drive(meadow, 1)
assert(lines >= 24 and lines <= 32 and math.abs(apart - models[1].track) < 0.05, "Sixteen metres of two tyres")
local single, middle = drive(meadow, cycle)
assert(single >= 12 and single <= 16 and middle < 0.01, "A cycle leaves one line")
assert(drive(street, 1) == 0, "Tyres press asphalt down")

-- The renderer keeps 8192 traces. Even a full meadow of runners stays below that until the oldest have risen again.
local running = walk(meadow, 5.8)
assert(128 * running / 2 * 16 < 8192 * 2, "128 runners overflow the list with " .. running .. " traces each")
