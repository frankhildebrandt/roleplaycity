local function axis(positive, negative)
    return (input.down(positive) and 1 or 0) - (input.down(negative) and 1 or 0)
end

local function pressed(letter)
    return input.pressed(string.byte(letter))
end

local function read(camera, dt, dispatch, me)
    if not window.focused() then return 0, 0, false, false end
    local aboard = me and me.state and me.state.car
    local passenger = aboard and (me.state.seat or 1) ~= 1
    local screen
    if input.pressed(key.f2) or pressed("P") then screen = "phone"
    elseif input.pressed(key.f4) or pressed("T") then screen = "tablet"
    elseif input.pressed(key.tab) then screen = "map"
    elseif input.pressed(key.f1) or pressed("H") then screen = "help"
    elseif input.pressed(key.f3) or pressed("O") then screen = "settings"
    elseif pressed("J") then screen = "gestures"
    elseif pressed("I") then screen = "sheet"
    elseif pressed("K") and not passenger then screen = aboard and "garage" or "editor" end
    if screen then
        dispatch(screen)
        return 0, 0, false, false
    end
    local dx, dy = input.delta()
    local drag = camera:drag()
    local speed = camera.sensitivity or 0.004
    camera:look(axis(key.right, key.left) * dt * 2.2 + (drag and dx * speed or 0),
                axis(key.down, key.up) * dt * 1.2 + (drag and dy * speed * (camera.inverted and -1 or 1) or 0),
                input.wheel())

    if pressed("E") then dispatch("use") end
    if pressed("F") then dispatch(aboard and "window" or "take") end
    if pressed("Q") then dispatch(aboard and "seat" or "rotate") end
    if pressed("U") then dispatch("watch") end
    if pressed("X") then dispatch("fall") end
    if input.pressed(key.space) then dispatch("jump") end
    if pressed("G") then dispatch("wave") end
    if pressed("R") then dispatch("voice") end
    if pressed("M") then dispatch("mute") end
    if pressed("B") then dispatch("microphone") end
    if pressed("L") then dispatch("capture") end
    if pressed("C") then dispatch("camera") end

    local forward = axis(string.byte("W"), string.byte("S"))
    if me and me.state and me.state.climb then return 0, -forward, false, input.down(string.byte("V")) end
    local right = axis(string.byte("D"), string.byte("A"))
    if aboard then
        for i = 1, 9 do
            if input.pressed(string.byte("0")+i) then dispatch("seat:" .. i) break end
        end
        if passenger then return 0, 0, false, input.down(string.byte("V")) end
        if pressed("N") then dispatch("app roof") end
        return right, -forward, input.down(key.shift), input.down(string.byte("V"))
    end
    local length = math.max(1, math.sqrt(forward^2 + right^2))
    local c, s = math.cos(camera.yaw), math.sin(camera.yaw)
    return (forward * s + right * c) / length, (-forward * c + right * s) / length,
           input.down(key.shift), input.down(string.byte("V")), input.down(key.ctrl)
end

return read
