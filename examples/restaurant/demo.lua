-- A single-player walkthrough. No changes to the island, network or audio devices.
package.path = "./?.lua;./?/init.lua"
local Game = require("games.linden")
local Objects = require("engine.world.objects")
local World = require("engine.world")
local Camera = require("engine.client.camera")
local Fonts = require("engine.client.fonts")
local Scene = require("engine.client.scene")
local style = require("games.linden.client")
local quay = require("quay")
local restaurant = require("games.linden.placements.restaurant")

local objects = Objects.new(48, function() return 0 end)
local lights = restaurant(objects, {x = 0, z = 0})
local world = World.new(quay.layout(objects))
local player = Game.spawn(1, "Gast")
player.x, player.z, player.yaw = 0, 9.95, 0
local actors = {player}
local camera = Camera.new()
camera.pitch = 0.03
local hidden = arg[1] ~= nil
window.open(1400, 880, "Kutter & Klee  ·  Lindenholm", hidden)
window.limit(60)
style.scenery = quay
quay.lights = lights
local scene = Scene.new(world, style)
local font = Fonts.new().bold

local function dispatch(action)
    if action == "camera" then
        camera.first = not camera.first
    elseif action == "use" or action == "wave" then
        Game.action(world, player, actors, action)
    end
end

local function step(now, dt, x, z, run)
    Game.step(world, player, {x = x, z = z, run = run}, dt)
    player.distance = (player.distance or 0) + player.speed * dt
    scene:update(player, actors, now)
    local pose = style.viewpoint(camera, player, scene.avatars[1])
    camera:place(world, pose)
end

local function draw(now)
    scene:render(player, actors, camera, now)
    local verb = Game.interaction(world, player, actors)
    local hint = (verb == "sit" and "E   Hinsetzen") or (verb == "stand" and "E   Aufstehen")
        or (verb == "open" and "E   Tür öffnen") or (verb == "close" and "E   Tür schließen")
    if not hint and player.z > 0 then hint = "WASD   Gehen       C   Kamera       Esc   Beenden" end
    if not hint then return end
    local width, height = window.size()
    local left = (width - font:width(hint, 18, 0)) / 2
    overlay.rect(left - 18, height - 68, width - 2 * left + 36, 42, 12, 0xe6143044)
    font:draw(hint, left, height - 58, 18, 0xffebc6, 0)
end

if hidden then
    return require("shots")(scene, player, style, arg[1], step, dispatch, draw)
end

local last = clock.now()
while not window.closing() and not input.pressed(key.escape) do
    local now = clock.now()
    local dt = math.min(now - last, 0.1)
    last = now
    step(now, dt, style.controls(camera, dt, dispatch))
    draw(now)
    window.finish()
end
