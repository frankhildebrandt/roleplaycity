local Motion = {}
local sin, cos, min, max = math.sin, math.cos, math.min, math.max

function Motion.expression(player, time)
    local cycle = (time + player.id * 1.73) % (3.2 + player.id % 5 * 0.41)
    local blink = max(0, 1 - math.abs(cycle - 0.11) / 0.095)
    local speech = min(1, max(0, (player.level or 0) - 0.004) * 8)
    return blink, speech
end

function Motion.eyeHeight(body, seated)
    return (body == 1 and 1.70 or 1.59) - (seated and (body == 1 and 0.41 or 0.34) or 0)
end

local function arm(pose, side, sign, stride, wave, seated, timer, restAngle)
    local lift = 1 - wave
    local pitch = -(sign * stride + 0.1) * lift + 0.35 * seated
    local roll = sign * (0.74 * wave - restAngle * lift)
    pose:rotate("upperarm_" .. side, pitch, 0, roll)
    local swing = wave * (1.45 + 0.31 * sin(timer * 13))
    pose:rotate("lowerarm_" .. side, -0.65 + 1.33 * wave + 1.05 * seated, 0, sign * swing)
    pose:rotate("hand_" .. side, -0.06, -sign * wave * 0.28, sign * 0.05 * wave)
end

local function leg(pose, side, sign, stride, lift, seated)
    local pitch = seated and 1.42 or sign * stride + 0.18 * lift
    local knee = seated and -1.42 or -0.72 * lift
    pose:rotate("thigh_" .. side, pitch, 0, -sign * 0.045)
    pose:rotate("calf_" .. side, knee, 0, 0)
    pose:rotate("foot_" .. side, -(pitch + knee) * 0.65, -sign * 0.08, 0)
end

function Motion.apply(pose, player, body, time)
    local state, phase = player.state, player.phase
    local speed = min(1, player.speed / 4.7)
    local stride = sin(phase) * speed * 0.57
    local wave = max(0, min(1, state.wave * 5, (2 - state.wave) * 5))
    local rest = state.sitting and 1 or 0
    local breath = sin(time * 1.85 + player.id * 1.9)
    pose:rotate("spine_03", 0.08 * speed + 0.01 * breath, -0.11 * stride, 0)
    pose:rotate("head", -0.045 * speed - 0.011 * breath, 0.08 * stride, 0.012 * breath)
    local restAngle = body == 1 and 0.51 or 0.46
    arm(pose, "l", -1, stride, wave, rest * (1 - wave), state.wave, restAngle)
    arm(pose, "r", 1, stride, 0, rest, 0, restAngle)
    leg(pose, "l", -1, stride, max(0, -cos(phase)) * speed, state.sitting)
    leg(pose, "r", 1, stride, max(0, cos(phase)) * speed, state.sitting)
    if state.sitting then return body == 1 and -0.41 or -0.34 end
    return -0.044 * speed * cos(phase)^2
end

return Motion
