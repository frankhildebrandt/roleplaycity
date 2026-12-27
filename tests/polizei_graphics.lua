-- Run via examples/polizei/render.py. This entry point sees the same game and GLBs as play.
package.path = "./?.lua;./?/init.lua"
local client = require("tests.polizei_pair")
local Game = require("games.polizei")
local Doors = require("games.linden.placements.polizei.tueren")
local Levels = require("games.polizei.levels")
local Floors = require("games.linden.placements.polizei.etagen")
local Bench = require("tests.bench_objects")
local Templates = require("games.linden.editor.templates")
local Look = require("games.linden.character.look")
local scene, world = client.scene, client.world

local function location(site, x, y, z)
    local yaw = math.rad(site.yaw or 0)
    local c, s = math.cos(yaw), math.sin(yaw)
    return {x = site.x + x*c + z*s, y = world:height(site.x, site.z) + y, z = site.z - x*s + z*c}
end

local function visitors(site, positions, floor)
    local players = {}
    for i, spot in ipairs(positions or {}) do
        local person = Game.spawn(i, Templates.names[spot[1]])
        local point = location(site, spot[2], 0, spot[3])
        person.x, person.z = point.x, point.z
        person.state.floor = floor
        person.yaw = math.rad((site.yaw or 0) + (spot[4] or 0))
        local look = Look.decode(Templates.codes[spot[1]])
        if spot.staff then look.outfit, look.dye, look.pants = 3, 5, 2 end
        person.state.look = Look.encode(look)
        assert(not Levels.view(world, floor):blocked(person.x, person.z, Game.radius), person.name)
        players[i] = person
        if spot.sit then
            assert(Game.action(world, person, players, "use") and person.state.sitting)
        end
    end
    return players
end

local function photo(name, origin, from, to, fov, positions)
    local floor = ({personal = 1, leitung = 2})[origin] or 0
    local site = Game.sites[origin] or Game.sites.stadt
    local eye = location(site, unpack(from))
    local target = location(site, unpack(to))
    eye.y, target.y = eye.y + floor*Floors.pitch, target.y + floor*Floors.pitch
    local camera = {eye = eye, target = target, yaw = math.atan2(target.x - eye.x, eye.z - target.z)}
    local player = {x = eye.x, z = eye.z, state = {floor = floor}}
    scene.style.fov = fov
    Doors.display(world)
    client.actors:update(positions == client.briefing and positions or visitors(site, positions, floor), 1)
    scene:update(player, client.actors.visible, 1, true)
    scene:render(player, client.actors.visible, camera, 1)
    if name then assert(window.screenshot(arg[1] .. "/" .. name .. ".png")) end
    window.finish()
    if name then print("PASS " .. name) end
end

local measure = Bench.measure(scene)
photo("ensemble", "stadt", {-1.49, 14.5, 39.5}, {-1.51, 4.85, -1.6}, 47)
local stats = measure()
print(("Ensemble: %d instances, %d material batches, %d triangles, LODs %d/%d/%d"):format(
    stats.instances, stats.batches, stats.triangles, unpack(stats.lod)))
assert(stats.instances > stats.batches and stats.lod[1] > 0 and stats.lod[2] > 0)
for id, shape in pairs(world.objects.library) do
    if id:match("^polizei_") then assert(scene.objects.cache[shape].model, id) end
end
photo("stadt", "stadt", {-10.5, 7.24, 21.5}, {0, 6.24, -2.6}, 39)
photo("land", "land", {5.2, 4.65, 14.4}, {0, 2.56, -2.36}, 38)
photo("posten", "posten", {-4.3, 3.09, 10.79}, {0, 2.14, -1.6}, 38)
measure = Bench.measure(scene)
photo("empfang", "stadt", {-1.57, 1.63, -.458}, {-.39, 1.53, -4.24}, 69,
      {{3, -.5, -4.63, 180, staff = true}, {2, -.24, -2.57, 8}})
assert(measure().lod[1] > 0, "Missing near models")
photo("gespraech", "stadt", {-5.79, 1.63, -10.73}, {-4.72, 1.13, -8.49}, 63,
      {{6, -6.61, -8.04, sit = true}, {3, -3.08, -8.07, sit = true, staff = true}})
photo("dienst", "stadt", {.24, 1.64, -6.64}, {3.65, 1.54, -10.27}, 62,
      {{2, 5.08, -8.07, sit = true, staff = true}})
photo("anbau", "stadt", {9.217, 5.178, -23.162}, {3.63, 2.084, -15.664}, 58)
photo("zugang", "stadt", {3.04, 1.6, -7.52}, {3.08, 1.61, -11.42}, 60)
photo("aussentuer", "stadt", {11.97, 1.734, -10.261}, {7.87, 1.57, -12.56}, 58)
local exterior = world.objects.polizeiDoors[4]
assert(world:toggle(exterior, {}, Game.radius))
photo("seitenweg", "stadt", {9.42, 1.7, -7.84}, {8.535, 1.48, -12.97}, 54)
photo("aussenzugang", "stadt", {10.14, 1.62, -12.575}, {5.95, 1.45, -12.426}, 73)
assert(world:toggle(exterior, {}, Game.radius))
local middle = world.objects.polizeiDoors[2]
assert(world:toggle(middle, {}, Game.radius) and world.open[middle.id])
photo("zellentrakt", "stadt", {-1.78, 1.62, -11.53}, {1.52, 1.93, -14.89}, 79,
      {{3, 5.69, -12.41, 101, staff = true}})
photo("zellentuer", "stadt", {1.03, 1.51, -11.68}, {2.57, 1.42, -14.15}, 72)
photo("zelle", "stadt", {3.44, 1.63, -14.36}, {2.25, 1.18, -16.35}, 76)
photo("pritsche", "stadt", {3.66, 1.48, -14.46}, {1.94, 1.28, -16.29}, 68,
      {{5, 2.75, -16.35, sit = true}})
assert(world:toggle(middle, {}, Game.radius) and not world.open[middle.id])
photo("land_innen", "land", {-1.34, 1.64, -.58}, {.15, 1.25, -5.38}, 69)
photo("posten_innen", "posten", {-2.29, 1.56, -.49}, {-.05, 1.25, -3.27}, 68)
photo("schreibtisch", "stadt", {5.09, 1.47, -8.85}, {5.12, .79, -9.88}, 51)
photo("warten", "stadt", {-1.58, 1.56, -1.286}, {-3.696, 1.26, -3.18}, 60,
      {{9, -2.887, -2.61, sit = true}, {4, -2.886, -3.53, sit = true}})
photo("treppe", "stadt", {-5.36, 1.592, -.33}, {-6.074, 1.968, -3.589}, 83)
photo("treppenabsatz", "stadt", {-7.117, 3.529, -5.464}, {-6.959, 4.19, -1.751}, 69)
photo("umkleide", "personal", {-1.373, 1.673, -6.661}, {-5.338, 1.218, -8.699}, 66)
photo("kaffeekueche", "personal", {1.458, 1.592, -6.404}, {2.945, 1.217, -9.613}, 70)
photo("ausgabe", "personal", {-1.031, 1.55, -5.795}, {.20, 1.859, -4.018}, 88,
      {{2, .141, -3.129, 10, staff = true}})
photo("waffenschraenke", "personal", {-1.662, 1.626, -2.64}, {1.764, 1.194, -2.021}, 61)
photo("personal", "personal", {-3.72, 1.581, -5.41}, {2.427, 1.667, -4.787}, 72)
local wc = world.objects.polizeiDoors[5]
assert(world:toggle(wc, {}, Game.radius))
photo("wc", "personal", {4.61, 1.568, -3.77}, {3.12, .946, -1.161}, 72)
assert(world:toggle(wc, {}, Game.radius))
photo("leitung", "leitung", {-3.356, 1.684, -3.347}, {-3.283, 1.655, -6.148}, 68)
photo("leitungsbuero", "leitung", {-2.875, 1.581, -6.636}, {-5.257, 1.275, -8.946}, 65,
      {{6, -4.17, -9.597, sit = true, staff = true}})
photo("sprechstunde", "leitung", {-7.36, 1.537, -7.005}, {-4.89, 1.127, -8.552}, 62,
      {{6, -4.17, -9.597, sit = true, staff = true}, {3, -4.12, -7.672, sit = true, staff = true}})
photo("besprechung", "leitung", {-1.475, 1.943, -10.378}, {2.803, 1.315, -5.791}, 65)
photo("dienstbesprechung", "leitung", {-1.358, 2.34, -10.53}, {2.649, 1.327, -6.229}, 59, client.briefing)
photo("lagekarte", "leitung", {3.078, 2.052, -1.005}, {2.534, 1.127, -6.845}, 66, client.briefing)

measure = Bench.measure(scene)
photo(nil, "stadt", {0, 29, 82}, {0, 3, 0}, 34)
assert(measure().lod[3] > 0, "Missing distant models")
print("PASS native LOD0, LOD1 and LOD2")
