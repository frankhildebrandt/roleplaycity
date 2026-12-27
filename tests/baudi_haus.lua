package.path = "./?.lua;./?/init.lua;" .. package.path

local Objects = require("engine.world.objects")
local World = require("engine.world")
local Entrances = require("games.linden.placements.haustueren")
local Doors = require("games.linden.doors")
local Motion = require("games.linden.doors.motion")
local Seats = require("games.linden.seats")
local Placement = require("games.linden.workshop.placement")
local assemble = require("games.linden.placements.baudi.haus")
local radius = 0.32

local function near(a, b)
    return math.abs(a - b) < 0.0001
end

-- A flat test plot away from the island roads, with the entrance on a cell boundary.
local function sandbox(yaw)
    local objects = Objects.new(48, function() return 0 end)
    objects.venues = {}
    objects:define("polizei_drehstuhl", {})
    local site, lights = assemble(objects, {x = 3384, z = 3384, yaw = yaw})
    if yaw == 37 then
        local n = #objects.all
        assemble(objects, {x = 3250, z = 3500, yaw = -90})
        assert(#objects.all == 2 * n and #objects.slidingDoors == 6)
        for i = 1, n do assert(objects.all[i].shape == objects.all[i + n].shape) end
    end
    Entrances.register(objects)
    local world = World.new({
        objects = objects, size = 48, extent = 85, clearance = 2.08,
        terrain = {height = objects.height, blocked = function() return false end},
        generate = function(cell)
            cell.seats = {}
            objects:populate(cell)
        end,
    })
    Doors.step(world, {}, 1, radius)
    return world, site, lights
end

-- Every seat can be approached, reserved, and vacated without moving the test player into furniture.
local function sit(world, expected)
    local players = {}
    for _, item in ipairs(world.objects.all) do
        for _, seat in ipairs(item.shape.seats or {}) do
            local x = item.x + item.c * (seat.x or 0) + item.s * seat.z
            local z = item.z - item.s * (seat.x or 0) + item.c * seat.z
            local chair = item.shape.id == "polizei_drehstuhl" or item.shape.id == "polizei_stuhl"
            local offset = chair and -1.02 or 0.968
            local a, b = x + item.s * offset, z + item.c * offset
            local player = {x = a, z = b, yaw = 0, state = {}}
            assert(not world:blocked(a, b, radius), "Approach blocked at " .. item.shape.id)
            local target = assert(Seats.nearest(world, player, players), item.shape.id)
            assert(near(target.x, x) and near(target.z, z))
            Seats.sit(player, target)
            assert(near(math.cos(player.yaw - item.yaw), -1))
            players[#players + 1] = player
        end
    end
    assert(#players == expected)
    for _, player in ipairs(players) do assert(not Seats.nearest(world, player.standing, players)) end
    for _, player in ipairs(players) do
        local from = player.standing
        Seats.stand(player)
        assert(not player.state.sitting and player.x == from.x and player.z == from.z)
    end
end

-- Check the whole reserved rectangle against the unrotated plot, including the player's radius.
local function clearances(world, site)
    for _, item in ipairs(world.objects.all) do
        local bounds = Objects.volume(item, item.shape.bounds)
        assert(bounds.z + bounds.rz <= site.z + 2, "Overhang at " .. item.shape.id)
        for _, box in ipairs(item.shape.colliders) do
            local b = Objects.volume(item, box)
            if b.y < world.clearance then
                assert(math.abs(b.x - site.x) - b.rx >= 27 + radius
                    or b.z - b.rz >= site.z - 1 + radius
                    or b.z + b.rz <= site.z - 32 - radius, "Sales area obstructed by " .. item.shape.id)
            end
        end
    end
end

local function visit(yaw)
    local world, site, lights = sandbox(yaw)
    local function point(x, z, y)
        return {x = site.x + site.c*x + site.s*z, z = site.z - site.s*x + site.c*z, y = y or 1.65,
                id = 1, state = {floor = 0}}
    end

    local function walk(x, z, ...)
        local p, path = point(x, z), {...}
        assert(not world:blocked(p.x, p.z, radius))
        for i = 1, #path, 2 do
            local to = point(path[i], path[i + 1])
            world:move(p, to.x - p.x, to.z - p.z, radius)
            assert(near(p.x, to.x) and near(p.z, to.z), "Blocked at " .. path[i] .. ", " .. path[i+1])
        end
    end

    -- Sight lines one centimetre inside each jamb must pass, those just outside must stop.
    local function opening(x, z, dx, dz, width)
        for _, side in ipairs({-1, 1}) do
            for _, margin in ipairs({-0.01, 0.01}) do
                local u = side * (width/2 + margin)
                local a = point(x + dx + dz*u, z + dz - dx*u)
                local b = point(x - dx + dz*u, z - dz - dx*u)
                assert((world:trace(a, b) == 1) == (margin < 0), "Jamb at " .. x .. ", " .. z)
            end
        end
    end

    -- Exercise the server poses before, during and after a two-leaf opening from either side.
    local function entrance(x, z, dx, dz, width)
        local centre = point(x, z)
        local door = assert(world:nearDoor(centre, 1))
        assert(door.w == width and door.automatic and #door.leaves == 2)
        for _, s in ipairs({1, -1}) do
            local a, b = point(x + dx*s, z + dz*s), point(x - dx*s, z - dz*s)
            assert(world:trace(a, b) < 1 and world:blocked(centre.x, centre.z, radius))
            a.move = {x = a.z - centre.z, z = centre.x - a.x}
            Doors.step(world, {a}, 0.4, radius)
            assert(not world.open[door.id], "Walking tangentially opened the door")
            a.move = {x = centre.x - a.x, z = centre.z - a.z}
            Doors.step(world, {a}, 0.16, radius)
            assert(world.open[door.id] and near(Motion.state(world, door).phase, 0.5))
            Doors.step(world, {a}, 0.17, radius)
            assert(world:trace(a, b) == 1)
            opening(x, z, dx, dz, width)
            for _, u in ipairs({0, 0.47 - width/2, width/2 - 0.47}) do
                walk(x + dx + dz*u, z + dz - dx*u, x - dx + dz*u, z - dz - dx*u)
            end
            Doors.step(world, {centre}, 3, radius)
            assert(world.open[door.id])
            Doors.step(world, {}, 3, radius)
            assert(not world.open[door.id])
        end
    end

    local function room(x, z, side, path)
        local a, b = point(x + side*0.86, z), point(x - side*0.86, z)
        local door = assert(world:nearDoor(a, 2.5))
        assert(door == world:nearDoor(b, 2.5) and door.object.shape.id == "baudi_haus_schiebetuer")
        assert(world:trace(a, b) < 1 and Doors.toggle(world, a, {a}, door, radius))
        Doors.step(world, {a}, 0.4, radius)
        Motion.display(world, 1)
        assert(world:trace(a, b) == 1 and near((door.object.z - door.z)^2
            + (door.object.x - door.x)^2, 1.484^2))
        opening(x, z, 1, 0, 1.4)
        assert(not Doors.toggle(world, a, {a, point(x, z)}, door, radius))
        walk(15, -32, 15, z, unpack(path))
        assert(Doors.toggle(world, b, {b}, door, radius))
        Doors.step(world, {}, 1, radius)
        Motion.display(world, 2)
        assert(world:trace(a, b) < 1)
        assert(near(door.object.x, door.x) and near(door.object.z, door.z))
    end

    if yaw == 0 then clearances(world, site) end
    opening(-28, -41, 1, 0, 6)
    opening(0, -33, 0, 1, 4.8)
    entrance(0, 0, 0, 1, 5)
    entrance(28, -12, 1, 0, 4)
    room(13.5, -35.7, 1, {9.012, -35.7, 9.012, -36.8})
    room(13.5, -41.1, 1, {9.012, -41.1, 9.012, -42.2})
    room(16.5, -38.4, -1, {20, -38.4, 20, -46.2, 13, -46.2})
    for _, z in ipairs({-38.47, -41, -43.53}) do walk(-31, z, 0, z, 0, -1) end
    local truck, dock = point(-34, -41), point(0, -41)
    world:move(truck, dock.x - truck.x, dock.z - truck.z, 1.4)
    assert(near(truck.x, dock.x) and near(truck.z, dock.z))
    for _, x in ipairs({-27, -16, 0, 15, 27}) do walk(x, -1, x, -32) end
    for _, xy in ipairs({{-28, -37.9}, {-28, -44.1}, {-28, -19}, {28, -8}, {-12, -49},
                         {-23.53, -34.265}, {-21.87, -45.313}, {-14.48, -35.45},
                         {22, -49}, {8, -40}, {-2.6, -33}, {16.8, -33}, {9, -38.4}, {8.5, -0.3}}) do
        local p = point(unpack(xy))
        assert(world:blocked(p.x, p.z, radius), "Missing wall at " .. table.concat(xy, ", "))
    end
    assert(world:trace(point(-8.5, 2), point(-8.5, -1)) == 1)
    assert(world:trace(point(-8.5, 2, 0.33), point(-8.5, -1, 0.33)) < 1)
    assert(world:trace(point(0, -12, 7.5), point(0, -12, 8.02)) < 1)
    assert(world:trace(point(0, 2, 3.5), point(0, -2, 3.5)) < 1)
    assert(world:trace(point(-29, -41, 4.62), point(-27, -41, 4.62)) == 1)
    assert(world:trace(point(-29, -41, 4.64), point(-27, -41, 4.64)) < 1)
    for _, xy in ipairs({{0, 3}, {26, -8}, {-16, -28}, {0, -38}, {-23, -41}, {11, -42}, {22, -47}}) do
        local player, count = point(unpack(xy)), 0
        lights({light = function(_, x, y, z, r)
            assert(y > 3 and y < 5.3)
            if (player.x-x)^2 + (player.z-z)^2 < r*r then count = count + 1 end
        end})
        assert(count > 0, "No lamp reaches " .. table.concat(xy, ", "))
    end
    sit(world, yaw == 37 and 28 or 14)
    if yaw ~= 0 and yaw ~= 37 then return end
    for _, item in ipairs(world.objects.all) do
        assert(#item.shape.levels == 3 and not item.shape.blocks)
        local reason = Placement.check(world, item, item)
        assert(not reason, item.shape.id .. " " .. tostring(reason))
    end
end

for yaw = 0, 359 do visit(yaw) end
print("PASS Baudi · 360 Drehwinkel, Hallenfreiraum, fünf Türen, Lkw-Tor, 14 Sitzplätze und zwei Kopien")
