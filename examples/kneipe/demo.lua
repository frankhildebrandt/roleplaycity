-- run.py supplies a private resource root under build/kneipe. The actual checkout stays untouched.
package.path = "../../../?.lua;../../../?/init.lua"
if arg[1] == "test" then return require("tests.kneipe_catalog") end

local Camera = require("engine.client.camera")
local Fonts = require("engine.client.fonts")
local Objects = require("engine.world.objects")
local Scene = require("engine.client.scene")
local World = require("engine.world")
local Game = require("games.linden")
local client = require("games.linden.client")
local dock = require("examples.kneipe.quay")
local regulars = require("examples.kneipe.guests")
local objects = Objects.new(48, function() return 0 end)
local light = require("games.linden.placements.kneipe")(objects, {x = 0, z = 0})

local world = World.new({
    size = objects.size, extent = 0, clearance = Game.layout.clearance, objects = objects,
    generate = function(cell)
        cell.seats = {}
        objects:populate(cell)
        dock.populate(cell)
    end,
})
local render = arg[1] == "render"
window.open(1440, 900, "Lindenholm  ·  Kuttermond", render)
if not render then window.limit(60) end
local style = {
    scenery = {tile = dock.tile, lights = light, update = client.scenery.update},
    avatar = client.avatar, shadowSize = 2048,
    fov = 58, sky = 0x68679d, horizon = 0xffb06d, sun = {-0.9, 0.62, 0.49}, farPlane = 360,
}
local fonts, camera = Fonts.new(), Camera.new()
local scene = Scene.new(world, style, fonts)
local guest = Game.spawn(1, "Nora")
guest.x, guest.z, guest.yaw = 0, 7.41, 0
guest.state.look = require("games.linden.editor.templates").codes[2]
local players = {guest}

local function action(command)
    if command == "camera" then
        camera.first = not camera.first
    elseif command == "wave" or command == "use" then
        Game.action(world, guest, players, command)
    end
end

local function hint()
    local verb = Game.interaction(world, guest, players)
    local text = "WASD   Gehen    |    Rechts ziehen   Blick    |    C   Kamera    |    B   Gäste    |    Esc   Ende"
    if verb == "sit" then text = "E   Hinsetzen" end
    if verb == "stand" then text = "E   Aufstehen     |     C   Kamera" end
    if verb == "open" then text = "E   Tür öffnen" end
    if verb == "close" then text = "E   Tür schließen" end
    local width, height = window.size()
    local size = math.min(18, (width - 48) / fonts.bold:width(text, 1, 0))
    local x = (width - fonts.bold:width(text, size, 0)) * 0.5
    overlay.rect(x - 18, height - 59, width - 2*x + 36, 39, 11, 0xdf112a3b)
    fonts.bold:draw(text, x, height - 39 - size/2, size, 0xffe6af, 0)
end

local function frame(now, dt)
    if window.focused() and input.pressed(string.byte("B")) then
        players = players[2] and {guest} or regulars(world, guest)
    end
    local x, z, run = client.controls(camera, dt, action)
    Game.step(world, guest, {x = x, z = z, run = run}, dt)
    guest.distance = (guest.distance or 0) + guest.speed * dt
    scene:update(guest, players, now)
    local anchor = client.viewpoint(camera, guest, scene.avatars[guest.id])
    camera:place(world, anchor)
    scene:render(guest, players, camera, now)
    hint()
end

if render then return require("examples.kneipe.views")(scene, guest, frame, camera) end

local last = clock.now()
while not window.closing() and not input.pressed(key.escape) do
    local now = clock.now()
    frame(now, math.min(0.1, now - last))
    window.finish()
    last = now
end
