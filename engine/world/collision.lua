local Collision = {}

-- Rotate the query into a box's local frame. Most world geometry stays axis-aligned.
local function localPoint(box, x, z)
    local dx, dz = x - box.x, z - box.z
    if not box.cos then return dx, dz end
    return box.cos * dx - box.sin * dz, box.sin * dx + box.cos * dz
end

function Collision.overlaps(box, x, z, radius)
    local u, v = localPoint(box, x, z)
    local dx = math.max(0, math.abs(u) - box.w / 2)
    local dz = math.max(0, math.abs(v) - box.d / 2)
    return dx * dx + dz * dz < radius * radius
end

local function interval(origin, delta, low, high, enter, leave)
    if math.abs(delta) < 0.000001 then
        if origin < low or origin > high then return 1, 0 end
        return enter, leave
    end
    local a, b = (low - origin) / delta, (high - origin) / delta
    return math.max(enter, math.min(a, b)), math.min(leave, math.max(a, b))
end

-- Clip a finite camera or visibility segment against an expanded box.
function Collision.trace(box, from, to, padding)
    local w, d = box.w / 2 + padding, box.d / 2 + padding
    local x1, z1 = localPoint(box, from.x, from.z)
    local x2, z2 = localPoint(box, to.x, to.z)
    local a, b = interval(x1, x2 - x1, -w, w, 0, 1)
    if a > b then return 1 end
    a, b = interval(z1, z2 - z1, -d, d, a, b)
    if a > b then return 1 end
    local y = box.y or 0
    a, b = interval(from.y, to.y - from.y, y - padding, y + box.h + padding, a, b)
    return a <= b and a or 1
end

return Collision
