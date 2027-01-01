local Rotation = require("games.linden.character.ragdoll.rotation")
local Cuffs = require("games.linden.character.ragdoll.cuffs")
local Joint = {}
local min, max, sqrt, sin = math.min, math.max, math.sqrt, math.sin

-- Limit the rotation vector in the parent's frame. Angles are specified in radians.
function Joint.ball(low, high, twist, left, right)
    return {low = sin(low/2), high = sin(high/2), twist = sin(twist/2),
            left = sin(left/2), right = sin(right/2)}
end

-- A hinge admits rotation only about its unit axis in the parent frame.
function Joint.hinge(low, high, x, y, z)
    return {low = sin(low/2), high = sin(high/2), x = x, y = y, z = z}
end

-- The two models have different amounts of elbow flexion already in the bind pose.
function Joint.elbow(upper, lower)
    local x = upper.dy*lower.dz - upper.dz*lower.dy
    local y = upper.dz*lower.dx - upper.dx*lower.dz
    local z = upper.dx*lower.dy - upper.dy*lower.dx
    local length = sqrt(x*x + y*y + z*z)
    local flex = math.atan2(length, upper.dx*lower.dx + upper.dy*lower.dy + upper.dz*lower.dz)
    return Joint.hinge(0.06 - flex, 2.45 - flex, x/length, y/length, z/length)
end

-- The nearest turn that a joint allows, as the vector of a unit quaternion.
local function stop(j, x, y, z)
    if j.x then
        local u = min(j.high, max(j.low, x*j.x + y*j.y + z*j.z))
        return u*j.x, u*j.y, u*j.z
    end
    return min(j.high, max(j.low, x)), min(j.twist, max(-j.twist, y)), min(j.right, max(j.left, z))
end

-- Distribute a joint stop over both bodies according to their inverse moments of inertia.
function Joint.limit(b, final)
    local a = b.parent
    local x, y, z, w = Rotation.relative(a, b)
    if w < 0 then x, y, z, w = -x, -y, -z, -w end
    local u, v, t = x, y, z
    if b.turn then
        x, y, z = Cuffs.ease(b.slack, x, y, z, w, b.turn.x, b.turn.y, b.turn.z, b.turn.w)
    else
        x, y, z = stop(b.limit, x, y, z)
        if b.slack then x, y, z = Cuffs.ease(b.slack, u, v, t, w, x, y, z, sqrt(max(0, 1 - x*x - y*y - z*z))) end
    end
    if x == u and y == v and z == t then return end
    w = sqrt(max(0, 1 - x*x - y*y - z*z))
    if not final then
        local s
        u, v, t, s = Rotation.compose(b, -x, -y, -z, w)
        local k = a.invInertia / (a.invInertia + b.invInertia)
        if u*a.qx + v*a.qy + t*a.qz + s*a.qw < 0 then k = -k end
        local m = 1 - math.abs(k)
        a.qx, a.qy, a.qz, a.qw = Rotation.unit(m*a.qx + k*u, m*a.qy + k*v, m*a.qz + k*t, m*a.qw + k*s)
    end
    b.qx, b.qy, b.qz, b.qw = Rotation.compose(a, x, y, z, w)
end

-- Apply a positional impulse at an offset from the centre of mass.
function Joint.push(b, rx, ry, rz, x, y, z)
    b.x, b.y, b.z = b.x + x*b.invMass, b.y + y*b.invMass, b.z + z*b.invMass
    local i = b.invInertia
    Rotation.advance(b, i*(ry*z - rz*y), i*(rz*x - rx*z), i*(rx*y - ry*x))
end

-- Solve the full 3D anchor error. Radial impulses transfer weight without bending a straight limb.
function Joint.connect(b)
    local a = b.parent
    local ax, ay, az = Rotation.vector(a, b.ax, b.ay, b.az)
    local bx, by, bz = Rotation.vector(b, b.bx, b.by, b.bz)
    local x, y, z = b.x + bx - a.x - ax, b.y + by - a.y - ay, b.z + bz - a.z - az
    local ia, ib, mass = a.invInertia, b.invInertia, a.invMass + b.invMass
    local ra, rb = ia*(ax*ax + ay*ay + az*az), ib*(bx*bx + by*by + bz*bz)
    local ab = ax*bx + ay*by + az*bz
    local da, db = ia*(ax*x + ay*y + az*z), ib*(bx*x + by*y + bz*z)
    local det = (mass + ra)*(mass + rb) - ia*ib*ab*ab
    local u, v = ((mass + ra)*da + ia*ab*db)/det, ((mass + rb)*db + ib*ab*da)/det
    local k = 1/(mass + ra + rb)
    x, y, z = k*(x + u*ax + v*bx), k*(y + u*ay + v*by), k*(z + u*az + v*bz)
    Joint.push(a, ax, ay, az, x, y, z)
    Joint.push(b, bx, by, bz, -x, -y, -z)
    Joint.limit(b)
end

return Joint
