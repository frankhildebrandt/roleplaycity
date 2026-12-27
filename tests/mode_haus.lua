package.path = "./?.lua;./?/init.lua;" .. package.path

local Objects = require("engine.world.objects")
local World = require("engine.world")
local Doors = require("games.linden.doors")
local Seats = require("games.linden.seats")
local assemble = require("games.linden.placements.mode.haus")
local cabins = require("games.linden.placements.mode.haus.kabinen")
local styles = {"fundstueck", "wind", "seide", "havn"}
local radius = 0.32

local function close(a, b)
    return math.abs(a - b) < 0.0001
end

local function sandbox(objects, floor)
    return World.new({
        size = objects.size, extent = 4, clearance = 2.08, objects = objects,
        terrain = {height = function() return floor end, blocked = function() return false end},
        generate = function(cell)
            cell.seats = {}
            objects:populate(cell)
        end,
    })
end

local function visit(objects, origin, style)
    local site = objects:group(origin)
    local floor = (origin.y or objects.height(origin.x, origin.z)) + (origin.lift or 0)
    local world = sandbox(objects, floor)
    local first = #objects.all + 1
    local lights = assemble(objects, origin, style)
    local shell = objects.all[first]
    assert(shell.shape.id == "mode_haus_" .. styles[style] and close(shell.y, floor))
    assert(close(shell.shape.bounds.w, 20) and close(shell.shape.bounds.d, 18))
    assert(#shell.shape.levels == 3 and not shell.shape.blocks)

    local function point(x, z, y)
        return {x = site.x + x * site.c + z * site.s, y = floor + (y or 1.6),
                z = site.z - x * site.s + z * site.c, state = {floor = 0}}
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
            assert(close(p.x, to.x) and close(p.z, to.z),
                   styles[style] .. " yaw " .. origin.yaw .. " blocked at " .. table.concat(path[i], ", "))
        end
        return p
    end

    local function sit(player, x, z)
        local seat = assert(Seats.nearest(world, player, {player}), "Missing seat")
        local target = point(x, z)
        assert(close(seat.x, target.x) and close(seat.z, target.z))
        Seats.sit(player, seat)
        assert(Seats.nearest(world, target, {player}) ~= seat)
        Seats.stand(player)
        assert(not world:blocked(player.x, player.z, radius))
    end

    local function toggle(player, door)
        assert(world:nearDoor(player, 2.5) == door)
        assert(Doors.toggle(world, player, {player}, door, radius))
        Doors.step(world, {player}, 0.8, radius)
    end

    -- Test both directions, privacy, the open pocket and another player in the threshold.
    local function room(x, inside)
        local a = walk({{0, 3}, {0, -11.42}, {x, -11.42}, {x, -11.84}})
        local b = point(x, -13.46)
        local door = assert(world:nearDoor(a, 2.5))
        assert(door.object.shape.id == "mode_haus_tuer_" .. styles[style])
        assert(blocked(x, -12.64) and world:trace(a, b) < 1)
        toggle(a, door)
        assert(not blocked(x, -12.64) and world:trace(a, b) == 1)
        assert(world:trace(point(x, -11.84, 2.08), point(x, -13.46, 2.08)) == 1)
        assert(world:trace(point(x, -11.84, 2.56), point(x, -13.46, 2.56)) < 1)
        assert(not Doors.toggle(world, a, {a, point(x, -12.64)}, door, radius))
        assert(not blocked(x - 0.27, -12.64) and not blocked(x + 0.27, -12.64))
        for _, u in ipairs({x - 0.15, x, x + 0.15}) do walk({{u, -11.84}, {u, -13.46}}) end
        toggle(b, door)
        assert(blocked(x, -12.64) and world:trace(a, b) < 1)
        inside(x)
        toggle(b, door)
        walk({{x, -13.46}, {x, -11.84}})
        toggle(a, door)
    end

    -- World:move resolves each axis separately. Check the last centimetre at rest.
    assert(not blocked(-1.17, -0.3) and not blocked(1.17, -0.3))
    for _, x in ipairs({-1.05, 0, 1.05}) do walk({{x, 3}, {x, -11.42}}) end
    for _, z in ipairs({-0.97, -6, -10.52, -11.98}) do walk({{-9.26, z}, {9.26, z}}) end
    for _, side in ipairs({-1, 1}) do
        local x = side * 5.5
        assert(blocked(x, -0.3) and blocked(side * 1.67, -0.3) and blocked(side * 9.86, -9))
        assert(world:trace(point(x, 2), point(x, -1.05)) == 1)
        assert(world:trace(point(x, 2, 0.15), point(x, -1.05, 0.15)) < 1)
        room(side * 8.25, function(wc)
            assert(blocked(wc - 0.59, -17.32) and blocked(wc + 1.12, -14.47))
            local p = walk({{wc, -13.46}, {wc, -14.47}, {wc + 0.34, -14.47}, {wc - 0.59, -16.23}})
            sit(p, wc - 0.59, -17.204)
        end)
    end
    assert(blocked(0, -17.87) and world:trace(point(0, 2, 3), point(0, -2, 3)) < 1)
    assert(world:trace(point(-2.25, -15.25), point(0.75, -15.25)) < 1)
    for _, cabin in ipairs(cabins) do
        room(cabin.x, function(x)
            local p = walk({{x, -13.46}, {x, cabin.z}})
            assert(not world:nearDoor(p, 2.5) and not Seats.nearest(world, p, {p}))
            sit(walk({{x, cabin.z}, {x, -16.94}}), x - 1.075, -16.94)
        end)
    end
    room(4.5, function(x)
        assert(blocked(4.86, -15.36))
        sit(walk({{x, -13.46}, {x, -14.27}}), 5.34, -14.3425)
        sit(walk({{x, -13.46}, {3.27, -14}, {3.27, -16.38}, {4, -16.38}}), 4.86, -16.2675)
    end)

    local count, p = 0, point(cabins[1].x, cabins[1].z)
    local renderer = {}
    function renderer:light(x, y, z, range, colour, power)
        count = count + 1
        if count == 1 then assert(close(x, p.x) and close(z, p.z) and close(y, floor + 2.92)) end
        assert(range > 0 and colour > 0 and power > 0)
    end
    lights(renderer, nil, p)
    assert(count == 8)
    lights(renderer, nil, point(0, 68))
    assert(count == 8)
end

-- Include the island's street furniture, automatic entrance and furnished sales floor.
local function approach(layout, target)
    local world = World.new(layout)
    local site = layout.objects:group(target.origin)
    local player = {id = 1, x = target.x, z = target.z, state = {floor = 0}}
    local function walk(x, z)
        local u, v = site.x + site.c*x + site.s*z, site.z - site.s*x + site.c*z
        world:move(player, u - player.x, v - player.z, radius)
        assert(close(player.x, u) and close(player.z, v), "Blocked aisle at " .. target.id)
    end
    Doors.step(world, {}, 0, radius)
    assert(world:blocked(site.x, site.z, radius))
    walk(0, 1.05)
    player.move = {x = -site.s, z = -site.c}
    Doors.step(world, {player}, 0.4, radius)
    walk(0, -11.5)
    player.move = nil
    Doors.step(world, {player}, 2.6, radius)
    assert(world:blocked(site.x, site.z, radius))
    walk(-9.17, -11.5)
    walk(9.17, -11.5)
    walk(0, -11.5)
    walk(0, -1.05)
    player.move = {x = site.s, z = site.c}
    Doors.step(world, {player}, 0.4, radius)
    walk(0, target.distance)
end

local function slope(x, z)
    return 3.6 + 0.016*x - 0.012*z
end

-- Cross cell boundaries and reuse one library for two independent establishments.
local layout = require("games.linden.layout")
local targets = require("games.linden.island.atlas").targets
for style, name in ipairs(styles) do
    approach(layout, targets[name])
    for yaw = 0, 359 do
        local objects = Objects.new(48, slope)
        visit(objects, {x = 24, z = 24, yaw = yaw}, style)
        if yaw == 37 then
            local count = #objects.all
            visit(objects, {x = -46, z = -64, yaw = -90, y = 8, lift = 0.25}, style)
            assert(#objects.all == 2 * count and #objects.slidingDoors == 12)
            for i = 1, count do assert(objects.all[i].shape == objects.all[i + count].shape) end
            for i = 1, 6 do assert(objects.slidingDoors[i].id ~= objects.slidingDoors[i + 6].id) end
        end
    end
end
print("PASS Mode · Vier Häuser, 360 Drehwinkel, sechs Schiebetüren, drei Anproben und sieben Sitzplätze je Haus")
