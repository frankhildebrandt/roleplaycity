-- This entry point exists only in the demo's temporary runtime directory.
package.path = arg[1] .. "/?.lua;" .. arg[1] .. "/?/init.lua"

local Game = require("games.linden")
local World = require("engine.world")
local Scene = require("engine.client.scene")
local Camera = require("engine.client.camera")
local Fonts = require("engine.client.fonts")
local Guides = require("games.linden.workshop.guides")
local style = require("games.linden.client")
local objects = require("games.linden.placements.base")()
local site, lights = require("games.linden.placements.krankenhaus")(objects, {x = -255, z = 62})
local islandLights = style.scenery.lights
function style.scenery.lights(renderer, cell, player, climate)
    islandLights(renderer, cell, player, climate)
    if (player.x - site.x)^2 + (player.z - site.z)^2 < 30^2 then lights(renderer, cell, player) end
end
local world = World.new(Game.layout.withObjects(objects))
local player = Game.spawn(1, "Mira")
player.x, player.z, player.yaw = site.x, site.z + 10, 0
local actors = {player}
window.open(1280, 800, "Lindenholm  |  Klinik  ·  WASD laufen   E Türen und Sitze   C Kamera   F3 Kollision   Esc Ende", arg[2] ~= nil)
window.limit(arg[2] and 0 or 60)
if arg[2] then
    local scale = window.size() / window.renderSize()
    window.resize(math.floor(1280 * scale + .5), math.floor(800 * scale + .5))
end
local scene = Scene.new(world, style, Fonts.new())
local camera = Camera.new()
local guide = {scene = scene, project = {world = world}, view = {}, camera = {distance = 21}}
local time = 0

local labels = {sit = "E   Hinsetzen", stand = "E   Aufstehen", open = "E   Öffnen", close = "E   Schließen"}
local function hints()
    local action = Game.interaction(world, player, actors)
    if not action then return end
    local text = labels[action]
    local w, h = window.size()
    local width = scene.fonts.bold:width(text, 20, 0)
    overlay.rect((w - width) / 2 - 18, h - 68, width + 36, 44, 13, 0xe513394c)
    scene.fonts.bold:draw(text, (w - width) / 2, h - 56, 20, 0xfff8e6, 0)
end

local function frame(dt)
    time = time + dt
    if input.pressed(key.f3) then guide.view.hitboxes = not guide.view.hitboxes end
    local x, z, run = style.controls(camera, dt, function(action)
        if action == "camera" then camera.first = not camera.first
        elseif action == "use" or action == "wave" then Game.action(world, player, actors, action) end
    end)
    Game.step(world, player, {x = x, z = z, run = run}, dt)
    player.distance = (player.distance or 0) + player.speed * dt
    scene:update(player, actors, time)
    local anchor = style.viewpoint(camera, player, scene.avatars[1])
    camera:place(world, anchor)
    guide.camera.x, guide.camera.z = player.x, player.z
    scene:render(player, actors, camera, time, function() Guides.draw(guide) end)
    hints()
    window.finish()
end

if arg[2] then
    frame(1 / 60)
    require("examples.krankenhaus.screens")(scene, site, player, arg[2], frame)
else
    local last = clock.now()
    while not window.closing() and not input.pressed(key.escape) do
        local now = clock.now()
        frame(math.min(now - last, 0.08))
        last = now
    end
end
