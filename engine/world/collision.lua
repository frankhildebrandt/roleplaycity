local Collision = {}

function Collision.overlaps(box, x, z, radius)
    local dx = math.max(0, math.abs(box.x - x) - box.w / 2)
    local dz = math.max(0, math.abs(box.z - z) - box.d / 2)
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
    local a, b = interval(from.x, to.x - from.x, box.x - w, box.x + w, 0, 1)
    if a > b then return 1 end
    a, b = interval(from.z, to.z - from.z, box.z - d, box.z + d, a, b)
    if a > b then return 1 end
    a, b = interval(from.y, to.y - from.y, -padding, box.h + padding, a, b)
    return a <= b and a or 1
end

return Collision
