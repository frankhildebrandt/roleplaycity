local Rotation = {}
local sqrt = math.sqrt

-- Return scalar components so the solver never allocates a quaternion per constraint.
function Rotation.unit(x, y, z, w)
    local k = 1 / sqrt(x*x + y*y + z*z + w*w)
    return x*k, y*k, z*k, w*k
end

-- Multiply two unit quaternions in parent-to-child order.
function Rotation.product(x, y, z, w, a, b, c, d)
    return w*a + x*d + y*c - z*b, w*b + y*d + z*a - x*c,
           w*c + z*d + x*b - y*a, w*d - x*a - y*b - z*c
end

-- Convert a world orientation to the local rotation expected by the renderer.
function Rotation.relative(parent, child)
    return Rotation.product(-parent.qx, -parent.qy, -parent.qz, parent.qw,
                             child.qx, child.qy, child.qz, child.qw)
end

-- Compose a local rotation with its parent orientation.
function Rotation.compose(parent, x, y, z, w)
    return Rotation.product(parent.qx, parent.qy, parent.qz, parent.qw, x, y, z, w)
end

-- Rotate a bind-space lever arm into world coordinates.
function Rotation.vector(q, x, y, z)
    local a, b, c, d = q.qx, q.qy, q.qz, q.qw
    local u, v, t = 2*(b*z - c*y), 2*(c*x - a*z), 2*(a*y - b*x)
    return x + d*u + b*t - c*v, y + d*v + c*u - a*t, z + d*t + a*v - b*u
end

-- Integrate a small rotation around a world-space axis.
function Rotation.advance(q, x, y, z)
    q.qx, q.qy, q.qz, q.qw = Rotation.unit(Rotation.product(x*0.5, y*0.5, z*0.5, 1, q.qx, q.qy, q.qz, q.qw))
end

return Rotation
