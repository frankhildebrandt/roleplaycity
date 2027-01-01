local Outline = {}

-- Where two straight lines meet, each given by a place and a direction.
local function meet(p, d, q, e)
    local t = ((q[1]-p[1])*e[2] - (q[2]-p[2])*e[1]) / (d[1]*e[2] - d[2]*e[1])
    return {p[1] + t*d[1], p[2] + t*d[2]}
end

local function toward(p, q)
    local u, v = q[1]-p[1], q[2]-p[2]
    local length = math.sqrt(u*u + v*v)
    return u/length, v/length
end

-- Move the edges of a shape inwards, each by its own margin. Edge i starts at corner i.
local function inset(corners, margins)
    local lines, result, n = {}, {}, #corners
    for i, a in ipairs(corners) do
        local u, v = toward(a, corners[i % n + 1])
        local margin = type(margins) == "table" and margins[i] or margins
        lines[i] = {{a[1] - v*margin, a[2] + u*margin}, {u, v}}
    end
    for i = 1, n do
        local a, b = lines[(i-2) % n + 1], lines[i]
        result[i] = meet(a[1], a[2], b[1], b[2])
    end
    return result
end

-- An arc that touches both edges of a corner.
local function arc(before, p, after, radius, steps)
    local ax, ay = toward(p, before)
    local bx, by = toward(p, after)
    local half = math.acos(math.max(-1, math.min(1, ax*bx + ay*by))) / 2
    local cut, points = radius / math.tan(half), {}
    for i = 0, steps do
        local t = i/steps
        local u, w = (1-t)^2, t^2
        local reach = cut / (u + 2*t*(1-t)*math.sin(half) + w)
        points[i+1] = {p[1] + reach*(u*ax + w*bx), p[2] + reach*(u*ay + w*by)}
    end
    return points
end

-- Follow a convex shape counterclockwise with rounded corners. The same corners, steps and pieces always return the
-- same number of places, so two outlines can be joined. Each place names its corner or its edge. An open way ends at the
-- last corner, and both of its ends stay square.
function Outline.round(corners, margins, radius, steps, pieces, open)
    local shape, n, result = inset(corners, margins), #corners, {}
    local function bend(i)
        if open and (i == 1 or i == n) then return {shape[i]} end
        return arc(shape[(i-2) % n + 1], shape[i], shape[i % n + 1], radius, steps)
    end
    local first = bend(1)
    local current = first
    for i = 1, n do
        for _, p in ipairs(current) do result[#result+1] = {p[1], p[2], corner = i} end
        if open and i == n then return result end
        local after = i == n and first or bend(i+1)
        local a, b = current[#current], after[1]
        for k = 1, pieces[i]-1 do
            result[#result+1] = {a[1] + (b[1]-a[1])*k/pieces[i], a[2] + (b[2]-a[2])*k/pieces[i], edge = i}
        end
        current = after
    end
    result[#result+1] = result[1]
    return result
end

function Outline.circle(x, y, radius, steps)
    local points = {}
    for i = 0, steps do
        local a = 2*math.pi*i/steps
        points[#points+1] = {x + radius*math.cos(a), y + radius*math.sin(a)}
    end
    return points
end

return Outline
