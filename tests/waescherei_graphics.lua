local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local target = assert(Atlas.targets.waescherei)
local Templates = require("games.linden.editor.templates")
local Weather = require("games.linden.environment.weather")
local climate = Weather.new(require("games.linden.environment.config").weather)
local output = arg[3] or "build/waescherei"
assert(os.ensureDirectory(output))
local client = require("engine.client").new(Game, {name = "Mira", slot = 0, hidden = true})
local world, scene = client.world, client.scene
window.resize(1280, 720)
window.limit(0)
local player, actors, time = Game.spawn(1, "Mira"), {}, 0
local origin = target.origin
local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
local floor = world:height(origin.x, origin.z)

local function point(x, depth, y)
    return {x = origin.x + c*x - s*depth, z = origin.z - s*x - c*depth, y = floor + y}
end

-- Trigger the same camera adjustment and tablet selection that a real travel request uses.
local function arrival()
    client.session = {players = {player}, id = 1, count = 1, inbox = Game.inbox.new(), action = function() end}
    client.camera.lastX, client.camera.lastZ = player.x, player.z
    player.state.look = Templates.codes[4]
    assert(Game.action(world, player, {player}, "travel:waescherei"))
    world.environment = Game.environment.preview(10)
    client.actors:update({player}, 1)
    client:render(1, output .. "/anreise.png")
    assert(client.camera.pitch == target.pitch and math.cos(client.camera.yaw) < -.999)
    client:action("map")
    local map = client.hud.map
    assert(map.active and Atlas.groups[map.group] == Atlas.venues and Atlas.venues[map.index] == target)
    client:render(1.5, output .. "/karte.png")
    client.hud:dismiss()
end

-- Keep every camera on walkable ground at eye height, including the wet street.
local function capture(name, x, depth, tx, td, ty, fov, hour, weather)
    local eye, aim = point(x, depth, 1.64), point(tx, td, ty)
    assert(not world:blocked(eye.x, eye.z, Game.radius), name .. " camera blocked")
    local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
    player.x, player.z = eye.x, eye.z
    local graphics = scene.graphics or scene.style
    graphics.fov = fov
    climate:set(weather or "sun", 0, 0)
    world.environment = Game.environment.preview(hour or 14, 12, climate:read(1))
    time = time + 2
    scene:update(player, actors, time, true)
    for id, actor in pairs(actors) do
        for frame = 1, 15 do scene.avatars[id]:animate(actor, time + frame/10, actors, world) end
    end
    scene:render(player, actors, camera, time + 1.5)
    assert(scene.objects.cache[world.objects.library.waescherei_haus].model and not window.visible())
    assert(window.screenshot(output .. "/" .. name .. ".png"))
    window.finish()
end

arrival()
capture("osttor", 0, -14.66, 0, .55, 3.11, 42, 8)
capture("giebel", -6.1, -11.12, .13, 1.17, 3.28, 51, 10)
capture("ausleger", -12.64, -6.51, -5.81, .34, 3.07, 56, 9)
capture("hof", 12.26, 18.78, -.57, 8.86, 2.73, 56, 15)
capture("ankunft", 0, -target.distance, 0, .3, 2.38, 58, 13)
capture("abend", 2.6, -11, 0, .2, 2.74, 51, 21, "rain")
local outside = point(0, -1.32, 1.64)
player.x, player.z = outside.x, outside.z
assert(Game.action(world, player, {player}, "use"))
capture("offen", 0, -1.32, -.75, 4.77, 1.49, 64)
assert(world:trace(outside, point(0, 1.4, 1.64)) == 1)
assert(Game.action(world, player, {player}, "use"))
capture("ausgabe", .64, .86, -3.61, 3.43, 1.34, 62)
capture("theke", -3.03, .76, -3.27, 3.42, 1.09, 60)
capture("eingang", -.28, .83, .91, 4.56, 1.58, 66)
capture("waschraum", 2.48, 1.73, 5.34, 5.31, 1.08, 60)
capture("beladung", 3.46, 3.51, 4.63, 5.49, .85, 55)
capture("trockenraum", 3.83, 6.94, 1.76, 10.1, .95, 70, 19, "rain")
capture("buegeln", 3.45, 7.09, 5.51, 9.66, 1.09, 61)
capture("buero", -4.55, 7.08, -5.24, 9.83, 1.12, 65)
capture("wc", -2.32, 7.12, -1.44, 9.65, 1.02, 60)

local function person(id, x, depth, yaw)
    local actor, pos = Game.spawn(id, Templates.names[id]), point(x, depth, 0)
    actor.x, actor.z, actor.yaw, actor.state.look = pos.x, pos.z, yaw, Templates.codes[id]
    assert(not world:blocked(actor.x, actor.z, Game.radius))
    actors[id] = actor
    return actor
end

person(2, -2.86, 4.08, .14)
local guest = person(3, -6.07, 1.58, 0)
assert(Game.action(world, guest, actors, "use") and guest.seatObject.shape.id == "kneipe_polsterbank")
capture("kundschaft", -.35, .6, -3.78, 3.54, 1.1, 63)

-- Use overview range to draw even the smallest props at each LOD without the rest of the city.
local placements = require("engine.world.objects").new(48, world.objects.height)
require("games.linden.placements.waescherei")(placements, origin)
scene.objects = require("engine.client.objects").new(placements)
local shapes = {}
for _, item in ipairs(placements.all) do shapes[item.shape] = true end
for lod, distance in ipairs({1, 42, 160}) do
    local camera = {eye = point(0, -distance, 1.64), target = point(0, 3, 1.64), yaw = math.pi, overview = true}
    scene:update(player, {}, time, true)
    local measure = require("tests.bench_objects").measure(scene)
    scene:render(player, {}, camera, time)
    local stats, batches = measure(), 0
    for shape in pairs(shapes) do batches = batches + shape.levels[lod].batches end
    print(("Wattfein LOD%d: %d instances, %d batches, %d triangles"):format(
        lod-1, stats.instances, stats.batches, stats.triangles))
    assert(stats.lod[lod] == #placements.all and stats.batches == batches)
    window.finish()
end
print("PASS Wattfein map, travel, street frontage, occupied counter, laundry rooms and evening rain")
