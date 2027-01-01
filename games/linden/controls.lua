local KCPD = require("games.linden.duty.kcpd")
local Gamepad = require("games.linden.gamepad")
local Shortcuts = require("games.linden.economy.shortcuts")
local Combat = require("games.linden.combat.control")
local Postures = require("games.linden.postures")
local Choice = require("games.linden.postures.choice")
local front = require("games.linden.ground.front")
local Numbers = require("games.linden.aid.litter.numbers")
local Reach = require("games.linden.aid.reach")

local function axis(positive, negative)
    return (input.down(positive) and 1 or 0) - (input.down(negative) and 1 or 0)
end

local function within(value)
    return math.max(-1, math.min(1, value))
end

-- Keys and sticks add up, so nobody has to choose a device. At the wheel the triggers are the pedals.
local function direction(driving)
    local right, forward = axis(string.byte("D"), string.byte("A")), axis(string.byte("W"), string.byte("S"))
    local x, y = Gamepad.stick("left")
    if driving then x, y = Gamepad.wheel() else y = -y end
    return within(right + x), within(forward + y)
end

local function pressed(letter)
    return input.pressed(string.byte(letter))
end

-- F ends first aid that is under way. At the loudspeaker it listens, with shift it talks. A stretcher in the hands is put
-- down. Then it helps somebody hurt. Without any of that it picks up the bag in front, gets into a car within reach or
-- out of the own one, and otherwise picks up or puts down a thing. Without a free hand the car comes before the bag.
local function handle(me, view)
    local state = me and me.state
    local aid = view and view.inbox and view.inbox.aid
    if aid and not aid.patient then return "cancel" end
    if state and state.car then return "ride" end
    local deed = view and view.world and view.me and require("games.linden.jobs.hands").at(view.world, view.me, view.inbox)
    if deed == "speaker" then return input.down(key.shift) and "talk" or "listen" end
    if deed then return deed end
    if state and Numbers.pushing(state) then return "take" end
    local patient = state and view and view.world and view.players and Reach.find(view.world, me, view.players)
    if patient then return "app aid look " .. patient.id end
    local bag, room
    if state and view then bag, room = front(view.world, me, view.inbox) end
    local lift = bag and "app econ lift " .. bag.key
    if room then return lift end
    local fleet = state and view and view.world and view.world.vehicles
    return fleet and fleet:nearest(me) and "ride" or lift or "take"
end

-- E takes the lift and opens the service of the own car at a standstill. Anywhere else it uses what is there.
local function serve(me, view)
    if require("games.linden.klint.kcpd.lift").inside(me) then return "elevator" end
    local car = me and me.state and me.state.car and view and view.world.vehicles.list[me.state.car]
    return car and car.driver == me.id and "service"
end

-- Jump on foot. Whoever sits or lies changes to the next pose, with shift to the one before.
local function leap(me, view)
    if not (me and me.state and view and view.world and Postures.kind(me.state)) then return "jump" end
    return Choice.step(view.world, me, input.down(key.shift) and -1 or 1)
end

-- Beside the stretcher in the ambulance F is taken by the door, so E examines who lies there.
local function attend(me, view)
    if not (me and me.state and me.state.car and view and view.world and view.players) then return end
    local patient = not (view.inbox and view.inbox.aid) and Reach.find(view.world, me, view.players)
    return patient and "app aid look " .. patient.id
end

local function read(camera, dt, dispatch, me, inbox, view)
    if not window.focused() then return 0, 0, false, false end
    local screen
    if input.pressed(key.f2) or pressed("I") then screen = "phone"
    elseif input.pressed(key.f4) or pressed("T") then screen = "tablet"
    elseif pressed("M") then screen = "map"
    elseif input.pressed(key.f1) or pressed("H") then screen = "help"
    elseif input.pressed(key.f3) or pressed("O") then screen = "settings"
    elseif pressed("E") and serve(me, view) then screen = serve(me, view)
    elseif pressed("N") and require("games.linden.klint.transit.routes").near(me) then screen = "bus"
    elseif pressed("J") then screen = "gestures"
    elseif pressed("P") then screen = "sheet"
    elseif input.pressed(key.tab) then screen = "pockets"
    elseif pressed("K") then
        if me and me.state and me.state.car then screen = "garage"
        elseif me and me.state and KCPD.kit(me) and input.down(key.shift) then screen = "vest"
        else screen = "editor" end
    end
    if screen then
        dispatch(screen)
        return 0, 0, false, false
    end
    camera:orbit(dt)
    Gamepad.look(camera, dt, me and me.state and me.state.car)

    if pressed("E") and not (me and me.boarding) then dispatch(attend(me, view) or "use") end
    if pressed("F") and not (me and me.boarding) then dispatch(handle(me, view)) end
    if pressed("Q") then dispatch("rotate") end
    if pressed("U") then dispatch("watch") end
    if pressed("X") then dispatch(input.down(key.shift) and "fall" or "cancel") end
    if pressed("L") then dispatch("latch") end
    local flying = inbox and inbox.admin and inbox.admin.mode ~= "off"
    local swimming, driving = me and me.state and me.state.depth, me and me.state and me.state.car
    if not flying and not swimming and not driving and input.pressed(key.space) then dispatch(leap(me, view)) end
    if pressed("G") then dispatch("wave") end
    if pressed("R") then dispatch("voice") end
    if input.pressed(key.f8) then dispatch("mute") end
    if pressed("B") then dispatch("microphone") end
    if input.pressed(key.f7) then dispatch("capture") end
    if pressed("C") then dispatch("camera") end

    if me and me.boarding then return 0, 0, false, input.down(string.byte("V")) end
    local right, forward = direction(driving)
    if me and me.state and me.state.climb then return 0, -forward, false, input.down(string.byte("V")) end
    -- At the wheel, the space bar pulls the handbrake and shift opens the nitrous oxide. The codes follow a US keyboard,
    -- whose Y is the Z of a German one.
    if driving then
        if pressed("Y") then dispatch("ignition") end
        if pressed("N") then dispatch("app roof") end
        for choice = 1, 3 do
            if input.pressed(string.byte("0") + choice) then dispatch("app signal " .. choice) end
        end
        if Gamepad.signal then dispatch("app signal " .. Gamepad.signal) end
        return right, -forward, input.down(key.space), input.down(string.byte("V")), input.down(key.shift)
    end
    Shortcuts.control(me, inbox, dispatch)
    Combat.update(camera, me, dispatch)
    local length = math.max(1, math.sqrt(forward^2 + right^2))
    local c, s = math.cos(camera.yaw), math.sin(camera.yaw)
    local run, control = input.down(key.shift), input.down(key.ctrl)
    if flying then
        if not run then length = length * 2.5 end
        run = input.down(key.space)
    elseif swimming then
        local up = input.down(key.space)
        run, control = up or (run and not control), up or control
    end
    return (forward * s + right * c) / length, (-forward * c + right * s) / length,
           run, input.down(string.byte("V")), control
end

return read
