package.path = "./?.lua;./?/init.lua;" .. package.path

local Objects = require("engine.world.objects")
local World = require("engine.world")
local Seats = require("games.linden.seats")
local Doors = require("games.linden.doors")
local build = require("games.linden.placements.friseur")
local radius = 0.32

local function close(a, b)
    return math.abs(a - b) < 0.0001
end

-- Flat terrain above sea level, with the entrance exactly on a cell boundary.
local function sandbox(objects)
    return World.new({
        size = objects.size, extent = 5, objects = objects, clearance = 2.08,
        terrain = {height = objects.height, blocked = function() return false end},
        generate = function(cell)
            cell.seats = {}
            objects:populate(cell)
        end,
    })
end

local function visit(world, group)
    local function point(x, z, y)
        return {x = group.x + x * group.c + z * group.s, y = world:height(0, 0) + (y or 0),
                z = group.z - x * group.s + z * group.c, yaw = group.yaw, state = {floor = 0}}
    end

    local function blocked(x, z)
        local p = point(x, z)
        return world:blocked(p.x, p.z, radius)
    end

    local function walk(path)
        local p = point(unpack(path[1]))
        assert(not world:blocked(p.x, p.z, radius))
        for i = 2, #path do
            local to = point(unpack(path[i]))
            world:move(p, to.x - p.x, to.z - p.z, radius)
            assert(close(p.x, to.x) and close(p.z, to.z), "Blocked approach to " .. table.concat(path[i], ", "))
        end
        return p
    end

    -- Test the same reach, sightline, occupancy and standing point as the seat interaction.
    local function sit(x, z, yaw, path)
        local p, target = walk(path), point(x, z)
        local startX, startZ = p.x, p.z
        assert(not world:nearDoor(p, 2.5), "Door masks seat")
        local seat = assert(Seats.nearest(world, p, {}), "No accessible seat")
        Seats.sit(p, seat)
        assert(close(p.x, target.x) and close(p.z, target.z))
        assert(close(math.cos(p.yaw - group.yaw - math.rad(yaw)), -1), "Wrong seat orientation")
        assert(Seats.nearest(world, {x = startX, z = startZ}, {p}) ~= seat)
        Seats.stand(p)
        assert(p.x == startX and p.z == startZ and not world:blocked(p.x, p.z, radius))
    end

    local function room(side, inside)
        local x = 3.72 * side
        local p = walk({{0, -8.65}, {x, -8.65}})
        local door = assert(world:nearDoor(p, 2.5))
        local a, b = point(x, -8.65, 1.55), point(x, -10.31, 1.55)
        local function toggle(player)
            assert(door == world:nearDoor(player, 2.5))
            assert(Doors.toggle(world, player, {player}, door, radius))
            Doors.step(world, {player}, 1, radius)
        end
        assert(blocked(x, -9.48) and world:trace(a, b) < 1)
        toggle(p)
        assert(not blocked(x, -9.48) and blocked(-x, -9.48) and world:trace(a, b) == 1)
        assert(not Doors.toggle(world, p, {p, point(x, -9.48)}, door, radius))
        local visitor = walk({{x, -8.65}, {x, -10.31}})
        toggle(visitor)
        assert(blocked(x, -9.48) and world:trace(a, b) < 1)
        inside()
        toggle(visitor)
        walk({{x, -10.31}, {x, -8.65}})
        toggle(p)
    end

    walk({{0, 2}, {0, -12.21}, {0, 2}})
    for _, s in ipairs({-1, 1}) do
        walk({{s * 0.76, 2}, {s * 0.76, -9.53}, {s * 0.76, 2}})
        assert(not blocked(s * 0.879, -0.5) and blocked(s * 0.881, -0.5))
        assert(blocked(3.2 * s, -0.47) and blocked(6.84 * s, -6.5))
        assert(world:trace(point(3.2 * s, 1, 1.6), point(3.2 * s, -1, 1.6)) == 1)
        for _, z in ipairs({-4.5, -6.45, -8.4}) do
            assert(blocked(s * 4.8, z) and blocked(s * 6.35, z))
            sit(s * 4.86, z, 90 * s, {{0, z}, {s * 3.84, z}})
        end
        walk({{s * 3.86, -3.48}, {s * 3.86, -8.65}})
        for _, z in ipairs({-5.475, -7.425}) do
            walk({{0, -6.45}, {s * 3.86, -6.45}, {s * 3.86, z}, {s * 5.57, z}})
        end
        sit(s * 1.16, -10.5, 0, {{0, -9.61}, {s * 1.16, -9.61}})
    end
    for _, z in ipairs({-1.371, -2.161, -2.951}) do
        sit(-6.05, z, 90, {{0, -3.48}, {-5.26, -3.48}, {-5.26, z}})
    end
    assert(blocked(3.74, -2.39) and blocked(0, -12.85))
    walk({{0, -1.32}, {3.42, -1.32}, {3.42, -1.51}})
    walk({{0, -3.46}, {3.74, -3.46}})
    assert(world:trace(point(0, 1, 2.64), point(0, -1, 2.64)) == 1)
    assert(world:trace(point(0, 1, 2.72), point(0, -1, 2.72)) < 1)
    room(-1, function()
        sit(-5.797, -10.322, 90, {{-3.72, -10.31}, {-3.72, -11.18}, {-5.54, -11.18}})
    end)
    room(1, function()
        sit(5.923, -12.143, 0, {{3.72, -10.31}, {3.72, -11.29}, {5.923, -11.29}})
    end)
end

local function height() return 3.25 end

local function place(objects, origin)
    local lamps, first = {}, #objects.all + 1
    local lights = build(objects, origin)
    for i = first, #objects.all do
        local item = objects.all[i]
        assert(#item.shape.levels == 3 and not item.shape.blocks)
        if item.shape.id == "friseur_leuchte" then lamps[#lamps + 1] = item end
        if origin.yaw == 0 then
            local box = Objects.volume(item, item.shape.bounds)
            assert(math.abs(box.x - origin.x) + box.rx <= 7.0001, item.shape.id)
            assert(box.z + box.rz <= origin.z + 0.0001 and box.z - box.rz >= origin.z - 13.0001, item.shape.id)
        end
    end
    assert(#lamps == 8)
    local count = 0
    lights({light = function(_, x, y, z, range, colour, power)
        count = count + 1
        local lamp = lamps[count]
        assert(close(x, lamp.x) and close(z, lamp.z) and close(y, height() + (origin.lift or 0) + 2.545))
        assert(range > 0 and colour and power > 0)
    end})
    assert(count == #lamps)
    return objects:group(origin)
end

for yaw = 0, 359 do
    local objects = Objects.new(48, height)
    objects:define("friseur_stuhl", {})
    local first = place(objects, {x = 24, z = 24, yaw = yaw})
    if yaw == 37 then
        local count = #objects.all
        local second = place(objects, {x = -46, z = -64, yaw = -90, lift = 0.009})
        assert(#objects.all == count * 2 and #objects.slidingDoors == 4)
        for i = 1, count do assert(objects.all[i].shape == objects.all[i + count].shape) end
        visit(sandbox(objects), second)
    end
    visit(sandbox(objects), first)
end
print("PASS Küstenschnitt · 360 Drehwinkel, zwei Standorte, 13 Sitze, 2 Schiebetüren, 8 Lichtquellen")
