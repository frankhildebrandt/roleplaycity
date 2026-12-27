local controls = require("games.linden.controls")
local Game = require("games.linden")
local World = require("engine.world")
local Camera = require("engine.client.camera")
local camera, world = Camera.new(), World.new(Game.layout)
local down, actions = {}, {}
local function dispatch(action) actions[#actions + 1] = action end
local function read() return controls(camera, 1 / 60, dispatch) end
assert(type(key.shift) == "number" and type(key.left) == "number" and type(key.enter) == "number")

local original = input
local focus = window.focused
window.focused = function() return true end
input = {
    down = function(code) return down[code] == true end,
    pressed = function(code) return down[code] == true end,
    delta = function() return 0, 0 end,
    mouse = function() return false end,
    wheel = function() return 0 end,
}

down[string.byte("W")], down[string.byte("V")], down[key.shift] = true, true, true
local x, z, run, talk = read()
assert(x == 0 and z == -1 and run and talk)
window.focused = function() return false end
x, z, run, talk = read()
assert(x == 0 and z == 0 and not run and not talk)
window.focused = function() return true end
down = {[string.byte("W")] = true, [string.byte("D")] = true}
x, z = read()
assert(x > 0 and z < 0 and math.abs(x*x + z*z - 1) < 0.00001)
for letter, action in pairs({E = "use", G = "wave", R = "voice", M = "mute", C = "camera", H = "help", K = "editor"}) do
    down = {[string.byte(letter)] = true}
    read()
    assert(table.remove(actions) == action)
end
down = {[key.tab] = true, [string.byte("V")] = true, [string.byte("W")] = true}
x, z, run, talk = read()
assert(table.remove(actions) == "map" and x == 0 and z == 0 and not run and not talk)
window.focused, input = focus, original

local me, neighbor = Game.spawn(1, "Frank"), Game.spawn(2, "Mira")
Game.action(world, me, {me, neighbor}, "wave")
assert(math.abs(me.yaw - math.atan2(me.x - neighbor.x, me.z - neighbor.z)) < 0.01)
camera:place(world, me)
assert(not camera.inside and camera.eye.z > me.z)
for _, tilt in ipairs({-2, 2}) do
    for _, wheel in ipairs({-100, 100}) do
        camera:look(0, tilt, wheel)
        camera:place(world, me)
        assert(not camera.inside and camera.eye.y >= 0.29 and camera.eye.y <= 3.38)
    end
end
camera = Camera.new()
world:move(me, 0, -5, Game.radius)
assert(Game.action(world, me, {me, neighbor}, "use"))
world:move(me, 0, -3, Game.radius)
assert(Game.location(world, me) == "Café Linde")
assert(Game.action(world, me, {me, neighbor}, "use"))
camera:place(world, me)
assert(camera.inside and camera.eye.z == me.z)
me.yaw = 0
Game.action(world, me, {me, neighbor}, "wave")
assert(me.yaw == 0, "A closed door must block eye contact")

local nameplates = require("games.linden.nameplates")
local labels = {
    {id = 1, name = "Nah", x = 102, y = 110, speaking = false, waving = false, depth = 1},
    {id = 2, name = "Gruss", x = 115, y = 108, speaking = false, waving = true, depth = 2},
    {id = 3, name = "Stimme", x = 92, y = 100, speaking = true, waving = false, depth = 3},
    {id = 4, name = "Frei", x = 240, y = 109, speaking = false, waving = false, depth = 4},
}
local font = {width = function(_, text) return #text * 8 end}
local near, wave = labels[1], labels[2]
local visible = nameplates(labels, font, 560, 420)
assert(#visible == 2 and visible[1].text == "Stimme" and visible[2].text == "Frei")
visible = nameplates({near, wave}, font, 560, 420)
assert(#visible == 1 and visible[1].text == "Gruss winkt")
wave.waving = false
visible = nameplates({wave, near}, font, 560, 420)
assert(#visible == 1 and visible[1].text == "Nah")
