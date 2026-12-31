local Game = require("games.linden")
local Levels = require("games.linden.levels")
local World = require("engine.world")
local Objects = require("engine.world.objects")
local Atlas = require("games.linden.island.atlas")
local motel = require("games.linden.placements.motel")
local walk = require("tests.motel_walk")
local details = require("tests.motel_details")

local function audit(objects)
    local numbers, layers, totals = {}, {}, {}
    for _, item in ipairs(objects.all) do
        local id = item.shape.id
        assert(item.shape == objects.library[id] and id:match("^motel_"))
        local lod = item.shape.levels
        assert(#lod == 3 and lod[1].triangles > lod[2].triangles and lod[2].triangles > lod[3].triangles)
        local floor = math.floor((item.y-objects.height(item.x, item.z)) / 3.84 + .001)
        totals[id] = (totals[id] or 0)+1
        local number = tonumber(id:match("^motel_nummer_(%d%d)$"))
        if number then
            assert(not numbers[number] and floor == math.floor((number-1)/10))
            numbers[number] = true
        end
        if id == "motel_kleiderschrank" or id == "motel_kochfeld" or id == "motel_zimmermodul" then
            layers[floor] = layers[floor] or {}
            layers[floor][id] = (layers[floor][id] or 0)+1
        end
    end
    for i = 1, 20 do assert(numbers[i]) end
    for floor = 0, 1 do
        local group = layers[floor]
        assert(group.motel_zimmermodul == 10 and group.motel_kleiderschrank == 10 and group.motel_kochfeld == 2)
    end
    for _, name in ipairs({"spuele", "kochfeld", "kuehlschrank", "haengeschrank", "wasserkessel"}) do
        assert(totals["motel_"..name] == 4, name)
    end
    assert(totals.motel_freitreppe == 2 and totals.motel_schluessel == 20 and totals.motel_halle == 1)
    assert(totals.motel_kleiderbuegel == 60 and totals.motel_doppelbett == 12 and totals.motel_einzelbett == 16)
    assert(totals.motel_waeschestapel == 20 and totals.motel_kuechenschild == 4)
    assert(totals.motel_dusche == 20 and totals.motel_wc == 20 and totals.motel_tuer == 20)
    for _, id in ipairs({"motel_becher", "motel_wasserkessel", "motel_kleiderbuegel",
                         "motel_waeschestapel", "motel_nummer_20"}) do
        assert(#objects.library[id].colliders == 0)
    end
end

local function barriers(world, origin)
    local function blocked(level, x, z)
        local angle = math.rad(origin.yaw or 0)
        local c, s = math.cos(angle), math.sin(angle)
        local a, b = origin.x+c*x+s*z, origin.z-s*x+c*z
        return Levels.view(world, level):blocked(a, b, Game.radius)
    end
    for _, x in ipairs({4.3125, 17.4375}) do
        for _, side in ipairs({-1, 1}) do
            for z = -1.35, 5, .25 do assert(blocked(3, x+side*1.24, z)) end
        end
        assert(blocked(0, x, -1.68) and not blocked(1, x, -1.68))
    end
    for i = 0, 260 do
        local x = -.36 + .1*i
        if x <= 3 or (x >= 5.625 and x <= 16.125) or (x >= 18.75 and x <= 21.375) then
            assert(blocked(1, x, -1.837), "Rear gallery gap")
        end
    end
    for z = -1.76, 11.31, .12 do
        assert(blocked(1, -.457, z) and blocked(1, 21.457, z), "Open edge at side gallery")
    end
    for x = .09, 2.6, .1 do
        assert(blocked(1, -3+x, 11.288) and blocked(1, 24-x, 11.288), "Open end")
    end
end

local function repeated(worldFor, seats, height)
    local objects = Objects.new(48, height)
    motel(objects, {x = -46, z = -41, yaw = 29})
    local plan = {}
    for i = 1, 20 do plan[i] = i == 17 and "koje" or "duene" end
    plan[11] = "reede"
    local second = {x = 42, z = 47, yaw = -71}
    motel(objects, second, plan)
    details(objects, second)
    local doors, stoves = {}, 0
    for _, door in ipairs(objects.motelDoors) do
        assert(not doors[door.id], "Door ID shared by different motels")
        doors[door.id] = true
    end
    for _, item in ipairs(objects.all) do
        assert(item.shape == objects.library[item.shape.id])
        if item.shape.id == "motel_kochfeld" then stoves = stoves + 1 end
    end
    assert(stoves == 5 and #objects.motelDoors == 40 and #objects.flights == 4)
    for _, flight in ipairs(objects.flights) do
        local item = flight.item
        local along = flight.landing + flight.run/2
        local rise = Levels.rise(objects, 3, item.x + along*item.s, item.z + along*item.c)
        assert(math.abs(rise - 1.92) < .001)
    end
    local world = worldFor(objects)
    seats(world, 64)
    seats(world, 60, 1)
    print("PASS two rotated courtyards, independent plans, 40 doors and 124 seats")
end

local function island()
    local world = World.new(Game.layout)
    local origin = Atlas.targets.motel.origin
    details(world.objects, origin)
    local crowd = {}
    for id = 1, Game.capacity do
        local guest = Game.spawn(id, "Jan")
        assert(Game.action(world, guest, crowd, "travel:motel"), "Motel spawn " .. id)
        assert(guest.z - origin.z > 12 and not world:blocked(guest.x, guest.z, Game.radius))
        for _, other in ipairs(crowd) do
            assert((guest.x-other.x)^2 + (guest.z-other.z)^2 >= (2*Game.radius)^2)
        end
        crowd[id] = guest
    end
    walk(world, origin, false, crowd[1])
    walk(world, origin, true, crowd[2])
    assert(not Levels.supports(world.objects, 1, origin.x+10.5, origin.z+7))
    local upper = Levels.view(world, 1)
    local a, b = Game.spawn(1, "Nora"), Game.spawn(2, "Emil")
    a.x, a.z, b.x, b.z = origin.x+11.25, origin.z-2.74, origin.x+11.25, origin.z-2.74
    b.state.floor = 1
    assert(Game.action(world, a, {a, b}, "use") and Game.action(world, b, {a, b}, "use"))
    assert(a.state.sitting and b.state.sitting and a.x == b.x and a.z == b.z)
    assert(math.abs(upper:height(b.x, b.z) - world:height(a.x, a.z) - 3.84) < .001)
    assert(Game.voice.gain(world, a, b) == 0)
    local returning = Game.spawn(3, "Emil")
    assert(Game.profile.restore(world, returning, {a}, Game.profile.encode(b), Game.radius))
    assert(returning.state.floor == 1 and returning.state.sitting and returning.x == b.x and returning.z == b.z)
    assert(Game.action(world, b, {a, b}, "use") and Game.action(world, b, {a,b}, "travel:kai"))
    assert(b.state.floor == 0)
end

return function(worldFor, seats)
    local demo = require("examples.motel.scene")()
    walk(demo, {x = -10.5, z = 0}, false)
    local function flat() return 3.75 end
    for _, yaw in ipairs({0, 37, 90, 173, -124}) do
        local objects = Objects.new(48, flat)
        local origin = {x = 22.64, z = 24.03, yaw = yaw}
        motel(objects, origin)
        audit(objects)
        details(objects, origin)
        local world = worldFor(objects)
        walk(world, origin, false)
        walk(world, origin, true)
        barriers(world, origin)
        seats(world, 32)
        seats(world, 30, 1)
    end
    repeated(worldFor, seats, flat)
    island()
    print("PASS motel desk and five individual rooms, surface contact at five angles and on the island")
    require("tests.motel_doors")()
    print("PASS 20 rooms and wardrobes, 4 kitchens, both staircases, 62 seats and 128 island arrivals")
end
