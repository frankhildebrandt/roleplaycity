-- Run from the repository root with luajit tests/motel.lua.
package.path = "./?.lua;./?/init.lua;" .. package.path

local Objects = require("engine.world.objects")
local World = require("engine.world")
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local motel = require("games.linden.placements.motel")

local function flat()
    return 3.75
end

local function worldFor(objects)
    return World.new({
        size = objects.size, extent = 6, clearance = Game.layout.clearance, objects = objects,
        terrain = {height = flat, blocked = function() return false end},
        generate = function(cell)
            cell.seats, cell.shops = {}, {}
            objects:populate(cell)
        end,
    })
end

local function seats(base, expected, floor)
    floor = floor or 0
    local world = Levels.view(base, floor)
    local count = 0
    local player, guest = Game.spawn(1, "Nora"), Game.spawn(2, "Karim")
    local players = {player, guest}
    player.state.floor, guest.state.floor = floor, floor
    world.grid:visit(-105, -105, 105, 105, function(cell)
        for _, seat in ipairs(cell.seats) do
            local x, z = seat.x - math.sin(seat.yaw), seat.z - math.cos(seat.yaw)
            assert(not world:blocked(x, z, Game.radius), ("Approach blocked at %.2f/%.2f"):format(x, z))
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

local walk = require("tests.motel_row")
local standard = {"duene", "reede", "duene", "reede"}
local location = {x = -12, z = 0}
require("tests.motel_courtyard")(worldFor, seats)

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
    end})
    assert(count == 35)
end
print("PASS motel rotated across grid cells, six rooms, 100 seat interactions")

local objects = Objects.new(48, flat)
assert(not pcall(motel, objects, location, {"duene", "invalid"}))
assert(not pcall(motel, objects, location, {}))
assert(not pcall(motel, objects, location, {1, 2, 3, 4, 5, 6, 7}))
assert(#objects.all == 0, "Invalid requests must not leave a partial row")
motel(objects, location, standard)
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
assert(count.motel_fachschluessel == 2 and count.motel_inselkarte == 2)
assert(count.motel_vogelfuehrer == 1 and not count.motel_brillenetui)
assert(count.motel_strauss == count.motel_krug and count.motel_zierkissen == count.motel_kissen)
for _, suffix in ipairs({"tischlampe", "vorhaenge", "glocke", "gaestebuch", "fussmatte", "teppich",
                          "schluesselbrett", "schluessel", "koffer", "kissen", "zierkissen", "kuestenbild",
                          "krug", "strauss", "nummer_01"}) do
    assert(#objects.library["motel_" .. suffix].colliders == 0, "Decoration blocks movement")
end
print("PASS motel repeated placement, variants, shared prototypes, decoration and LODs")
