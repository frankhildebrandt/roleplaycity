local function axis(positive, negative)
    return (input.down(positive) and 1 or 0) - (input.down(negative) and 1 or 0)
end

local function pressed(letter)
    return input.pressed(string.byte(letter))
end

local function read(camera, dt, dispatch)
    if not window.focused() then return 0, 0, false, false end
    local screen
    if input.pressed(key.f2) or pressed("P") then screen = "phone"
    elseif input.pressed(key.f4) or pressed("T") then screen = "tablet"
    elseif input.pressed(key.tab) then screen = "map"
    elseif input.pressed(key.f1) or pressed("H") then screen = "help"
    elseif pressed("K") then screen = "editor" end
    if screen then
        dispatch(screen)
        return 0, 0, false, false
    end
    local dx, dy = input.delta()
    local drag = input.mouse(1)
    camera:look(axis(key.right, key.left) * dt * 2.2 + (drag and dx * 0.004 or 0),
                axis(key.down, key.up) * dt * 1.2 + (drag and dy * 0.004 or 0), input.wheel())

    if pressed("E") then dispatch("use") end
    if pressed("G") then dispatch("wave") end
    if pressed("R") then dispatch("voice") end
    if pressed("M") then dispatch("mute") end
    if pressed("C") then dispatch("camera") end

    local forward = axis(string.byte("W"), string.byte("S"))
    local right = axis(string.byte("D"), string.byte("A"))
    local length = math.max(1, math.sqrt(forward^2 + right^2))
    local c, s = math.cos(camera.yaw), math.sin(camera.yaw)
    return (forward * s + right * c) / length, (-forward * c + right * s) / length,
           input.down(key.shift), not camera.onBreak and input.down(string.byte("V"))
end

return read
