local Wind = require("games.linden.environment.wind")
local Path = {}
local step, slack = 0.5, 0.05

-- How far something may slide with the wind from a place in the open and how much the ground rises until there. Whatever
-- leaves the slope of the first metre ends the way: a wall, a roof, a kerb, a trunk or the edge of a quay.
function Path.along(surface, x, y, z, longest)
    local slope, length = (surface(x + Wind.x, z + Wind.z) - y), 0
    if math.abs(slope) > 0.35 then return 0, 0 end
    for s = step, longest, step do
        local off = surface(x + Wind.x * s, z + Wind.z * s) - y - slope * s
        if math.abs(off) > slack then break end
        length = s
    end
    return length, slope * length
end

-- Whether nothing stands in the way of a leaf that sinks to this place from a height above it.
function Path.falls(surface, x, y, z, height)
    for i = 1, 4 do
        local up = height * i / 4
        local back = Path.lean * up
        if surface(x - Wind.x * back, z - Wind.z * back) > y + up then return false end
    end
    return true
end

-- A leaf moves by this share of its height with the wind, see shaders/drift.glsl.
Path.lean = 0.3

return Path
