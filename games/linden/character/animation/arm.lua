local Limb = require("games.linden.character.animation.limb")
local Rotation = require("games.linden.character.animation.rotation")
local Arm = {}
Arm.__index = Arm
local atan, pi = math.atan2, math.pi
local unit, across, dot = Limb.unit, Limb.across, Limb.dot

-- Measure the right arm. Both rigs are symmetric, so the left arm mirrors yaw and roll.
function Arm.new(pose)
    local shoulder, elbow, wrist = {pose:pivot("upperarm_r")}, {pose:pivot("lowerarm_r")}, {pose:pivot("hand_r")}
    local wx, wy, wz = wrist[1], wrist[2], wrist[3]
    local mx, my, mz = pose:pivot("middle_01_r")
    local tx, ty, tz = pose:pivot("middle_03_r")
    local ix, iy, iz = pose:pivot("index_01_r")
    local px, py, pz = pose:pivot("pinky_01_r")
    local hx, hy, hz, palm = unit(mx - wx, my - wy, mz - wz)
    local nx, ny, nz = unit(Limb.cross(hx, hy, hz, px - ix, py - iy, pz - iz))
    local _, _, _, fingers = unit(tx - mx, ty - my, tz - mz)
    local limb = Limb.new(shoulder, elbow, wrist, {hx, hy, hz}, {nx, ny, nz})
    return setmetatable({
        pose = pose, limb = limb, clavicle = {pose:pivot("clavicle_r")}, shoulder = shoulder,
        upper = limb.upper, lower = limb.lower, hand = palm + 1.4 * fingers, hinge = limb.hinge,
        fingers = limb.along, palm = limb.facing,
    }, Arm)
end

local roll, lift = Rotation.new(), Rotation.new()

-- Turn the whole wrist between both forearm bones, which share a real hand's roll.
local function share(arm, elbow, hand)
    local f = arm.limb.second
    local twist = 2 * atan(dot(hand[2], hand[3], hand[4], f[1], f[2], f[3]), hand[1])
    twist = (twist + pi) % (2 * pi) - pi
    Rotation.around(roll, f[1], f[2], f[3], 0.62 * twist)
    Rotation.multiply(elbow, elbow, roll)
    Rotation.multiply(hand, Rotation.inverse(roll, roll), hand)
end

-- Raise the shoulder and carry it forwards, then return where the upper arm starts.
local function shrug(arm, forward, raise)
    local c, s = arm.clavicle, arm.shoulder
    local x, y, z = Rotation.apply(Rotation.euler(lift, 0, forward, raise), s[1] - c[1], s[2] - c[2], s[3] - c[3])
    return x + c[1], y + c[2], z + c[3]
end

-- Bring the wrist to w with the fingers along p and the palm towards n, all in bind space. The elbow leans towards o.
-- Write the turns of shoulder, elbow and wrist to "out", whose fields forward and raise move the shoulder.
function Arm:solve(out, wx, wy, wz, px, py, pz, nx, ny, nz, ox, oy, oz)
    local sx, sy, sz = shrug(self, out.forward, out.raise)
    self.limb:solve(out, wx - sx, wy - sy, wz - sz, px, py, pz, nx, ny, nz, ox, oy, oz)
    share(self, out[2], out[3])
    Rotation.multiply(out[1], Rotation.inverse(lift, lift), out[1])
    return out
end

-- Place a point of the right hand at an offset from a joint, as {joint, out, up, front} in metres for an arm of
-- 0.53 m. The fields fingers, palm and elbow give directions in the same order, along picks the point from wrist (0)
-- to fingertip (1), and raise and forward move the shoulder. Returns the turns of shoulder, elbow and wrist.
function Arm:reach(goal)
    local jx, jy, jz = self.pose:pivot(goal[1])
    local px, py, pz = unit(goal.fingers[1], goal.fingers[2], -goal.fingers[3])
    local nx, ny, nz = across(goal.palm[1], goal.palm[2], -goal.palm[3], px, py, pz)
    local length, scale = (goal.along or 0) * self.hand, (self.upper + self.lower) / 0.53
    local out = {Rotation.new(), Rotation.new(), Rotation.new(), forward = goal.forward or 0, raise = goal.raise or 0}
    return self:solve(out, jx + goal[2] * scale - px * length, jy + goal[3] * scale - py * length,
                      jz - goal[4] * scale - pz * length, px, py, pz, nx, ny, nz,
                      goal.elbow[1], goal.elbow[2], -goal.elbow[3])
end

return Arm
