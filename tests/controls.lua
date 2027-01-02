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
for letter, action in pairs({E = "use", G = "wave", R = "voice", M = "map", C = "camera", H = "help",
    K = "editor", I = "phone", P = "sheet", T = "tablet", F = "take", L = "latch", X = "cancel"}) do
    down = {[string.byte(letter)] = true}
    read()
    assert(table.remove(actions) == action)
end
down = {[string.byte("K")] = true, [key.shift] = true}
for _, sample in ipairs({{12008, 3, "vest"}, {12008, 8, "editor"}, {-66, 3, "editor"}}) do
    controls(camera, 1 / 60, dispatch, {z = sample[1], state = {duty = sample[2]}})
    assert(table.remove(actions) == sample[3])
end
-- At the wheel, the space bar is the handbrake and shift the nitrous oxide. On foot they jump and run.
for _, driving in ipairs({true, false}) do
    down = {[string.byte("W")] = true, [key.space] = true}
    local _, ahead, hand, _, boost = controls(camera, 1 / 60, dispatch, {x = 0, z = 0, state = {car = driving and 1 or nil}})
    assert(ahead == -1 and hand == driving and not boost and table.remove(actions) == (not driving and "jump" or nil))
    down = {[string.byte("W")] = true, [key.shift] = true}
    _, ahead, hand, _, boost = controls(camera, 1 / 60, dispatch, {x = 0, z = 0, state = {car = driving and 1 or nil}})
    assert(ahead == -1 and hand == not driving and (boost or false) == driving and #actions == 0)
end
-- Whoever sits or lies has no use for a jump. The bar steps through the poses there, with shift backwards.
local Postures = require("games.linden.postures")
local sofa = {kind = "seat", has = {front = true, far = true, back = true, deep = true, wide = true}}
local support, seated = Postures.support, Game.spawn(1, "Nora")
seated.state.sitting = true
Postures.support = function() return sofa end
for _, sample in ipairs({{nil, false, "pose:4"}, {4, false, "pose:5"}, {5, true, "pose:4"}, {4, true, "pose:0"}}) do
    down, seated.state.pose = {[key.space] = true, [key.shift] = sample[2]}, sample[1]
    controls(camera, 1 / 60, dispatch, seated, nil, {world = world, me = seated})
    assert(table.remove(actions) == sample[3] and #actions == 0)
end
Postures.support = support
down = {[string.byte("X")] = true, [key.shift] = true}
read()
assert(table.remove(actions) == "fall")
-- At the wheel E serves the car, F leaves it and the Z of a German keyboard turns the ignition. Beside a car F gets in.
-- At the wheel Z belongs to the engine. Passengers and somebody tied up keep the way to "Stopp".
for _, sample in ipairs({{"ignition"}, {"police", 2}, {"police", nil, 1}}) do
    local action, place, tie = sample[1], sample[2], sample[3]
    down, actions = {[string.byte("Y")] = true}, {}
    controls(camera, 1 / 60, dispatch, {x = 0, z = 0, state = {car = 1, seat = place, tie = tie, cuffs = tie and 2}})
    assert(#actions == 1 and actions[1] == action, action)
end
down, actions = {}, {}
local driver = {id = 1, x = 0, z = 0, state = {car = 1}}
local parked = {vehicles = {list = {{driver = 1}}, nearest = function() return true end}}
for letter, action in pairs({E = "service", F = "ride", Y = "ignition"}) do
    down = {[string.byte(letter)] = true}
    controls(camera, 1 / 60, dispatch, driver, nil, {world = parked, me = driver})
    assert(table.remove(actions) == action, letter)
end
down, driver.state = {[string.byte("F")] = true}, {}
for _, fleet in ipairs({parked.vehicles, {list = {}, nearest = function() end}}) do
    controls(camera, 1 / 60, dispatch, driver, nil, {world = {vehicles = fleet, grid = World.new(Game.layout).grid}, me = driver})
    assert(table.remove(actions) == (fleet == parked.vehicles and "ride" or "take"))
end
down = {[key.tab] = true, [string.byte("V")] = true, [string.byte("W")] = true}
x, z, run, talk = read()
assert(table.remove(actions) == "pockets" and x == 0 and z == 0 and not run and not talk)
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
assert(not camera.inside and world:trace({x = me.x, y = camera.eye.y, z = me.z}, camera.eye) == 1, "The view leaves the café")
me.yaw = 0
Game.action(world, me, {me, neighbor}, "wave")
assert(me.yaw == 0, "A closed door must block eye contact")
