local Aero = require("games.linden.vehicles.custom.aero")
local Flames = require("games.linden.vehicles.custom.flames")
local Mounts = require("games.linden.vehicles.custom.mounts")
local Parts = require("games.linden.vehicles.tuning.parts")
local Range = require("tests.driving_range")
local Tuning = require("games.linden.vehicles.tuning")
local factorywing = require("games.linden.vehicles.custom.factorywing")
local Underglow = require("games.linden.vehicles.custom.underglow")
local models = require("games.linden.vehicles.catalog")
local Names = require("games.linden.vehicles.workshop.names")

local function triangles(build, ...)
    local g = Geometry.new()
    build(g, ...)
    return g:triangles()
end

-- Every visible part has a shape on every car that takes it, and few triangles from afar.
local seen = 0
for kind, spec in ipairs(models) do
    for _, key in ipairs({"spoiler", "kit", "exhaust"}) do
        for choice = 1, #Parts[key] - 1 do
            if Tuning.takes(spec, key) and Mounts[kind] then
                local car = Range.car(kind, 0, {[key] = choice})
                local near = triangles(Aero.build, spec, kind, 0, car.fit, 0x224466)
                local far = triangles(Aero.build, spec, kind, 2, car.fit, 0x224466)
                assert(near > 0 and near < 2500 and far <= near and far < 120, models[kind].name .. " " .. key .. " " .. choice)
                seen = seen + 1
            end
        end
    end
    assert(triangles(Aero.build, spec, kind, 0, Range.car(kind).fit, 0x224466) == 0, "A factory car wears parts")
    assert((Mounts[kind] ~= nil) == Tuning.takes(spec, "spoiler"), spec.name)
end
assert(seen > 80)

-- A wing from the factory gives way to any spoiler of the workshop, and only some cars have one.
local winged = 0
for kind, spec in ipairs(models) do
    local function wing(level, spoiler) return triangles(factorywing, spec, level, Range.car(kind, 0, {spoiler = spoiler}).fit) end
    if spec.coach and spec.coach.wing then
        assert(wing(0, 0) < 2500 and wing(2, 0) > 0 and wing(2, 0) < 120, spec.name)
        for choice = 1, #Parts.spoiler - 1 do assert(wing(0, choice) == 0, spec.name .. " wears two wings") end
        assert(Names.choice("spoiler", 0, spec) == "Serie" and Names.choice("spoiler", 1, spec) == Parts.spoiler[2].name)
        winged = winged + 1
    else assert(wing(0, 0) == 0 and Names.choice("spoiler", 0, spec) == "Ohne", spec.name) end
end
assert(winged > 0)

-- The light below the car: off, steady, breathing and running, from four lamps hidden under the floor.
local lamps
local renderer = {movingLight = function(_, x, y, z, radius, color, power) lamps[#lamps + 1] = {x, y, z, color, power} end}
for pulse = 0, 3 do
    local car = Range.car(16, 0, {pulse = pulse, glow = 7})
    assert(not Underglow.lit(car), "A parked car keeps its light on")
    car.driver = 1
    assert(Underglow.lit(car) == (pulse > 0))
    if pulse > 0 then
        lamps = {}
        Underglow.light(renderer, car, 0.3, 9)
        assert(#lamps == 4)
        for _, lamp in ipairs(lamps) do
            assert(lamp[2] < 0.3 and lamp[4] == Parts.glow[8].color and lamp[5] > 0 and lamp[5] <= 9)
            assert(math.abs(lamp[1]) < car.spec.halfWidth - 0.1 and math.abs(lamp[3]) < car.spec.halfLength - 0.1)
        end
    end
end

-- Nitrous oxide burns blue, a loud exhaust spits once when it shifts up at high revs, a silent one never does.
for exhaust = 0, 3 do
    local car = Range.car(2, 20, {exhaust = exhaust})
    car.gear, car.rpm = 2, 6400
    Flames.watch(car)
    assert(not Flames.lit(car, clock.now()))
    car.gear, car.rpm = 3, 4300
    Flames.watch(car)
    local name = Flames.lit(car, clock.now())
    assert((name == "spit") == (exhaust > 0) and not Flames.lit(car, clock.now() + 1))
    car.burning = true
    assert(Flames.lit(car, clock.now()) == "nitro")
    assert(triangles(Flames.build, 2, car.fit, "nitro", 0) > 0)
end
print("PASS tuning_parts | " .. seen .. " shapes, light below the car and flames")
