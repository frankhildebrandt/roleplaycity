local controls = require("games.linden.controls")
local Game = require("games.linden")
local World = require("engine.world")
local Camera = require("engine.client.camera")
local camera, world = Camera.new(), World.new(Game.layout)
local down, actions = {}, {}
local function dispatch(action) actions[#actions + 1] = action end
local function read(me) return controls(camera, 1 / 60, dispatch, me) end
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
for letter, action in pairs({E = "use", G = "wave", R = "voice", M = "mute", C = "camera", H = "help",
    K = "editor", P = "phone", T = "tablet", F = "take", Q = "rotate"}) do
    down = {[string.byte(letter)] = true}
    read()
    assert(table.remove(actions) == action)
end
local rider = {state = {car = 1, seat = 2}}
for letter, action in pairs({E = "use", F = "window", Q = "seat", ["1"] = "seat:1", ["9"] = "seat:9"}) do
    down = {[string.byte(letter)] = true}
    read(rider)
    assert(table.remove(actions) == action)
end
down = {[key.shift] = true}
for letter in ("WDVKN"):gmatch(".") do down[string.byte(letter)] = true end
x, z, run, talk = read(rider)
assert(x == 0 and z == 0 and not run and talk and #actions == 0)
rider.state.seat = 1
read(rider)
assert(table.remove(actions) == "garage")
down[string.byte("K")] = nil
x, z, run, talk = read(rider)
assert(x == 1 and z == -1 and run and talk and table.remove(actions) == "app roof")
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
