local Chassis = require("games.linden.vehicles.chassis")
local Grasp = require("games.linden.vehicles.grasp")
local Rotation = require("games.linden.character.animation.rotation")
local sin, cos = math.sin, math.cos
local axisY, axisZ = cos(Chassis.rake), sin(Chassis.rake)
local inverse, turn = Rotation.new(), Rotation.new()
local spine = {"pelvis", "spine_01", "spine_02", "spine_03"}

-- Transform a wheel target into the shoulder frame after breathing and posture changes.
local function chest(pose)
    Rotation.euler(inverse, 0, 0, 0)
    for _, joint in ipairs(spine) do
        local x, y, z, w = pose:orientation(joint)
        turn[1], turn[2], turn[3], turn[4] = w, x, y, z
        Rotation.multiply(inverse, inverse, turn)
    end
    Rotation.inverse(inverse, inverse)
    return pose:point("spine_03", pose:pivot("spine_03"))
end

local function localPoint(sign, x, y, z)
    x, y, z = Rotation.apply(inverse, x, y, z)
    return sign*x, y, -z
end

-- Wrap the fingers behind the tilted rim, with the thumbs on the near side.
local function wheel(motion, arm, steer, x, y, z)
    local rig, sign = motion.arms.keys.arm, arm.sign
    local angle = 0.19-sign*steer*0.85
    local rx, ry, rz = sign*cos(angle), sin(angle)*axisY, sin(angle)*axisZ
    local size = 0.53/((rig.upper + rig.lower)*motion.scale)
    local dx = 0.189*rx - x
    local dy = 0.955 + 0.189*ry + 0.021*axisZ - y
    local dz = -0.45 + 0.189*rz - 0.021*axisY - z
    local out, up, front = localPoint(sign, dx*size, dy*size, dz*size)
    return rig:reach({
        "spine_03", out, up, front, along = Grasp.knuckle(rig),
        fingers = {localPoint(sign, -0.13*rx, axisZ-0.13*ry, -axisY-0.13*rz)},
        palm = {localPoint(sign, -rx, -ry, -rz)}, elbow = {0.45, -1, -0.35},
    })
end

-- Support each relaxed hand on the clothed thigh, following shoe lift and the height of the footwell.
local function lap(motion, arm, leg, x, y, z)
    local rig, sign, pose = motion.arms.keys.arm, arm.sign, motion.pose
    local a, b, c = pose:point(leg.thigh, pose:pivot(leg.thigh))
    local d, e, f = pose:point(leg.calf, pose:pivot(leg.calf))
    local lift, reach = (e-b)/leg.upper, (c-f)/leg.upper
    local space = motion.skirt and 0.145 or 0.109
    local size = 0.53/(rig.upper + rig.lower)
    local dx = a + 0.78*(d-a) - x
    local dy = b + 0.78*(e-b) + space*reach - y
    local dz = c + 0.78*(f-c) + space*lift - z
    local out, up, front = localPoint(sign, dx*size, dy*size, dz*size)
    return rig:reach({
        "spine_03", out, up, front, along = Grasp.knuckle(rig),
        fingers = {localPoint(sign, -0.07*sign, lift, -reach)},
        palm = {localPoint(sign, 0, -reach, -lift)}, elbow = {0.01, -1, -0.45},
    })
end

local function poseArm(motion, arm, leg, steer, x, y, z)
    local weight = motion.seated*(1 - (arm.sign == 1 and motion.hold.amount or motion.hold.tablet))
    if weight <= 0 then return end
    if steer then
        local k = motion.scale
        local goal = wheel(motion, arm, steer, x*k, y*k + motion.offset, z*k)
        Grasp.apply(motion, arm, goal, weight)
    else
        local goal = lap(motion, arm, leg, x, y, z)
        Grasp.apply(motion, arm, goal, weight, true)
    end
end

return function(motion, steer)
    local x, y, z = chest(motion.pose)
    poseArm(motion, motion.arms.left, motion.gait.legs[1], steer, x, y, z)
    poseArm(motion, motion.arms.right, motion.gait.legs[2], steer, x, y, z)
end
