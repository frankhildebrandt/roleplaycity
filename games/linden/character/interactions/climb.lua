local Climbing = require("games.linden.climbing")
local Pose = require("games.linden.character.interactions.pose")
local grab = require("games.linden.character.animation.grab")
local ease, pulse = Pose.ease, Pose.pulse
local sin, cos, min = math.sin, math.cos, math.min
local Climb = {}
-- Fingers flat on the top, slightly bent around its edge.
local flat = {0.35, 0.3, 0.25, 0.25, -0.035, -0.1, 0.12, -0.2, 0.4}
local fingers, palm, elbow = {0.1, 0.12, 1}, {0, -1, 0.12}, {0.75, -0.35, -0.55}
-- How each leg follows: when it draws up and comes down again, how high and how far in front.
local legs = {{0.18, 0.5, 0.66, 0.92, 0.42, 0.2}, {0.34, 0.66, 0.78, 1, 0.3, -0.14}}

-- Look for the edge the player holds on to. Whoever appears halfway through only sees the way up.
function Climb.begin(layer, player, motion)
    if not layer then return {} end
    local top, distance = Climbing.edge(layer, motion.x, motion.z, motion.yaw, motion.ground, 0.05)
    if not top then return {} end
    return {top = top, x = motion.x - sin(motion.yaw)*distance, z = motion.z - cos(motion.yaw)*distance,
            size = min(1, (top - motion.ground)/0.95)}
end

local function leg(motion, i, t, size)
    local plan, gait, scale = legs[i], motion.gait, motion.scale
    local tuck = pulse(t, plan[1], plan[2], plan[3], plan[4])*size
    local sole = gait.feet[i]
    local ankle = sole.ankle
    ankle.y = ankle.y + plan[5]*tuck/scale
    ankle.z = ankle.z - plan[6]*tuck/scale
    ankle.knee = ankle.knee - sole.sign*0.25*tuck
    gait.legs[i]:solve(ankle, gait.pelvis, gait.inverse, motion.offset/scale)
end

-- Reach up, pull the body to the edge, lean over it with one knee drawn up and straighten the legs on top.
function Climb.apply(pose, motion, t, edge)
    t = t/Climbing.duration
    local size = edge.size or 1
    local lean = 0.12*pulse(t, 0, 0.2, 0.3, 0.5) + 0.62*pulse(t, 0.3, 0.62, 0.72, 0.98)*size
    motion:crouch(0.2*pulse(t, 0.5, 0.74, 0.78, 1)*size, 0)
    pose:turn("spine_01", -lean, 0, 0)
    pose:turn("head", 0.5*lean, 0, 0)
    for i = 1, 2 do leg(motion, i, t, size) end
    if not edge.top then return end
    local y = edge.top - motion.ground
    local front = -(edge.x - motion.x)*sin(motion.yaw) - (edge.z - motion.z)*cos(motion.yaw)
    local weight = ease(t, 0, 0.15)*ease(y, 0.4*size, 0.8*size)
    if weight == 0 then return end
    local hold = {x = 0.23, y = y + 0.03, front = front + 0.05, along = 0.5, forward = 0.25, fingers = fingers, palm = palm,
                  elbow = elbow, shape = flat, grip = weight}
    for i = 1, 2 do grab(motion, i == 1 and "l" or "r", i == 1 and -1 or 1, hold, lean, weight) end
end

return Climb
