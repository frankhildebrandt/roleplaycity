local Rotation = require("games.linden.character.animation.rotation")
local Hands = require("games.linden.character.animation.hands")
local sin, cos, pi = math.sin, math.cos, math.pi
local min = math.min
local Stroke = {}

local function mix(a, b, t)
    return a + (b-a)*t
end

-- Solve the wrist path once per rig in shoulder space. Both hands sweep out, catch, fold and glide.
function Stroke.solve(arm)
    local function hand(out, up, front, fingers, palm, lift)
        return arm:reach({"upperarm_r", out, up, front, fingers=fingers, palm=palm,
            elbow={1, -0.3, -0.26}, raise=lift, forward=0.16, along=0.24})
    end
    local reach = hand(-0.09, 0.54, 0.11, {0, 1, 0.08}, {0, -0.1, 1}, 0.24)
    local wide = hand(0.42, 0.25, 0.17, {0.6, 0.75, 0.36}, {0.3, -0.6, 0.82}, 0.12)
    local catch = hand(0.22, 0.03, 0.35, {-0.42, 0.20, 1}, {-0.1, -1, 0.1}, 0.03)
    local fold = hand(-0.12, -0.065, 0.28, {-0.13, 1, 0.23}, {-1, -0.18, 0.4}, 0)
    return {reach, wide, catch, fold, reach,
        out = hand(0.35, -0.16, 0.32, {0.36, 0.18, 1}, {0.18, -1, 0}, 0),
        inside = hand(0.04, -0.26, 0.36, {-0.58, 0.14, 1}, {-0.42, -1, 0.08}, 0),
        trim = hand(-0.04, 0.20, 0.29, {-0.24, 1, 0}, {0, -0.08, 1}, 0.1),
    }
end

local angle, target, idle = Rotation.new(), Rotation.new(), Rotation.new()
local function blend(pose, name, pitch, yaw, roll, weight)
    local q = Rotation.euler(angle, pitch, yaw, roll)
    pose:blend(name, q[2], q[3], q[4], q[1], weight)
end

local function tween(q, a, b, t)
    q[1], q[2], q[3], q[4] = a[1], a[2], a[3], a[4]
    return Rotation.mix(q, b, t)
end

local arms = {"upperarm_", "lowerarm_", "hand_"}
local function arm(pose, keys, side, sign, t, swim, fins, weight)
    local scull = 0.5 + 0.5*sin(2*pi*t + sign*0.38)
    local phase = min(3.999, t*4.8)
    local i, s = math.floor(phase)+1, phase%1
    s = s*s*(3-2*s)
    local a, b = keys[i], keys[i+1]
    local lift = mix(mix(a.raise, b.raise, s), keys.trim.raise, fins)
    blend(pose, "clavicle_"..side, 0, sign*0.16, sign*lift*swim, weight)
    for k, joint in ipairs(arms) do
        tween(target, a[k], b[k], s)
        Rotation.mix(target, keys.trim[k], fins)
        tween(idle, keys.inside[k], keys.out[k], scull)
        local q = Rotation.mix(idle, target, swim)
        pose:blend(joint..side, q[2], sign*q[3], sign*q[4], q[1], weight)
    end
    if weight > 0.5 then Hands.apply(pose, side, sign, Hands.flat) end
end

-- Scissor slowly to tread water. Time the frog kick after the arm pull, or flutter behind fins.
local function leg(pose, side, sign, phase, swim, fins, weight)
    local tread = sin(phase)*sign
    local load = (0.5 + 0.5*cos(phase-3.49))^2
    local thigh = mix(0.73+0.37*tread, 0.05+0.54*load, swim)
    local knee = mix(-1.04-0.44*tread, -0.10-1.08*load, swim)
    local spread = mix(0.24+0.1*tread, 0.035+0.34*load, swim)
    local amplitude = 0.04+0.155*swim
    thigh = mix(thigh, 0.10+amplitude*sign*sin(phase*2), fins)
    knee = mix(knee, -0.28+amplitude*sign*sin(phase*2-0.76), fins)
    spread = mix(spread, -0.04, fins)
    blend(pose, "thigh_"..side, thigh, -sign*spread*0.54, sign*spread, weight)
    blend(pose, "calf_"..side, knee, 0, 0, weight)
    blend(pose, "foot_"..side, mix(-0.72+0.25*load,-1.02,fins), -sign*spread, 0, weight)
    blend(pose, "ball_"..side, -0.12, 0, 0, weight)
end

function Stroke.apply(motion, cycle, weight)
    local pose, keys = motion.pose, cycle.keys
    local phase, swim, dive = cycle.t*2*pi, cycle.swim, cycle.dive
    local fins = cycle.fins * dive
    local lean = mix(0.32, 1.24 + 0.08*cos(phase), swim)
    lean = mix(lean, 1.48 + 0.43*cycle.stroke, dive)
    local roll = 0.08*sin(phase)*swim + 0.15*motion.torso.lead
    local head = min(1.02, lean*0.86)*(1-0.18*dive)
    blend(pose, "pelvis", -lean, roll, 0, weight)
    blend(pose, "spine_01", 0.055*swim, -roll*0.3, 0, weight)
    blend(pose, "spine_02", 0.045*swim, -roll*0.2, 0, weight)
    blend(pose, "spine_03", 0.078*swim-0.045*dive, -roll*0.2, 0, weight)
    blend(pose, "neck_01", 0.38*head, 0, 0, weight)
    blend(pose, "head", 0.62*head, 0.24*motion.face.yaw, -roll*0.5, weight)
    for sign = -1, 1, 2 do
        local side = sign == 1 and "r" or "l"
        arm(pose, keys, side, sign, cycle.t, swim, fins, weight)
        leg(pose, side, sign, phase, swim, fins, weight)
    end
end

return Stroke
