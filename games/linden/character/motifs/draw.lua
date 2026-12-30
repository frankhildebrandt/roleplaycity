-- Turn drawn motifs into pairs of edges. Drawings use millimetres with y pointing down, the cloth uses metres.
-- Each ink picks the zone that dyes a patch: the applique itself, a contrasting seam or the fittings.
local Draw = {}
local unit = 0.001

local function patch(ink, lift)
    return {ink = ink or "cloth", lift = 0.0006 + lift * 0.00012, left = {}, right = {}}
end

local function add(line, x, y)
    line[#line + 1], line[#line + 2] = x * unit, -y * unit
end

-- Rows of {y, left, right} from top to bottom.
function Draw.fill(rows, ink, lift)
    local p = patch(ink, lift or 8)
    for _, row in ipairs(rows) do
        add(p.left, row[2], row[1])
        add(p.right, row[3], row[1])
    end
    return p
end

-- A band of even width along the points. Bends keep their outline by averaging both directions.
function Draw.stripe(points, width, ink, lift)
    local p = patch(ink, lift or 9)
    for i, point in ipairs(points) do
        local before, after = points[math.max(1, i - 1)], points[math.min(#points, i + 1)]
        local dx, dy = after[1] - before[1], after[2] - before[2]
        local half = width / 2 / math.max(0.001, math.sqrt(dx * dx + dy * dy))
        add(p.left, point[1] + dy * half, point[2] - dx * half)
        add(p.right, point[1] - dy * half, point[2] + dx * half)
    end
    return p
end

-- The free form: two edges with the same number of points.
function Draw.facet(left, right, ink, lift)
    local p = patch(ink, lift or 8)
    for i = 1, #left do
        add(p.left, left[i][1], left[i][2])
        add(p.right, right[i][1], right[i][2])
    end
    return p
end

function Draw.dot(x, y, radius, ink, lift)
    local rows = {}
    for i = 0, 6 do
        local angle = math.pi * i / 6
        local reach = radius * math.max(0.12, math.sin(angle))
        rows[i + 1] = {y - radius * math.cos(angle), x - reach, x + reach}
    end
    return Draw.fill(rows, ink or "metal", lift or 12)
end

-- A part of a circle, given in degrees clockwise from the right.
function Draw.arc(radius, from, to, width, ink, lift)
    local points, count = {}, math.max(4, math.ceil(math.abs(to - from) / 15))
    for i = 0, count do
        local angle = math.rad(from + (to - from) * i / count)
        points[i + 1] = {radius * math.cos(angle), radius * math.sin(angle)}
    end
    return Draw.stripe(points, width, ink, lift)
end

function Draw.mirror(rows, side)
    if side > 0 then return rows end
    local result = {}
    for i, row in ipairs(rows) do result[i] = {row[1], -row[3], -row[2]} end
    return result
end

return Draw
