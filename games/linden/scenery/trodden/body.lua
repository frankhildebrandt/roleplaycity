local cos, sin, max, min = math.cos, math.sin, math.max, math.min
local seconds = {foot = 16, body = 30}

-- One on the ground, zero from this height on.
local function weight(height, top)
    return max(0, min(1, 1.3 * (1 - height / top)))
end

-- Return a function that takes points of the pose to the world, with their height above the ground.
local function placed(motion, lift)
    local c, s, scale = cos(motion.yaw) * motion.scale, sin(motion.yaw) * motion.scale, motion.scale
    return function(x, y, z)
        return motion.x + x*c + z*s, lift + motion.offset + y*scale, motion.z + z*c - x*s
    end
end

-- Somebody who lies or crouches presses the whole length of the back down.
local function back(stamps, track, pose, world, scale)
    local x, y, z = world(pose:point("pelvis", pose:pivot("pelvis")))
    local down = weight(y, 0.8)
    if down == 0 then track.back = nil return end
    local u, v, w = world(pose:point("head", pose:pivot("head")))
    stamps:rest(track, "back", x, z, u, w, 0.34 * scale, down * weight(v, 1.4), seconds.body, down > 0.5)
end

-- Feet lay the grass flat, legs push it aside. In the air both let go.
return function(stamps, track, actor, avatar)
    local motion, state = avatar.motion, actor.state
    local pose, scale, lift = motion.pose, motion.scale, actor.lift or state.lift or 0
    local world = placed(motion, lift)
    for i, foot in ipairs(motion.gait.feet) do
        local x, y, z, u, v, w = foot:contacts(pose, motion.gait.legs[i])
        x, y, z = world(x, y, z)
        u, v, w = world(u, v, w)
        stamps:rest(track, i, x, z, u, w, 0.20 * scale, weight(min(y, v), 0.35), seconds.foot, foot.planted)
    end
    if lift < 0.4 then
        local ax, _, az = world(pose:point("calf_l", pose:pivot("calf_l")))
        local bx, _, bz = world(pose:point("calf_r", pose:pivot("calf_r")))
        stamps:press(ax, az, bx, bz, 0.40 * scale, 0.25)
    end
    back(stamps, track, pose, world, scale)
end
