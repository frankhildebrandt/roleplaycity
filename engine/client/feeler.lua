local Feeler = {}
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt
-- Share of the line that one radian of room beside it is worth, how much less height counts, and the samples on a line.
local worth, level, samples = 0.8, 4, 12

-- Return the distance at which the view would rest if it came closer the nearer this box lies beside its line.
local function approach(box, line, limit)
    local x, z, u, v = line.x - box.x, line.z - box.z, line.dx, line.dz
    if box.cos then
        x, z, u, v = box.cos * x - box.sin * z, box.sin * x + box.cos * z,
            box.cos * u - box.sin * v, box.sin * u + box.cos * v
    end
    local w, d, h = box.w / 2 + line.padding, box.d / 2 + line.padding, box.h / 2 + line.padding
    local y = line.y - (box.y or 0) - box.h / 2
    for i = 1, samples do
        local s = line.length * i / samples
        if s >= limit then break end
        local a = max(0, abs(x + u * s) - w)
        local b = max(0, abs(z + v * s) - d)
        local c = max(0, abs(y + line.dy * s) - h) * level
        limit = min(limit, s + worth * line.length * sqrt(a * a + b * b + c * c) / s)
    end
    return limit
end

-- Return the share of the line from a figure to its camera that leaves room to turn or to walk on. Obstacles beside the
-- line shorten it gradually before they cut it, so the view never has to jump in front of them.
function Feeler.reach(world, from, to, padding)
    local dx, dy, dz = to.x - from.x, to.y - from.y, to.z - from.z
    local length = sqrt(dx * dx + dy * dy + dz * dz)
    if length < 1e-6 then return 1 end
    local line = {x = from.x, y = from.y, z = from.z, dx = dx / length, dy = dy / length, dz = dz / length,
                  length = length, padding = padding}
    local x, z, span = from.x + dx / 2, from.z + dz / 2, length * 0.25 / worth + padding
    local wide, deep, limit = abs(dx) / 2 + span, abs(dz) / 2 + span, length
    world:solids(x - wide, z - deep, x + wide, z + deep, function(box)
        local size = (box.w + box.d) / 2
        if abs(box.x - x) < wide + size and abs(box.z - z) < deep + size then limit = approach(box, line, limit) end
    end)
    return limit / length
end

return Feeler
