-- Coordinates are metres, north is negative Z. Smoothing keeps all named junctions fixed.
local Paths = {}

local function point(a, b, t)
    return {x = a.x + t * (b.x - a.x), z = a.z + t * (b.z - a.z)}
end

function Paths.curve(coords, closed, passes)
    local points = {}
    for i = 1, #coords, 2 do points[#points + 1] = {x = coords[i], z = coords[i + 1]} end
    for _ = 1, passes or 2 do
        local next = closed and {} or {points[1]}
        for i = 1, closed and #points or #points - 1 do
            local a, b = points[i], points[i % #points + 1]
            next[#next + 1] = point(a, b, 0.25)
            next[#next + 1] = point(a, b, 0.75)
        end
        if not closed then next[#next + 1] = points[#points] end
        points = next
    end
    return points
end

function Paths.length(points)
    local total = 0
    for i = 2, #points do
        local a, b = points[i - 1], points[i]
        total = total + math.sqrt((b.x - a.x)^2 + (b.z - a.z)^2)
    end
    return total
end

return Paths
