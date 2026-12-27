-- Run from the repository root with luajit tests/motel.lua.
package.path = "./?.lua;./?/init.lua;" .. package.path

local Objects = require("engine.world.objects")
local World = require("engine.world")
local Game = require("games.linden")
local motel = require("games.linden.placements.motel")

local function flat()
    return 3.75
end

local function worldFor(objects)
    return World.new({
        size = objects.size, extent = 6, clearance = Game.layout.clearance, objects = objects,
        terrain = {height = flat, blocked = function() return false end},
        generate = function(cell)
            cell.seats = {}
            objects:populate(cell)
        end,
    })
end

local function close(a, b)
    return math.abs(a - b) < 0.0001
end

local function seats(world, expected)
    local count = 0
    local player, guest = Game.spawn(1, "Nora"), Game.spawn(2, "Karim")
    local players = {player, guest}
    world.grid:visit(-105, -105, 105, 105, function(cell)
        for _, seat in ipairs(cell.seats) do
            local x, z = seat.x - math.sin(seat.yaw), seat.z - math.cos(seat.yaw)
            assert(not world:blocked(x, z, Game.radius), "Approach blocked")
            player.x, player.z, guest.x, guest.z = x, z, x, z
            assert(Game.action(world, player, players, "use") and player.state.sitting)
            assert(player.x == seat.x and player.z == seat.z and player.yaw == seat.yaw)
            assert(select(2, Game.interaction(world, guest, players)) ~= seat, "Occupied seat offered")
            Game.step(world, player, {x = 0, z = 1, run = true}, 0.1)
            assert(player.x == seat.x and player.z == seat.z)
            guest.x = guest.x + 2
            assert(Game.action(world, player, players, "use") and not player.state.sitting)
            assert(player.x == x and player.z == z and not world:blocked(x, z, Game.radius))
            count = count + 1
        end
    end)
    assert(count == expected, ("Expected %d seats, got %d"):format(expected, count))
end

local function walk(world, origin, rooms)
    local player = Game.spawn(1, "Gast")
    local angle = math.rad(origin.yaw or 0)
    local c, s = math.cos(angle), math.sin(angle)
    local function point(x, z, h)
        local wx, wz = origin.x + c*x + s*z, origin.z - s*x + c*z
        return {x = wx, y = world:height(wx, wz) + (h or 1.6), z = wz}
    end
    local function visit(x, z)
        local target = point(x, z)
        world:move(player, target.x - player.x, target.z - player.z, Game.radius)
        assert(close(player.x, target.x) and close(player.z, target.z),
               ("Path blocked at local %.3f, %.3f (yaw %.1f)"):format(x, z, origin.yaw or 0))
    end
    local function solid(x, z)
        local p = point(x, z)
        assert(world:blocked(p.x, p.z, Game.radius), ("Missing obstacle at %.2f, %.2f"):format(x, z))
    end
    local function entrance(x)
        assert(world:trace(point(x, 1), point(x, -1), 0.19) == 1, "Camera clipped at doorway")
        assert(world:trace(point(x, 1, 2.73), point(x, -1, 2.73)) < 1, "Missing lintel")
    end
    local function approach(x, z)
        visit(x, z)
        assert(Game.interaction(world, player, {player}) == "sit", "No seat reachable from the path")
    end

    local start = point(0, 7.5)
    player.x, player.z = start.x, start.z
    entrance(0)
    visit(0, -3.72)
    solid(0, -4.675)
    visit(2.26, -3.72)
    visit(2.26, -5.89)
    visit(0, -5.89)
    visit(2.26, -5.89)
    visit(2.26, -3.72)
    visit(0, -3.72)
    for _, side in ipairs({-1, 1}) do
        approach(side * 1.28, -2.02)
        visit(0, -2.02)
    end
    visit(0, 1.605)
    visit(-2.7, 1.605)
    visit(6*#rooms + 2.69, 1.605)
    solid(-5.85, 5.85)
    solid(3, 2.197)

    for i, variant in ipairs(rooms) do
        local x = i * 6
        local door = x - 1.53
        entrance(door)
        solid(x + 1.025, 0)
        solid(x - 2.128, -0.68)
        solid(x - 2.465, -2.545)
        solid(x - 0.506, -5.85)
        solid(x - 1.125, -6.595)
        solid(x - 2.513, -5.052)
        solid(x + 2.925, -3.3)
        assert(world:trace(point(x + 1, 1), point(x + 1, -1)) < 1, "Window must block")
        assert(world:trace(point(x, -2.1), point(x, -2.1, 4)) < 1, "Camera through roof")

        approach(x + 1.38, 1.605)
        approach(x + 0.5, 1.605)
        visit(door, 1.605)
        visit(door, -2.32)
        visit(x + 0.08, -2.32)
        approach(x + 1.12, -1.85)
        visit(x + 0.08, -2.32)
        if variant == "duene" then
            visit(x + 1.17, -3.95)
            solid(x + 1.17, -5.82)
        else
            visit(x + 0.08, -4.64)
            visit(x + 1.476, -4.64)
            for _, z in ipairs({-3.38, -5.91}) do solid(x + 1.67, z) end
            visit(x + 0.08, -4.64)
        end
        visit(x + 0.08, -2.32)
        visit(door, -2.32)
        visit(door, -5.73)
        visit(x - 1.96, -5.817)
        visit(x - 2.302, -6.128)
        visit(x - 2.302, -6.448)
        visit(x - 2.302, -6.128)
        visit(x - 1.96, -5.817)
        visit(door, -5.73)
        visit(door, 1.605)
    end
end

local standard = {"duene", "reede", "duene", "reede"}
local location = {x = -12, z = 0}
local demo = require("examples.motel.scene")()
walk(demo, location, standard)
seats(demo, 14)
print("PASS motel demo, reception, gallery, four rooms, showers and all 14 seats")

local rooms = {"reede", "duene", "duene", "reede", "reede", "duene"}
for _, yaw in ipairs({0, 37, 90, 173, -124}) do
    local objects = Objects.new(48, flat)
    local origin = {x = 22.64, z = 24.03, yaw = yaw}
    local lights = motel(objects, origin, rooms)
    local world = worldFor(objects)
    walk(world, origin, rooms)
    seats(world, 20)
    local count = 0
    lights({light = function(_, x, y, z, radius)
        count = count + 1
        assert(x == x and z == z and y > flat() and radius > 0)
    end}, nil, origin)
    assert(count == 8)
    lights({light = function() error("Distant motel uses a light slot") end}, nil, {x = 150, z = 150})
end
print("PASS motel rotated across grid cells, six rooms, 100 seat interactions")

local objects = Objects.new(48, flat)
assert(not pcall(motel, objects, location, {"duene", "invalid"}))
assert(not pcall(motel, objects, location, {}))
assert(not pcall(motel, objects, location, {1, 2, 3, 4, 5, 6, 7}))
assert(#objects.all == 0, "Invalid requests must not leave a partial row")
motel(objects, location)
motel(objects, {x = 44, z = -44, yaw = -90}, {"reede"})
seats(worldFor(objects), 19)
local count = {}
for _, item in ipairs(objects.all) do
    local id = item.shape.id
    count[id] = (count[id] or 0) + 1
    assert(item.shape == objects.library[id] and id:match("^motel_"))
    local levels = item.shape.levels
    assert(#levels == 3 and levels[1].triangles > levels[2].triangles and levels[2].triangles > levels[3].triangles)
end
assert(count.motel_zimmer == 5 and count.motel_rezeption == 2 and count.motel_aussengang == 7)
assert(count.motel_doppelbett == 2 and count.motel_einzelbett == 6 and count.motel_tischlampe == 7)
assert(count.motel_schluessel == 5 and count.motel_schluesselbrett == 2)
assert(count.motel_strauss == count.motel_krug and count.motel_zierkissen == count.motel_kissen)
for _, suffix in ipairs({"tischlampe", "vorhaenge", "glocke", "gaestebuch", "fussmatte", "teppich",
                          "schluesselbrett", "schluessel", "koffer", "kissen", "zierkissen", "kuestenbild",
                          "krug", "strauss", "nummer_01"}) do
    assert(#objects.library["motel_" .. suffix].colliders == 0, "Decoration blocks movement")
end
print("PASS motel repeated placement, variants, shared prototypes, decoration and LODs")
