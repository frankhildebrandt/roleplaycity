local Grasp = {}
local sin, cos, asin, atan, sqrt = math.sin, math.cos, math.asin, math.atan2, math.sqrt
local max, min = math.max, math.min
local palm = 0.030

local function unit(x, y, z)
    local length = sqrt(x*x + y*y + z*z)
    return x / length, y / length, z / length
end

local function cross(ax, ay, az, bx, by, bz)
    return ay*bz - az*by, az*bx - ax*bz, ax*by - ay*bx
end

-- Reach for a handle so that the fist closes around it. All vectors point right, up and to the front. "sign" is 1 for
-- the right and -1 for the left hand, whose goal is mirrored because both arms share the measures of the right one.
function Grasp.goal(arm, sign, hold, back)
    local cx, cy, cz = unit(hold.club[1], hold.club[2], -hold.club[3])
    local lx, ly, lz = hold.lead[1], hold.lead[2], -hold.lead[3]
    local along = lx*cx + ly*cy + lz*cz
    lx, ly, lz = unit(lx - along*cx, ly - along*cy, lz - along*cz)
    local s, c = sin(hold.tilt), cos(hold.tilt)
    local fx, fy, fz = cx*s + lx*c, cy*s + ly*c, cz*s + lz*c
    local nx, ny, nz = cross(cx, cy, cz, lx, ly, lz)
    nx, ny, nz = sign*nx, sign*ny, sign*nz
    local at, scale = hold[2], 0.53 / (arm.upper + arm.lower)
    local x = at[1] - (cx*back + nx*palm) * scale
    local y = at[2] - (cy*back + ny*palm) * scale
    local z = at[3] + (cz*back + nz*palm) * scale
    local elbow = hold.elbow or {0.55, -1, -0.35}
    return arm:reach({"neck_01", sign*x, y, z, fingers = {sign*fx, fy, -fz}, palm = {sign*nx, ny, -nz},
                      elbow = elbow, along = arm.knuckle / arm.hand, forward = hold.forward or 0.10, raise = hold.raise})
end

-- Measure the closed right hand in the bind pose: the middle of the handle and its axes towards thumb and knuckles.
function Grasp.measure(pose, arm)
    local wx, wy, wz = pose:pivot("hand_r")
    local mx, my, mz = pose:pivot("middle_01_r")
    arm.knuckle = 0.95 * sqrt((mx - wx)^2 + (my - wy)^2 + (mz - wz)^2)
    local f, n = arm.fingers, arm.palm
    local ax, ay, az = cross(f[1], f[2], f[3], n[1], n[2], n[3])
    return {
        x = wx + f[1]*arm.knuckle + n[1]*palm, y = wy + f[2]*arm.knuckle + n[2]*palm, z = wz + f[3]*arm.knuckle + n[3]*palm,
        thumb = {ax, ay, az}, knuckles = f, palm = n,
    }
end

-- The place and the yaw, pitch and roll of a weapon in that hand, laid over from the thumb towards the knuckles.
function Grasp.mount(hand, tilt)
    local s, c, thumb, knuckles = sin(tilt), cos(tilt), hand.thumb, hand.knuckles
    local bx, by, bz = s*thumb[1] - c*knuckles[1], s*thumb[2] - c*knuckles[2], s*thumb[3] - c*knuckles[3]
    return hand.x, hand.y, hand.z, atan(bx, bz), asin(max(-1, min(1, -by))), atan(-hand.palm[2], c*thumb[2] + s*knuckles[2])
end

return Grasp
