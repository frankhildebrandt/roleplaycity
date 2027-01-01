local Plan = require("games.linden.walkways.plan")
local grab = require("games.linden.character.animation.grab")
local ease = require("games.linden.character.interactions.pose").ease
local sin, cos, pi, min, max = math.sin, math.cos, math.pi, math.min, math.max
local close = {1.10, 1.18, 1.26, 1.33, -0.035, -0.1, 0.26, -0.38, 0.95}
local reach = Plan.anchor - Plan.ladder

local function mix(a, b, t)
    return a + (b - a)*t
end

-- Step backwards over the sill one foot at a time. The same footprints lead back onto the deck.
local function crossing(i, v)
    local t = i == 1 and ease(v, -0.29, 0.09) or ease(v, 0.09, 0.48)
    local start = i == 1 and -0.57 or -0.33
    local front = v - mix(start, Plan.ladder, t)
    return max(-0.15, front), 0.022*t + 0.21*sin(pi*t)
end

-- Keep one foot planted while the other clears the next two rungs. The last step closes both feet.
local function foot(motion, site, i, start, t, lift, weight, v)
    local gait, scale = motion.gait, motion.scale
    local sole = gait.feet[i]
    local first, last = min(site.rungs, start), min(site.rungs, start + 2)
    local y = mix(first, last, t)*Plan.pitch
    local swing = first == last and 0 or sin(pi*t)
    local front = (first == 0 and mix(0.16, reach, t) or reach) - 0.12*swing
    local over = 0.022*min(1, y/Plan.pitch) + 0.044*swing
    if v then front, over = crossing(i, v) end
    local a = sole.ankle
    a.x = mix(a.x, sole.sign*0.15/scale, weight)
    a.z = mix(a.z, sole.front - front/scale, weight)
    a.y = mix(a.y, sole.height + (y + over - lift)/scale, weight)
    local turn = v and 0.08 + 0.4*ease(v, -0.35, 0.49) or 0.48 + 0.24*swing
    a.knee = mix(a.knee, -sole.sign*turn, weight)
    a.free, a.pitch, a.yaw, a.bend = 0, 0, 0, 0
    gait.legs[i]:solve(a, gait.pelvis, gait.inverse, motion.offset/scale)
end

-- Above the last rung, slide each hand up its extended stile.
local function hand(motion, site, side, sign, start, t, lift, lean, weight, v)
    local shoulder, scale = motion.arms.keys.arm.shoulder, motion.scale
    local skip = math.floor((shoulder[2]*scale - 0.10)/Plan.pitch + 0.35)
    local first, last = start + skip, start + skip + 2
    local handle = mix(first > site.rungs and 1 or 0, last > site.rungs and 1 or 0, t)
    local function grip(index)
        if index <= site.rungs then return index*Plan.pitch end
        local height = (index - site.rungs)*Plan.pitch
        local drop = min(0.11, max(0, (skip+1)*Plan.pitch - shoulder[2]*scale - 0.07))
        return site.height + min(1.055, height - drop)
    end
    local a, b = grip(first), grip(last)
    local y = mix(a, b, t)
    local swing = a == b and 0 or sin(pi*t)
    local rail = v and 1 - ease(v, 0.12, Plan.anchor) or 0
    local front = v and v - mix(-0.31, Plan.ladder, ease(v, -0.28, Plan.anchor)) or reach
    local x = mix(0.235, Plan.grip - 0.031*(1-rail), handle)
    local angle = lean + min(0.88, max(0.07, 0.53 + 1.65*(y - lift - motion.offset - shoulder[2]*scale)))
    local fy, fz, across = sin(angle), cos(angle), rail*1.35
    local inward = handle*(1-rail)
    grab(motion, side, sign, {
        x = x, y = y + 0.031 + 0.022*swing + 0.019*rail - lift, front = front - 0.086*swing,
        along = 0.52, forward = 0.2 + 0.18*handle, fingers = {sin(across), fy*cos(across), fz*cos(across)},
        palm = {inward, (inward-1)*fz, (1-inward)*fy}, elbow = {0.43, -1, -0.19},
        shape = close, grip = weight*(1 - 0.83*swing),
    }, lean, weight)
end

-- Derive the entire cycle from smoothed height. Pausing, reversing and joining mid-climb need no clock.
return function(motion, player, dt)
    local state, gait, pose = player.state, motion.gait, motion.pose
    local site = Plan.sites[state.climb]
    local lift = player.lift or state.lift
    local step = min(site.rungs, max(0, lift/Plan.pitch))
    local index = math.floor(step)
    local t = step - index
    local lean = 0.23 + 0.035*cos(step*pi*2) + 0.09*(1 - ease(motion.height, 1.44, 1.59))
    local grip = state.grip
    if dt < 0.25 then grip = mix(motion.grip or grip, grip, 1 - math.exp(-20*dt)) end
    motion.grip = grip
    local v = state.lift >= site.height - 0.001 and (motion.z - site.z)*site.facing
    local weight = v and ease(grip, 0.23, 0.47) or ease(grip, 0.24, 0.93)
    if weight == 0 then return end
    local hold = v and weight*ease(v, -0.68, -0.12) or weight
    if v then lean = lean*ease(v, -0.33, 0.61) end
    motion.offset = mix(motion.offset, -0.10 - 0.013*sin(t*pi)^2, weight)
    gait:turn(0, 0, 0)
    pose:rotate("spine_01", -lean*weight, 0, 0)
    pose:rotate("spine_02", 0, 0, 0)
    pose:rotate("spine_03", 0, 0, 0)
    pose:turn("head", 0.29*weight, 0, 0)
    for i = 1, 2 do
        local moving = (index % 2 == i-1)
        foot(motion, site, i, moving and index or index+1, moving and ease(t, 0, 0.54) or 0, lift, weight, v)
        hand(motion, site, i == 1 and "l" or "r", i == 1 and -1 or 1,
            moving and index+1 or index, moving and 0 or ease(t, 0.48, 1), lift, lean, hold, v)
    end
    local _, eye = pose:point("eye_l", pose:pivot("eye_l"))
    motion.eyeY = eye*motion.scale + motion.offset
end
