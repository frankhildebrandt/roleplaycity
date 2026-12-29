local Rotation = require("games.linden.character.animation.rotation")
local Arm = {}
Arm.__index = Arm
local sqrt, acos, atan, pi = math.sqrt, math.acos, math.atan2, math.pi
local min, max = math.min, math.max

local function dot(ax, ay, az, bx, by, bz)
    return ax * bx + ay * by + az * bz
end

local function cross(ax, ay, az, bx, by, bz)
    return ay*bz - az*by, az*bx - ax*bz, ax*by - ay*bx
end

local function unit(x, y, z)
    local length = sqrt(x*x + y*y + z*z)
    return x / length, y / length, z / length, length
end

-- Take the part of a vector at right angles to a unit direction.
local function across(x, y, z, dx, dy, dz)
    local along = dot(x, y, z, dx, dy, dz)
    return unit(x - dx * along, y - dy * along, z - dz * along)
end

-- Rotate one pair of perpendicular unit vectors onto another.
local function align(from, side, to, facing)
    local ax, ay, az = unpack(from)
    local bx, by, bz = unpack(to)
    local arc = {1 + dot(ax, ay, az, bx, by, bz), cross(ax, ay, az, bx, by, bz)}
    local length = sqrt(arc[1]^2 + arc[2]^2 + arc[3]^2 + arc[4]^2)
    for i = 1, 4 do arc[i] = arc[i] / length end
    local sx, sy, sz = Rotation.apply(arc, unpack(side))
    local fx, fy, fz = unpack(facing)
    local turn = atan(dot(bx, by, bz, cross(sx, sy, sz, fx, fy, fz)), dot(sx, sy, sz, fx, fy, fz))
    return Rotation.multiply(arc, Rotation.around({}, bx, by, bz, turn), arc)
end

-- Measure the right arm. Both rigs are symmetric, so the left arm mirrors yaw and roll.
function Arm.new(pose)
    local sx, sy, sz = pose:pivot("upperarm_r")
    local ex, ey, ez = pose:pivot("lowerarm_r")
    local wx, wy, wz = pose:pivot("hand_r")
    local mx, my, mz = pose:pivot("middle_01_r")
    local tx, ty, tz = pose:pivot("middle_03_r")
    local ix, iy, iz = pose:pivot("index_01_r")
    local px, py, pz = pose:pivot("pinky_01_r")
    local ux, uy, uz, upper = unit(ex - sx, ey - sy, ez - sz)
    local fx, fy, fz, lower = unit(wx - ex, wy - ey, wz - ez)
    local hx, hy, hz, palm = unit(mx - wx, my - wy, mz - wz)
    local nx, ny, nz = unit(cross(hx, hy, hz, px - ix, py - iy, pz - iz))
    local _, _, _, fingers = unit(tx - mx, ty - my, tz - mz)
    return setmetatable({
        pose = pose, clavicle = {pose:pivot("clavicle_r")}, shoulder = {sx, sy, sz},
        upper = upper, lower = lower, hand = palm + 1.4 * fingers, knuckle = palm / (palm + 1.4 * fingers),
        humerus = {ux, uy, uz}, forearm = {fx, fy, fz}, hinge = {unit(cross(ux, uy, uz, fx, fy, fz))},
        fingers = {hx, hy, hz}, palm = {nx, ny, nz}, rest = acos(dot(ux, uy, uz, fx, fy, fz)),
    }, Arm)
end

-- Turn the whole wrist between both forearm bones, which share a real hand's roll.
local function share(arm, elbow, hand)
    local f = arm.forearm
    local twist = 2 * atan(dot(hand[2], hand[3], hand[4], f[1], f[2], f[3]), hand[1])
    twist = (twist + pi) % (2 * pi) - pi
    local roll = Rotation.around({}, f[1], f[2], f[3], 0.62 * twist)
    Rotation.multiply(elbow, elbow, roll)
    Rotation.multiply(hand, Rotation.inverse(roll, roll), hand)
end

-- Raise the shoulder and carry it forwards, then return where the upper arm starts.
local function shrug(arm, goal)
    local yaw, roll = goal.forward or 0, goal.raise or 0
    local clavicle, c, s = Rotation.euler({}, 0, yaw, roll), arm.clavicle, arm.shoulder
    local x, y, z = Rotation.apply(clavicle, s[1] - c[1], s[2] - c[2], s[3] - c[3])
    return clavicle, x + c[1], y + c[2], z + c[3]
end

-- Place a point of the right hand at an offset from a joint, as {joint, out, up, front} in metres for an arm of
-- 0.53 m. The fields fingers, palm and elbow give directions in the same order, along picks the point from wrist (0)
-- to fingertip (1), and raise and forward move the shoulder. Returns the turns of shoulder, elbow and wrist.
function Arm:reach(goal)
    local jx, jy, jz = self.pose:pivot(goal[1])
    local px, py, pz = unit(goal.fingers[1], goal.fingers[2], -goal.fingers[3])
    local nx, ny, nz = across(goal.palm[1], goal.palm[2], -goal.palm[3], px, py, pz)
    local clavicle, sx, sy, sz = shrug(self, goal)
    local length, a, b = (goal.along or 0) * self.hand, self.upper, self.lower
    local scale = (a + b) / 0.53
    local dx, dy, dz, distance = unit(jx + goal[2] * scale - px * length - sx, jy + goal[3] * scale - py * length - sy,
                                      jz - goal[4] * scale - pz * length - sz)
    distance = min(distance, 0.997 * (a + b))
    local ox, oy, oz = across(goal.elbow[1], goal.elbow[2], -goal.elbow[3], dx, dy, dz)
    local along = max(-1, min(1, (a*a + distance*distance - b*b) / (2 * a * distance)))
    local out = sqrt(1 - along * along)
    local ux, uy, uz = dx * along + ox * out, dy * along + oy * out, dz * along + oz * out
    local fx, fy, fz = unit(dx * distance - ux * a, dy * distance - uy * a, dz * distance - uz * a)
    local h = self.hinge
    local shoulder = align(self.humerus, h, {ux, uy, uz}, {unit(cross(ux, uy, uz, fx, fy, fz))})
    local elbow = Rotation.around({}, h[1], h[2], h[3], acos(max(-1, min(1, dot(ux, uy, uz, fx, fy, fz)))) - self.rest)
    local hand = align(self.fingers, self.palm, {px, py, pz}, {nx, ny, nz})
    local forearm = Rotation.multiply({}, shoulder, elbow)
    Rotation.multiply(hand, Rotation.inverse(forearm, forearm), hand)
    share(self, elbow, hand)
    Rotation.multiply(shoulder, Rotation.inverse(clavicle, clavicle), shoulder)
    return {shoulder, elbow, hand, forward = goal.forward or 0, raise = goal.raise or 0}
end

return Arm
