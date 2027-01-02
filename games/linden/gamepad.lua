local Dance = require("games.linden.gestures.dance")
local Layouts = require("games.linden.gamepad.layouts")
local Rumble = require("games.linden.gamepad.rumble")
local Signals = require("games.linden.gamepad.signals")
local Routes = require("games.linden.klint.transit.routes")
local Surrender = require("games.linden.robbery.surrender")
local Gamepad = {hands = true}
local abs, max, min, pi, sqrt = math.abs, math.max, math.min, math.pi, math.sqrt
local idle, edge, steady = 0.17, 0.97, 0.45

-- Tests and the reference renderer run without the native module.
local function device()
    return rawget(_G, "pad")
end

function Gamepad.used()
    local pad = device()
    return pad and pad.used() or false
end

-- A stick rests a little off its centre and never quite reaches its rim. Everything between counts in full.
function Gamepad.stick(side)
    local pad = device()
    if not pad or not window.focused() then return 0, 0 end
    local x, y = pad.axis(side .. "x"), pad.axis(side .. "y")
    local length = sqrt(x*x + y*y)
    if length < idle then return 0, 0 end
    local reach = min(1, (length - idle) / (edge - idle))
    return x / length * reach, y / length * reach
end

local function trigger(side)
    local pad = device()
    if not pad or not window.focused() then return 0 end
    return min(1, max(0, (pad.axis(side .. "trigger") - 0.04) / 0.92))
end

-- Steering and pedals: right and forward from -1 to 1. Small movements of the stick turn the wheel only a little.
function Gamepad.wheel()
    local x = Gamepad.stick("left")
    return x * (0.45 + 0.55 * abs(x)), trigger("right") - trigger("left")
end

-- Look around with the right stick, slower while a weapon is raised. At the wheel the view returns
-- behind the car once the stick rests.
function Gamepad.look(camera, dt, driving)
    local x, y = Gamepad.stick("right")
    if x ~= 0 or y ~= 0 then
        local speed = (camera.sensitivity or 0.004) / 0.004 * (camera.aim and steady or 1)
        camera.rested = 0
        camera:look(x * abs(x) * 3.2 * speed * dt, y * abs(y) * 1.7 * speed * (camera.inverted and -1 or 1) * dt, 0)
    elseif driving and camera.driverYaw and Gamepad.used() then
        camera.rested = (camera.rested or 0) + dt
        if camera.rested < 0.9 then return end
        local gap = (-camera.driverYaw + (camera.swing or 0) - camera.yaw + pi) % (2 * pi) - pi
        camera:look(gap * (1 - math.exp(-3 * dt)), 0, 0)
    end
end

-- In a menu the left stick moves the pointer and the right one scrolls.
local function menu(dt)
    local x, y = Gamepad.stick("left")
    if x ~= 0 or y ~= 0 then
        local w, h = window.size()
        local u, v = input.position()
        local speed = 1.1 * h * dt * sqrt(x*x + y*y)
        input.point(max(0, min(w - 1, u + x * speed)), max(0, min(h - 1, v + y * speed)))
        Gamepad.pointing = true
    end
    local _, scroll = Gamepad.stick("right")
    if scroll ~= 0 then input.scroll(-scroll * abs(scroll) * 14 * dt) end
end

-- What somebody on foot can do with the pad. Whoever dances has no weapon in the hands. A drawn one comes before the
-- bus stop, so it can always be put away.
function Gamepad.stance(player)
    if Dance.current(player.state) then return "dance" end
    if player.state.aim then return "aim" end
    if player.state.weapon then return "armed" end
    if player.state.tie or Surrender.raised(player.state) then return "bound" end
    return Routes.near(player) and "stop" or "foot"
end

-- Call once per frame before anybody reads the keys. The layout holds from the next frame on.
function Gamepad.update(mode, car, dt)
    local pad = device()
    if not pad then return end
    if mode == "menu" and window.focused() then menu(dt) end
    for _, name in ipairs({"dpup", "dpdown", "dpleft", "dpright"}) do
        if pad.pressed(name) then Gamepad.pointing = false end
    end
    if mode ~= "menu" then Gamepad.pointing = false end
    local layout = mode == "menu" and Gamepad.pointing and Layouts.pointer or Layouts[mode]
    if layout ~= Gamepad.layout then
        Gamepad.layout = layout
        pad.layout(layout)
    end
    Gamepad.signal = Signals.read(pad, mode == "wheel", dt)
    Rumble.feel(pad, mode == "wheel" and Gamepad.hands and pad.used() and car, dt)
end

return Gamepad
