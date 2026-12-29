local Pose = require("games.linden.character.interactions.pose")
local sin, pi, min = math.sin, math.pi, math.min
local pulse = Pose.pulse

-- Two walking steps bring the bodies together. Each foot returns to its own starting point.
local function advance(t, duration, distance, right)
    local delay = right and 0 or 0.36
    local phase = pulse(t, 0.1+delay, 0.46+delay, duration-0.58-delay, duration-0.22-delay)
    return distance*phase, min(0.054, 0.45*distance)*sin(pi*phase)
end

-- Lead right, close, return left, close. The partner mirrors those steps on the same beats.
local function dance(t, sign, right)
    local beat = (t-0.85)/0.9 % 4
    local first = right == (sign == 1)
    local out = first and 0 or 1
    local back = first and 3 or 2
    local phase = pulse(beat, out, out+0.94, back, back+0.94)
    return sign*0.112*phase, 0.043*sin(pi*phase)
end

-- Move just the displayed skeleton. Re-solve both legs against the planted soles after shifting weight.
return function(frame, t, duration, distance, dip, sign)
    local m = frame.m
    local gait, scale = m.gait, m.scale
    local across, front = {}, {}
    local dancing = sign and t >= 0.85 and t < 8.05
    for i, foot in ipairs(gait.feet) do
        local step, lift = advance(t, duration, distance, foot.sign == 1)
        local side, rise = 0, 0
        if dancing then side, rise = dance(t, sign, foot.sign == 1) end
        front[i], across[i] = step, side
        local ankle = foot.ankle
        if gait.terrain then
            local before = gait:ground(ankle.x, ankle.z, ankle.yaw, foot)
            local after = gait:ground(ankle.x + side/scale, ankle.z - step/scale, ankle.yaw, foot)
            lift = lift + (after-before)*scale
        end
        ankle.y = ankle.y + (lift+rise)/scale
    end
    local side, step = (across[1]+across[2])/2, (front[1]+front[2])/2
    local stride = front[1]-front[2]
    side = side + stride*0.12
    if dancing then side = side - sign*0.031*sin((t-0.85)*pi/0.9) end
    m.x = m.x - frame.fz*side + frame.fx*step
    m.z = m.z + frame.fx*side + frame.fz*step
    for i, foot in ipairs(gait.feet) do
        local a = foot.ankle
        a.x, a.z = a.x + (across[i]-side)/scale, a.z + (step-front[i])/scale
    end
    gait.offset = gait.offset - (dip + 0.22*stride^2)/scale
    m.offset = gait.offset*scale
    gait:solve()
end
