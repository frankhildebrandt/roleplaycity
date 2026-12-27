-- Run from the repository root with luajit tests/restaurant.lua.
package.path = "./?.lua;./?/init.lua"
local Game = require("games.linden")
local World = require("engine.world")
local Simulation = require("engine.simulation")
local Objects = require("engine.world.objects")
local restaurant = require("games.linden.placements.restaurant")
local rooms = require("tests.restaurant_raeume")

local function flat()
    return Objects.new(48, function() return 0 end)
end

-- Only architectural parts, furniture and large appliances may stop a player.
local function models(objects)
    local solid = {
        haus = 12, stuhl = 1, bank = 1, empfang = 1, anrichte = 1, passmodul = 1, bruecke = 1,
        rundtisch = 1, tisch = 1, tafel = 1, tuerfluegel = 1, kasten = 1, herd = 1, spuelmaschine = 1,
        arbeitstisch = 1, spuele = 1, abzug = 1, kuehlschrank = 1, bord = 1, ofen = 1,
        seitenfluegel = 4, trennwand = 3, schiebetuer = 1, polizei_drehstuhl = 1,
        polizei_schreibtisch = 1, polizei_regal = 1, polizei_wc = 1, polizei_waschbecken = 1,
    }
    local count = 0
    for id, shape in pairs(objects.library) do
        local name = id:gsub("^restaurant_", "")
        assert(#shape.colliders == (solid[name] or 0), id)
        assert(not shape.blocks and #shape.levels == 3, id)
        count = count + 1
    end
    local boxes = 0
    for _, item in ipairs(objects.all) do boxes = boxes + #item.shape.colliders end
    assert(count == 74 and #objects.all == 406 and boxes == 80)
end

local function environment(objects)
    return World.new({
        size = objects.size, extent = 6, clearance = Game.layout.clearance, objects = objects,
        generate = function(cell)
            cell.seats, cell.shops = {}, {}
            objects:populate(cell)
        end,
    })
end

local function close(a, b)
    assert(math.abs(a - b) < 0.0001, ("%g and %g differ"):format(a, b))
end

-- Check actual movement in both directions. All points below are door-local metres.
local function walk(world, point)
    local p = point(0, 3)
    local function go(x, z)
        local q = point(x, z)
        world:move(p, q.x - p.x, q.z - p.z, Game.radius)
        close(p.x, q.x)
        close(p.z, q.z)
    end
    go(0, -8.97)
    go(-4.05, -8.97)
    go(-4.05, -11.54)
    go(5.45, -11.54)
    go(5.45, -15.25)
    go(5.45, -11.54)
    go(4.05, -11.54)
    go(4.05, -8.97)
    go(0, -8.97)
    go(0, 3)
end

-- Two 64 cm players can pass each other without leaving the service route.
local function passing(world, point)
    local function lane(x, z, tx, tz)
        local p, target = point(x, z), point(tx, tz)
        world:move(p, target.x - p.x, target.z - p.z, Game.radius)
        close(p.x, target.x)
        close(p.z, target.z)
    end
    for _, offset in ipairs({-0.42, 0.42}) do
        lane(offset, 3, offset, -9)
        lane(5.45 + offset, -11.5, 5.45 + offset, -15.25)
        lane(-4.05, -11.55 + offset, 4.05, -11.55 + offset)
        for _, side in ipairs({-1, 1}) do
            local x = 4.05 * side + offset
            lane(x, -8.97, x, -11.5)
        end
    end
end

local function openings(world, point)
    local function trace(x, z1, z2, y)
        local a, b = point(x, z1), point(x, z2)
        a.y, b.y = y, y
        return world:trace(a, b)
    end
    assert(trace(0, 3, -9, 1.65) == 1 and trace(0, 1, -1, 2.81) < 1)
    assert(trace(5.45, -15, -12, 1.8) == 1 and trace(5.45, -15, -12, 2.7) < 1)
    assert(trace(0, -9, -11, 1.5) == 1 and trace(0, -9, -11, 1) < 1)
    for _, offset in ipairs({{4, 0}, {-7.6, -2}, {7.6, -4}, {1, -13.6}, {0, -10.14},
                             {1.8, -13}, {-2.52, -2.04}, {2.24, -5.14}, {1.216, 0.85}}) do
        local p = point(unpack(offset))
        assert(world:blocked(p.x, p.z, Game.radius))
    end
end

-- Flood only the inside from the main entrance, without shortcuts around exterior walls.
local function approaches(world, point)
    local queue, visited, spots = {}, {}, {}
    local function visit(i, j)
        if math.abs(i) > 46 or j < 3 or j > 84 then return end
        local key = i + j * 128
        if visited[key] then return end
        visited[key] = true
        local p = point(i * 0.15625, -j * 0.15625)
        if world:blocked(p.x, p.z, Game.radius) then return end
        queue[#queue + 1] = {i, j}
        p.state = {}
        local verb, seat = Game.interaction(world, p, {})
        if verb == "sit" then spots[seat] = p end
    end
    visit(0, 3)
    local n = 1
    while n <= #queue do
        local i, j = unpack(queue[n])
        n = n + 1
        visit(i - 1, j)
        visit(i + 1, j)
        visit(i, j - 1)
        visit(i, j + 1)
    end
    return spots
end

local function seating(world, point)
    local spots = approaches(world, point)
    local guests = {}
    for seat, spot in pairs(spots) do
        local p = Game.spawn(#guests + 1, "Gast")
        p.x, p.z = spot.x, spot.z
        local start = p.yaw
        assert(Game.action(world, p, {}, "use") and p.state.sitting)
        close(p.x, seat.x)
        close(p.z, seat.z)
        close(p.yaw, seat.yaw)
        local _, nextSeat = Game.interaction(world, spot, {p})
        assert(nextSeat ~= seat, "Occupied seat offered twice")
        assert(Game.action(world, p, {}, "use") and not p.state.sitting)
        close(p.x, spot.x)
        close(p.z, spot.z)
        close(p.yaw, start)
        assert(not world:blocked(p.x, p.z, Game.radius))
        assert(Game.action(world, p, guests, "use"))
        guests[#guests + 1] = p
    end
    assert(#guests == 18, ("Only %d reachable seats"):format(#guests))
    for _, a in ipairs(guests) do
        local facing
        for _, b in ipairs(guests) do
            local dx, dz = b.x - a.x, b.z - a.z
            local forward = -dx * math.sin(a.yaw) - dz * math.cos(a.yaw)
            local across = dx * math.cos(a.yaw) - dz * math.sin(a.yaw)
            if forward > 1.6 and forward < 2 and math.abs(across) < 0.02 then
                assert(math.cos(a.yaw - b.yaw) < -0.999)
                assert(Game.voice.gain(world, a, b) > 0.95)
                assert(world:trace({x = a.x, y = 1.26, z = a.z}, {x = b.x, y = 1.26, z = b.z}) == 1)
                facing = true
            end
        end
        assert(facing, "No partner across the table")
    end
end

-- Use a separate island layout. Never append this placement to the player's plan.
local function island()
    local original = #Game.layout.objects.all
    local copy = require("games.linden.placements")({})
    local origin = {x = -254, z = 61}
    restaurant(copy, origin)
    local game = setmetatable({layout = Game.layout.withObjects(copy)}, {__index = Game})
    local sim = Simulation.new(game)
    local function point(x, z)
        return {x = origin.x + x, z = origin.z + z}
    end
    walk(sim.world, point)
    passing(sim.world, point)
    openings(sim.world, point)
    local function guest(id, x, z)
        local p = sim:join(id, "Gast " .. id)
        p.x, p.z = origin.x + x, origin.z + z
        assert(not sim.world:blocked(p.x, p.z, Game.radius))
        return p
    end
    local a = guest(1, -6.923, -1.218)
    local b = guest(2, -4.324, -2.26)
    local waiting = guest(3, -6.923, -1.218)
    assert(sim:action(a, "use") and sim:action(b, "use"))
    assert(a.state.sitting and b.state.sitting and not sim:action(waiting, "use"))
    local x, z = a.x, a.z
    sim:input(a, {x = 0, z = 1})
    for _ = 1, 10 do sim:step() end
    close(a.x, x)
    close(a.z, z)
    assert(Game.voice.gain(sim.world, a, b) > 0.95)
    assert(sim:action(a, "use") and not a.state.sitting)
    assert(sim:action(waiting, "use") and waiting.state.sitting)
    close(waiting.x, x)
    close(waiting.z, z)
    assert(#Game.layout.objects.all == original)
end

local objects = flat()
local lighting = restaurant(objects, {x = 0, z = 0})
models(objects)
local count, angle = #objects.all, math.rad(37)
local function rotated(x, z)
    return {x = 73 + x * math.cos(angle) + z * math.sin(angle),
            z = -23 - x * math.sin(angle) + z * math.cos(angle)}
end
restaurant(objects, {x = 73, z = -23, yaw = 37})
assert(#objects.all == count * 2)
for i = 1, count do
    local a, b = objects.all[i], objects.all[i + count]
    assert(a.shape == b.shape)
    local expected = rotated(a.x, a.z)
    close(expected.x, b.x)
    close(expected.z, b.z)
    close(a.y, b.y)
    close(a.yaw + angle, b.yaw)
    close(a.scale, b.scale)
end
local world = environment(objects)
for _, point in ipairs({function(x, z) return {x = x, z = z} end, rotated}) do
    walk(world, point)
    passing(world, point)
    openings(world, point)
    seating(world, point)
    rooms.walk(world, point)
end
rooms.market()

local single = flat()
single:define("restaurant_stuhl", {})
restaurant(single)
assert(#single.all == 0)
single:place("restaurant_stuhl", {x = 1})
single:place("restaurant_bank", {x = -2})
assert(#environment(single).grid:at(0, 0).seats == 3)
local lights, office = 0, false
lighting({light = function(_, x, _, z)
    lights = lights + 1
    if x == -9.57 and z == -2.29 then office = true end
end}, nil, {x = -9, z = -2})
assert(lights == 8 and office)
island()
print(("PASS restaurant · %d placements · 18 guests, office and WC · market and rotated copy"):format(count))
