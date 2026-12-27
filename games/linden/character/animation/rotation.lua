-- Unit quaternions {w, x, y, z}, changed in place so posing a full server leaves no garbage.
local Rotation = {}
local sin, cos, asin, atan, sqrt = math.sin, math.cos, math.asin, math.atan2, math.sqrt
local min, max = math.min, math.max

function Rotation.new()
    return {1, 0, 0, 0}
end

local function set(q, w, x, y, z)
    q[1], q[2], q[3], q[4] = w, x, y, z
    return q
end

-- Match Pose:rotate, which rolls first, then pitches and yaws last.
function Rotation.euler(q, pitch, yaw, roll)
    local cp, sp = cos(pitch / 2), sin(pitch / 2)
    local cy, sy = cos(yaw / 2), sin(yaw / 2)
    local cr, sr = cos(roll / 2), sin(roll / 2)
    return set(q, cy*cp*cr + sy*sp*sr, cy*sp*cr + sy*cp*sr, sy*cp*cr - cy*sp*sr, cy*cp*sr - sy*sp*cr)
end

function Rotation.angles(q)
    local w, x, y, z = q[1], q[2], q[3], q[4]
    return asin(max(-1, min(1, 2 * (w*x - y*z)))), atan(2 * (x*z + w*y), 1 - 2 * (x*x + y*y)),
           atan(2 * (x*y + w*z), 1 - 2 * (x*x + z*z))
end

-- Turn by an angle around a unit axis.
function Rotation.around(q, x, y, z, angle)
    local s = sin(angle / 2)
    return set(q, cos(angle / 2), x * s, y * s, z * s)
end

-- Apply b first, then a. The result may replace either operand.
function Rotation.multiply(q, a, b)
    local aw, ax, ay, az = a[1], a[2], a[3], a[4]
    local bw, bx, by, bz = b[1], b[2], b[3], b[4]
    return set(q, aw*bw - ax*bx - ay*by - az*bz, aw*bx + ax*bw + ay*bz - az*by,
               aw*by - ax*bz + ay*bw + az*bx, aw*bz + ax*by - ay*bx + az*bw)
end

function Rotation.inverse(q, a)
    return set(q, a[1], -a[2], -a[3], -a[4])
end

-- Move along the shorter arc towards another rotation. Shares outside of 0..1 swing past either end.
function Rotation.mix(q, target, weight)
    if weight == 0 then return q end
    local keep = 1 - weight
    if q[1]*target[1] + q[2]*target[2] + q[3]*target[3] + q[4]*target[4] < 0 then keep = -keep end
    local w, x = q[1] * keep + target[1] * weight, q[2] * keep + target[2] * weight
    local y, z = q[3] * keep + target[3] * weight, q[4] * keep + target[4] * weight
    local length = 1 / sqrt(w*w + x*x + y*y + z*z)
    return set(q, w * length, x * length, y * length, z * length)
end

function Rotation.apply(q, x, y, z)
    local w, a, b, c = q[1], q[2], q[3], q[4]
    local tx, ty, tz = 2 * (b*z - c*y), 2 * (c*x - a*z), 2 * (a*y - b*x)
    return x + w*tx + b*tz - c*ty, y + w*ty + c*tx - a*tz, z + w*tz + a*ty - b*tx
end

return Rotation
