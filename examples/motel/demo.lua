-- run.py stages this entry point three directories below the repository root.
package.path = "../../../?.lua;../../../?/init.lua"

if arg[1] == "network" then return require("tests.motel_network") end

local Camera = require("engine.client.camera")
local Fonts = require("engine.client.fonts")
local Scene = require("engine.client.scene")
local Game = require("games.linden")
local client = require("games.linden.client")
local world, scenery = require("examples.motel.scene")()

local render = arg[1] == "render"
window.open(1280, 800, "Lindenholm  ·  Motel Strandläufer", render)
window.limit(render and 0 or 60)
local style = setmetatable({scenery = scenery, preview = Game.environment.preview(14)}, {__index = client})
local camera, fonts = Camera.new(), Fonts.new()
local scene = Scene.new(world, style, fonts)
local player = Game.spawn(1, "Gast")
local actors = {player}
player.x, player.z, player.yaw, player.distance = -1.6, 17.65, 0, 0
camera.yaw, camera.pitch = .08, -.085

local function dispatch(action)
    if action == "camera" then camera.first = not camera.first
    elseif action == "use" or action == "wave" then Game.action(world, player, actors, action) end
end

local actions = {stand = "Aufstehen", rest = "Hinlegen", sit = "Hinsetzen", open = "Tür öffnen", close = "Tür zu"}

local function hud()
    local _, height = window.size()
    local verb = player.state.bed and "stand" or Game.interaction(world, player, actors)
    local action = "E  " .. (actions[verb] or "Benutzen")
    local label = ({[0] = "EG   ·   01 bis 10", [1] = "1. OG   ·   11 bis 20", [3] = "Außentreppe"})[player.state.floor]
    overlay.rect(18, 19, 174, 39, 8, 0xe516363e)
    fonts.bold:draw(label, 34, 28, 19, 0xfff0d7, 0)
    overlay.rect(18, height - 61, 521, 42, 8, 0xe516363e)
    fonts.bold:draw(action, 35, height - 50, 19, 0xffd77e, 0)
    fonts.body:draw("WASD  Gehen    Pfeile  Blick    C  Kamera    Esc", 171, height - 50, 17, 0xfff0d7, 0)
end

local function frame(now, dt, capture)
    local x, z, run = client.controls(camera, dt, dispatch, player)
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
    require("examples.motel.walk")(world, player, camera, dispatch, frame, arg[2])
    require("examples.motel.views")(scene, style, arg[2])
    return require("examples.motel.island")(fonts, arg[2])
end

local last = clock.now()
while not window.closing() and not input.pressed(key.escape) do
    local now = clock.now()
    frame(now, math.min(now - last, 0.08))
    last = now
end
