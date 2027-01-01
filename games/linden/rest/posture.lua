local Rotation = require("games.linden.character.animation.rotation")
local rightAngle = math.pi / 2
-- Way from the hips to the head, in metres, of somebody who fits the headrests as measured in beds.lua.
local trunk = 0.645
local stance = {}

-- Settle the back of a relaxed shoe on the cover. The fit follows the rear edge of each unscaled rig.
local function support(motion)
    local sole = motion.gait.feet[1].sole
    if sole.thickness == 0 then return 0 end
    local inset = motion.body == 1 and 0.008 or 0.002
    return 0.2 * (sole.heel + sole.thickness) - 0.030 * sole.pitch - inset
end

-- A longer trunk leans on the same headrest at a flatter angle.
local function flatness(motion)
    local _, hip = motion.pose:pivot("pelvis")
    local _, head = motion.pose:pivot("head")
    return (trunk / ((head - hip) * motion.scale))^2
end

-- Lay the pelvis on its back and fade out how a stance or a dance turns it, until the body sits.
local function hips(rest, pose)
    stance[2], stance[3], stance[4], stance[1] = pose:orientation("pelvis")
    local pitch, yaw, roll = Rotation.angles(stance)
    local share = 1 - rest.sit
    pose:rotate("pelvis", pitch * share + rightAngle * rest.recline, yaw * share, roll * share)
end

-- Lift bent knees before turning the feet onto the cover. Relax each ankle outwards.
local function legs(rest, motion)
    local pose, sit, lift = motion.pose, rest.sit, rest.lift
    local tuck = math.sin(math.pi * lift)
    local clear = (0.12 + rest.bed.board) * lift * (1 - rest:blend(0.75, 0.97))
    local runner = rest.bed.runner * math.max(0, math.min(1, (1.76 - motion.height) / 0.10))
    local heel = (motion.body == 1 and 0.035 or 0.005) + runner + support(motion) * lift
    local thigh = rightAngle * (sit - rest.recline) + 0.41 * tuck + clear + heel * sit
    local knee = -rightAngle * (sit - lift) - 0.36 * tuck - 0.025 * lift
    for sign = -1, 1, 2 do
        local side = sign < 0 and "l" or "r"
        local angle = thigh - (sign < 0 and 0.035 or 0.10) * sit
        pose:turn("thigh_" .. side, angle, 0, -sign * 0.026 * sit)
        pose:turn("calf_" .. side, knee, 0, 0)
        pose:turn("foot_" .. side, -0.17 * lift, -sign * 0.20 * lift, 0)
    end
end

-- Brace on the edge, draw the elbows in, then lower the forearms alongside the hips.
local function arms(rest, motion, bend, lumbar)
    local pose = motion.pose
    local brace, settle = rest.brace, rest.settle
    local support = (0.60 * bend - 0.20 * lumbar - 0.07) * settle
    local flex = (0.45 + 0.50 * bend) * math.sin(math.pi * rest:blend(0.32, 0.79))
    local wrist = -(motion.body == 1 and 1.14 or 0.62) * brace
    pose:turn("upperarm_l", support - 0.21 * brace, 0, -0.12 * brace - 0.08 * settle)
    pose:turn("upperarm_r", support - 0.15 * brace, 0, 0.14 * brace + 0.15 * settle)
    pose:turn("lowerarm_l", 0.39 * brace - 0.22 * settle + flex, 0, 0.03 * settle)
    pose:turn("lowerarm_r", 0.28 * brace - 0.23 * settle + flex, 0, -0.13 * settle)
    pose:turn("hand_l", wrist, 0.22 * settle, 0)
    pose:turn("hand_r", wrist, -0.12 * settle, -0.07 * settle)
end

-- Keep the breathing and finger motion from the normal animation underneath this layer. "incline" is the share of the
-- raised headrest the back follows.
return function(rest, motion, incline)
    local pose, face = motion.pose, motion.face
    local recline, settle = rest.recline, rest.settle
    local surface = rest.bed.surface
    local slope = incline * flatness(motion)
    local bend, lumbar = slope * surface.back, slope * surface.lumbar
    hips(rest, pose)
    legs(rest, motion)
    pose:turn("spine_01", motion.torso.tilt - 0.32 * rest.brace - lumbar * recline, 0, 0)
    pose:turn("spine_03", (lumbar - bend) * recline, -0.12 * face.yaw * settle, 0)
    pose:turn("neck_01", -incline * surface.neck * recline - 0.23 * (recline - settle), -0.20 * face.yaw * settle, 0)
    pose:turn("head", (-0.08 - face.pitch) * settle, (0.22 - 0.52 * face.yaw) * settle, 0)
    arms(rest, motion, bend, lumbar)
end
