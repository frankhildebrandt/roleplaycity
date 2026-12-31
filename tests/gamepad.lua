-- Stand in for the native module and the window.
local sticks, pressed, layouts, rumbles, used = {}, {}, {}, {}, true
local saved = {pad = rawget(_G, "pad"), window = rawget(_G, "window"), input = rawget(_G, "input"), key = rawget(_G, "key")}
local focused, moved, scrolled = true, nil, 0
local down = {}
rawset(_G, "key", setmetatable({shift = 340, ctrl = 341, tab = 258, enter = 257, escape = 256, space = 32,
                                up = 265, down = 264, left = 263, right = 262}, {__index = function(t, k) t[k] = 900 + #k return t[k] end}))
rawset(_G, "pad", {
    click = -1, aim = -2, used = function() return used end, axis = function(name) return sticks[name] or 0 end,
    pressed = function(name) return pressed[name] or false end,
    layout = function(keys) layouts[#layouts + 1] = keys end,
    rumble = function(low, high, ms) rumbles[#rumbles + 1] = {low, high, ms} end,
})
rawset(_G, "window", {focused = function() return focused end, size = function() return 1280, 800 end})
rawset(_G, "input", {
    down = function(code) return down[code] or false end, pressed = function() return false end,
    position = function() return 640, 400 end, point = function(x, y) moved = {x, y} end,
    scroll = function(n) scrolled = scrolled + n end,
})
for _, name in ipairs({"games.linden.gamepad", "games.linden.gamepad.layouts", "games.linden.controls"}) do package.loaded[name] = nil end
local Gamepad = require("games.linden.gamepad")
local controls = require("games.linden.controls")
local Drive = require("games.linden.vehicles.drive")
local Protocol = require("engine.protocol")
local Range = require("tests.driving_range")
local function close(a, b, e) return math.abs(a - b) < (e or 1e-6) end

-- A stick at rest is silent, and its rim counts in full in every direction.
sticks.leftx, sticks.lefty = 0.1, -0.1
local x, y = Gamepad.stick("left")
assert(x == 0 and y == 0)
for turn = 0, 7 do
    local a = turn * math.pi / 4
    sticks.leftx, sticks.lefty = math.cos(a), math.sin(a)
    x, y = Gamepad.stick("left")
    assert(close(x, math.cos(a)) and close(y, math.sin(a)))
end
focused = false
assert(Gamepad.stick("left") == 0)
focused = true

-- The buttons follow what the player is doing, and only a change reaches the native side.
local car = Range.car(3, 0)
Gamepad.update("foot", nil, 0.02)
Gamepad.update("foot", nil, 0.02)
assert(#layouts == 1 and layouts[1].a == key.space and layouts[1].x == string.byte("E") and layouts[1].righttrigger == key.shift)
Gamepad.update("wheel", car, 0.02)
assert(#layouts == 2 and layouts[2].rightshoulder == key.shift and not layouts[2].righttrigger)
sticks.leftx, sticks.lefty, sticks.righty = 0, 0, 0
Gamepad.update("menu", nil, 0.02)
assert(layouts[3].a == key.enter and layouts[3].b == key.escape and not moved)
sticks.leftx = 1
Gamepad.update("menu", nil, 0.02)
assert(moved and moved[1] > 640 and moved[2] == 400 and layouts[4].a == -1, "The stick points and A clicks")
sticks.leftx, pressed.dpup = 0, true
Gamepad.update("menu", nil, 0.02)
assert(layouts[5].a == key.enter, "The arrows bring the selection back")
pressed.dpup, sticks.righty = false, 1
Gamepad.update("menu", nil, 0.02)
assert(scrolled < 0)
sticks.righty = 0

-- Half a trigger is half the pedal, and keys still work beside the sticks.
local camera = {yaw = 0, driverYaw = 0, orbit = function() end, look = function(self, turn) self.yaw = self.yaw + turn end}
local me = {state = {car = 1}}
local function drive()
    local a, b, run, _, control = controls(camera, 0.02, function() end, me)
    return Protocol.readMove(Protocol.move(a, b, run, control))
end
sticks.righttrigger, sticks.leftx = 0.5, 0
local half = drive()
assert(-half.z > 0.4 and -half.z < 0.6 and half.x == 0)
sticks.righttrigger, sticks.leftx = 1, 1
local full = drive()
assert(close(full.x, -full.z, 0.01) and full.x > 0.7)
sticks.righttrigger, sticks.leftx, down[string.byte("W")] = 0, 0, true
assert(close(drive().z, -1))
down[string.byte("W")] = nil

-- The car follows the travel of trigger and stick.
local function sprint(pedal)
    local range, one = Range.new(), Range.car(3)
    Range.run(range, one, {right = 0, forward = pedal}, 4)
    return one.speed
end
assert(sprint(0.4) > 1 and sprint(0.4) < 0.75 * sprint(1))
local function halt(pedal)
    local range, one, way = Range.new(), Range.car(3, 25), 0
    while one.speed > 0.5 and way < 400 do
        Drive.step(range, one, {right = 0, forward = -pedal}, 1/60)
        way = way + one.speed / 60
    end
    return way
end
assert(halt(0.35) > 1.4 * halt(1), "Soft and hard braking")

-- A drawn weapon takes over the left trigger, a raised one the right trigger too. A bus stop only borrows an arrow.
local Routes = require("games.linden.klint.transit.routes")
local stop = Routes.points[1].arrival
local walker = {x = 0, z = 0, state = {}}
local function button(name)
    Gamepad.update(Gamepad.stance(walker), nil, 0.02)
    return layouts[#layouts][name]
end
assert(button("dpright") == string.byte("0") and button("lefttrigger") == key.ctrl)
walker.x, walker.z = stop.x, stop.z
assert(button("dpright") == string.byte("N"))
walker.state.weapon = 4
assert(button("dpright") == string.byte("0") and button("lefttrigger") == pad.aim and button("righttrigger") == key.shift)
walker.state.aim = 0
assert(button("lefttrigger") == pad.aim and button("righttrigger") == pad.click and button("leftstick") == key.ctrl)

-- A raised weapon slows the view down.
local function turned(aim)
    camera.yaw, camera.aim, sticks.rightx = 0, aim, 1
    Gamepad.look(camera, 0.1)
    sticks.rightx, camera.aim = 0, nil
    return camera.yaw
end
assert(turned({}) < 0.6 * turned() and turned({}) > 0)

-- One stick switches its indicator, both the hazard lights, also if one of them comes a little later.
local function signals(...)
    local sent = {}
    for _, names in ipairs({...}) do
        for name in pairs(pressed) do pressed[name] = nil end
        for name in names:gmatch("%a+") do pressed[name] = true end
        Gamepad.update("wheel", car, 0.05)
        controls(camera, 0.05, function(message) sent[#sent + 1] = message end, me)
    end
    pressed.leftstick, pressed.rightstick = nil, nil
    return table.concat(sent, ",")
end
assert(signals("leftstick", "", "", "", "", "") == "app signal 1")
assert(signals("rightstick", "", "", "", "", "") == "app signal 2")
assert(signals("leftstick rightstick", "", "", "", "") == "app signal 3")
assert(signals("rightstick", "", "leftstick", "", "", "", "") == "app signal 3")
assert(signals("leftstick") == "")
Gamepad.update("menu", nil, 0.05)
assert(signals("", "", "", "") == "", "A menu drops a press that still waits")

-- The view returns behind the car, but not while somebody looks around.
camera.yaw, sticks.rightx = 1, 0.8
Gamepad.look(camera, 0.1, true)
assert(camera.yaw > 1)
sticks.rightx = 0
for _ = 1, 8 do Gamepad.look(camera, 0.1, true) end
assert(camera.yaw > 1, "It waits a moment")
for _ = 1, 40 do Gamepad.look(camera, 0.1, true) end
assert(math.abs(camera.yaw) < 0.05)

-- A crash is felt, quiet driving is not, and the setting switches it off.
rumbles = {}
car.speed = 20
for _ = 1, 20 do Gamepad.update("wheel", car, 0.02) end
assert(#rumbles == 0)
car.speed, car.damage = 6, 0.2
for _ = 1, 5 do Gamepad.update("wheel", car, 0.02) end
assert(#rumbles > 0 and rumbles[1][1] > 0.6)
Gamepad.hands = false
rumbles = {}
Gamepad.update("wheel", car, 0.02)
assert(#rumbles == 1 and rumbles[1][1] == 0)
Gamepad.hands = true

for name, value in pairs(saved) do rawset(_G, name, value) end
for _, name in ipairs({"games.linden.gamepad", "games.linden.gamepad.layouts", "games.linden.controls"}) do package.loaded[name] = nil end
for _, name in ipairs({"pad", "window", "input", "key"}) do rawset(_G, name, saved[name]) end
print("PASS gamepad | sticks, triggers, layouts, weapons, indicators, pointer, view and vibration")
