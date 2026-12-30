local KCPD = require("games.linden.duty.kcpd")
local Shortcuts = require("games.linden.economy.shortcuts")

local function axis(positive, negative)
    return (input.down(positive) and 1 or 0) - (input.down(negative) and 1 or 0)
end

local function pressed(letter)
    return input.pressed(string.byte(letter))
end

local function read(camera, dt, dispatch, me, inbox)
    if not window.focused() then return 0, 0, false, false end
    local screen
    if input.pressed(key.f2) or pressed("P") then screen = "phone"
    elseif input.pressed(key.f4) or pressed("T") then screen = "tablet"
    elseif input.pressed(key.tab) then screen = "map"
    elseif input.pressed(key.f1) or pressed("H") then screen = "help"
    elseif input.pressed(key.f3) or pressed("O") then screen = "settings"
    elseif pressed("F") and me and me.state and me.state.car then screen = "service"
    elseif pressed("E") and require("games.linden.klint.kcpd.lift").inside(me) then screen = "elevator"
    elseif pressed("N") and require("games.linden.klint.transit.routes").near(me) then screen = "bus"
    elseif pressed("J") then screen = "gestures"
    elseif pressed("I") then screen = "sheet"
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

    if pressed("E") then dispatch("use") end
    if pressed("F") then
        dispatch(require("games.linden.klint.kcpd.access").near(me) and "lock"
            or require("games.linden.klint.kcpd.lobby.loudspeaker").near(me) and (input.down(key.shift) and "talk" or "listen") or "take")
    end
    if pressed("Q") then dispatch("rotate") end
    if pressed("U") then dispatch("watch") end
    if pressed("X") then dispatch("fall") end
    local flying = inbox and inbox.admin and inbox.admin.mode ~= "off"
    local swimming = me and me.state and me.state.depth
    if not flying and not swimming and input.pressed(key.space) then dispatch("jump") end
    if pressed("G") then dispatch("wave") end
    if pressed("R") then dispatch("voice") end
    if pressed("M") then dispatch("mute") end
    if pressed("B") then dispatch("microphone") end
    if pressed("L") then dispatch("capture") end
    if pressed("C") then dispatch("camera") end

    local forward = axis(string.byte("W"), string.byte("S"))
    if me and me.state and me.state.climb then return 0, -forward, false, input.down(string.byte("V")) end
    local right = axis(string.byte("D"), string.byte("A"))
    if me and me.state and me.state.car then
        if pressed("N") then dispatch("app roof") end
        return right, -forward, input.down(key.shift), input.down(string.byte("V"))
    end
    Shortcuts.control(me, inbox, dispatch)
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
