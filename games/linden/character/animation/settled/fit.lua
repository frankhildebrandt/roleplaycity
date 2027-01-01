local Fit = {}
Fit.__index = Fit
local cos, max, sin = math.cos, math.max, math.sin

-- The measures a pose is built from, in metres of an unscaled body. The hip lies right of the root and above the floor
-- below a seat or the top of a mattress. "thigh" is the way from the hip to the front of the dressed thigh.
local function body(motion, base)
    local pose, leg, foot = motion.pose, motion.gait.legs[1], motion.gait.feet[1]
    local x, y, z = pose:pivot("thigh_r")
    return {
        covered = motion.covered, skirted = motion.skirt, scale = motion.scale, size = motion.gait.scale, upper = leg.upper, lower = leg.lower, foot = foot,
        hip = {x = x, y = y + base, z = z}, belly = motion.belly,
        thigh = (motion.body == 1 and 0.132 or 0.118) + 1.5 * motion.track,
    }
end

-- Describe a seat with the lengths of its record divided by the size of the figure.
function Fit.seat(motion, support)
    local fit, size, scale = body(motion, -motion.drop), support.size, motion.scale
    local has = support.has
    fit.seat, fit.front, fit.back = 0.47 / scale, size.front / scale, size.back / scale
    fit.top, fit.leans, fit.far = size.top and size.top / scale, has.back, has.far
    fit.arm, fit.side = size.arm and size.arm / scale, size.side and size.side / scale
    fit.flip = has.rail and support.left < 0.5
    return setmetatable(fit, Fit)
end

-- Describe a mattress for somebody on the back, with the head to the rear. "hip" is the middle between both hips, "head"
-- and "shoulder" are the ways from there, "board" is the way to the headboard and "cushion" the height below the head.
function Fit.bed(motion, support)
    local pose, back = motion.pose, motion.body == 1 and 0.115 or 0.125
    local _, hip, depth = pose:pivot("pelvis")
    local fit, scale = body(motion, back - hip), motion.scale
    local out, y, z = pose:pivot("thigh_r")
    local _, head = pose:pivot("head")
    local span, shoulder = pose:pivot("upperarm_r")
    fit.out, fit.span, fit.hip = out, span, {x = 0, y = back + depth - z, z = depth + y - hip}
    fit.head, fit.shoulder = head - y, shoulder - y
    fit.cushion = (support.bed.surface.cushion or 0) / scale
    fit.board = support.has.board and (support.along + support.bed.surface.rest * support.bed.item.scale) / scale
    return setmetatable(fit, Fit)
end

-- Height of the ankle when the sole stands on its heel, lies flat or stands on its ball. The toes point up by "pitch".
function Fit:ankle(pitch)
    local foot = self.foot
    return foot.height * cos(pitch) + max(foot.sole.heel * sin(pitch), -foot.front * sin(pitch))
end

-- Put a foot on the floor, or on whatever lies "rise" above it. A short skirt keeps the knees together.
function Fit:stand(out, back, yaw, pitch, knee, rise)
    pitch = pitch or 0
    if self.covered and out > 0.075 then out, yaw, knee = 0.075, 0, {-0.05, 0.6, -1} end
    local c, s, sy, cy = cos(pitch), sin(pitch), sin(yaw or 0), cos(yaw or 0)
    return {x = out, y = self:ankle(pitch) + (rise or 0), z = back, aim = {sy * c, s, -cy * c},
            face = {sy * s, -c, -cy * s}, bend = knee, toes = max(0, -pitch)}
end

-- Lay a hand on the own thigh, this far from the hip, with the fingers turned inwards by "turn".
function Fit:lap(along, turn, out)
    return {joint = "thigh_r", mirror = "thigh_l", x = out or 0.01, y = -along * self.size, z = -self.thigh - 0.030,
            aim = {-sin(turn), -cos(turn), 0.18}, face = {0, 0, 1}, bend = {1, -0.5, 0.6}, shape = "soft"}
end

-- Lay a hand on the own thigh above a knee that points outwards, where the inner side faces up. "sink" lowers it.
function Fit:knee(sink)
    return {joint = "thigh_r", mirror = "thigh_l", x = -0.065, y = -0.28 * self.size, z = -self.thigh + 0.012 + sink,
            aim = {0.05, -1, 0.32}, face = {0.6, 0, 0.8}, bend = {1, -0.6, 0.4}, shape = "soft"}
end

-- Lay a forearm on an armrest.
function Fit:armrest()
    return {x = self.side + 0.045, y = self.arm + 0.045, z = -0.20, aim = {-0.08, -0.18, -1}, face = {0, -1, 0},
            bend = {0.5, -1, 0.4}, shape = "soft"}
end

local function swapped(turn)
    return turn and {turn[1], -turn[2], -turn[3]}
end

-- Turn a whole pose into its mirror image.
function Fit.mirror(plan)
    local result = {
        hips = plan.hips and {-plan.hips[1], plan.hips[2], plan.hips[3]}, level = plan.level,
        legs = {plan.legs[2], plan.legs[1]}, first = plan.first and 3 - plan.first,
        hands = {l = plan.hands.r, r = plan.hands.l},
    }
    for _, joint in ipairs({"pelvis", "spine_01", "spine_03", "neck_01", "head"}) do result[joint] = swapped(plan[joint]) end
    return result
end

return Fit
