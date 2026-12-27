-- run.py stages this entry point three directories below the repository root.
package.path = "../../../?.lua;../../../?/init.lua"

local Camera = require("engine.client.camera")
local Fonts = require("engine.client.fonts")
local Scene = require("engine.client.scene")
local Game = require("games.linden")
local client = require("games.linden.client")
local world, scenery = require("examples.motel.scene")()

local render = arg[1] == "render"
window.open(1280, 800, "Lindenholm  ·  Motel Strandläufer", render)
window.limit(render and 0 or 60)
local style = setmetatable({scenery = scenery}, {__index = client})
local camera, fonts = Camera.new(), Fonts.new()
local scene = Scene.new(world, style, fonts)
local player = Game.spawn(1, "Gast")
local actors = {player}
player.x, player.z, player.yaw, player.distance = -10.8, 10.65, 0, 0
camera.yaw = 0.41

local function dispatch(action)
    if action == "camera" then camera.first = not camera.first
    elseif action == "use" or action == "wave" then Game.action(world, player, actors, action) end
end

local function hud()
    local _, height = window.size()
    local verb = Game.interaction(world, player, actors)
    local seat = verb == "stand" and "E  Aufstehen" or verb == "sit" and "E  Hinsetzen" or "E  Sitzplatz"
    overlay.rect(18, height - 61, 521, 42, 8, 0xe516363e)
    fonts.bold:draw(seat, 35, height - 50, 19, 0xffd77e, 0)
    fonts.body:draw("WASD  Gehen    Pfeile  Blick    C  Kamera    Esc", 171, height - 50, 17, 0xfff0d7, 0)
end

local function frame(now, dt, capture)
    local x, z, run = client.controls(camera, dt, dispatch)
    Game.step(world, player, {x = x, z = z, run = run}, dt)
    player.distance = player.distance + dt * player.speed
    scene:update(player, actors, now)
    camera:place(world, client.viewpoint(camera, player, scene.avatars[1]))
    scene:render(player, actors, camera, now)
    hud()
    if capture then assert(window.screenshot(capture)) end
    window.finish()
end

if render then
    frame(1, 1/60, arg[2] .. "/steuerung.png")
    player.x, player.z = -5.50, 1.67
    dispatch("use")
    assert(player.state.sitting)
    dispatch("camera")
    frame(2, 1/60)
    assert(camera.inside)
    dispatch("use")
    assert(not player.state.sitting and player.z == 1.67)
    print("PASS controls, camera, bench and HUD")
    return require("examples.motel.views")(scene, style, arg[2])
end

local last = clock.now()
while not window.closing() and not input.pressed(key.escape) do
    local now = clock.now()
    frame(now, math.min(now - last, 0.08))
    last = now
end
