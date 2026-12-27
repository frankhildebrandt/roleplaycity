-- Run via examples/polizei/render.py. This entry point sees the same game and GLBs as play.
package.path = "./?.lua;./?/init.lua"
local client = require("tests.polizei_pair")
local Game = require("games.polizei")
local Doors = require("games.linden.placements.polizei.tueren")
local Bench = require("tests.bench_objects")
local Templates = require("games.linden.editor.templates")
local Look = require("games.linden.character.look")
local scene, world = client.scene, client.world

local function location(site, x, y, z)
    local yaw = math.rad(site.yaw or 0)
    local c, s = math.cos(yaw), math.sin(yaw)
    return {x = site.x + x*c + z*s, y = world:height(site.x, site.z) + y, z = site.z - x*s + z*c}
end

local function visitors(site, positions)
    local players = {}
    for i, spot in ipairs(positions or {}) do
        local person = Game.spawn(i, Templates.names[spot[1]])
        local point = location(site, spot[2], 0, spot[3])
        person.x, person.z = point.x, point.z
        person.yaw = math.rad((site.yaw or 0) + (spot[4] or 0))
        local look = Look.decode(Templates.codes[spot[1]])
        if spot.staff then look.outfit, look.dye, look.pants = 3, 5, 2 end
        person.state.look = Look.encode(look)
        assert(not world:blocked(person.x, person.z, Game.radius), person.name)
        players[i] = person
        if spot.sit then
            assert(Game.action(world, person, players, "use") and person.state.sitting)
        end
    end
    return players
end

local function photo(name, origin, from, to, fov, positions)
    local site = Game.sites[origin]
    local eye = location(site, unpack(from))
    local target = location(site, unpack(to))
    local camera = {eye = eye, target = target, yaw = math.atan2(target.x - eye.x, eye.z - target.z)}
    local player = {x = eye.x, z = eye.z}
    scene.style.fov = fov
    Doors.display(world)
    client.actors:update(visitors(site, positions), 1)
    scene:update(player, client.actors.visible, 1, true)
    scene:render(player, client.actors.visible, camera, 1)
    if name then assert(window.screenshot(arg[1] .. "/" .. name .. ".png")) end
    window.finish()
    if name then print("PASS " .. name) end
end

local measure = Bench.measure(scene)
photo("ensemble", "stadt", {-1.49, 15, 41}, {-1.51, 2.62, -1.6}, 46)
local stats = measure()
assert(stats.instances > stats.batches and stats.lod[1] > 0 and stats.lod[2] > 0)
print(("Ensemble: %d instances, %d material batches, %d triangles"):format(
    stats.instances, stats.batches, stats.triangles))
for id, shape in pairs(world.objects.library) do
    if id:match("^polizei_") then assert(scene.objects.cache[shape].model, id) end
end
photo("stadt", "stadt", {-10.5, 5, 18.5}, {0, 3.83, -2.6}, 38)
photo("land", "land", {5.2, 4.65, 14.4}, {0, 2.56, -2.36}, 38)
photo("posten", "posten", {-4.3, 3.09, 10.79}, {0, 2.14, -1.6}, 38)
photo("empfang", "stadt", {-1.57, 1.63, -.458}, {-.39, 1.53, -4.24}, 69,
      {{3, -.5, -4.63, 180, staff = true}, {2, -.24, -2.57, 8}})
photo("gespraech", "stadt", {-5.79, 1.63, -10.73}, {-4.72, 1.13, -8.49}, 63,
      {{6, -6.61, -8.04, sit = true}, {3, -3.08, -8.07, sit = true, staff = true}})
photo("dienst", "stadt", {.24, 1.64, -6.64}, {3.65, 1.54, -10.27}, 62,
      {{2, 5.08, -8.07, sit = true, staff = true}})
photo("anbau", "stadt", {7.87, 5.03, -21.15}, {2.48, 2.6, -14.85}, 61)
photo("zugang", "stadt", {3.04, 1.6, -7.52}, {3.08, 1.61, -11.42}, 60)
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
photo("warten", "stadt", {-2.29, 1.56, -1.29}, {-6.51, 1.37, -3.12}, 58,
      {{9, -6.32, -2.37, sit = true}, {4, -6.34, -3.6, sit = true}})

measure = Bench.measure(scene)
photo(nil, "stadt", {0, 29, 82}, {0, 3, 0}, 34)
assert(measure().lod[3] > 0, "Missing distant models")
print("PASS native LOD0, LOD1 and LOD2")
