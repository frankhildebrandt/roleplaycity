local cos, sin, rad = math.cos, math.sin, math.rad
-- Closed outlines as lists of {x, y}, counterclockwise and about two units wide.
local Outline = {}

function Outline.arc(x, y, radius, from, to, steps)
    local points = {}
    for i = 0, steps do
        local a = rad(from + (to-from)*i/steps)
        points[i+1] = {x + radius*cos(a), y + radius*sin(a)}
    end
    return points
end

function Outline.disc(x, y, radius, corners)
    return Outline.arc(x, y, radius, 0, 360 - 360/corners, corners - 1)
end

-- Complete the right half, which runs upwards from one point on the axis to another one.
function Outline.mirror(half)
    local points = {unpack(half)}
    for i = #half-1, 2, -1 do points[#points+1] = {-half[i][1], half[i][2]} end
    return points
end

-- The same piece on the other side of the axis.
function Outline.flip(points)
    local other = {}
    for i, p in ipairs(points) do other[#points+1-i] = {-p[1], p[2]} end
    return other
end

function Outline.turn(degrees, points)
    local c, s, turned = cos(rad(degrees)), sin(rad(degrees)), {}
    for i, p in ipairs(points) do turned[i] = {p[1]*c - p[2]*s, p[1]*s + p[2]*c} end
    return turned
end

-- Widen a line to a band. Its two edges hold one point each per point of the line.
function Outline.band(line, half)
    local count, points = #line, {}
    for i, p in ipairs(line) do
        local a, b = line[math.max(1, i-1)], line[math.min(count, i+1)]
        local dx, dy = b[1]-a[1], b[2]-a[2]
        local u, v = dy*half/math.sqrt(dx*dx+dy*dy), dx*half/math.sqrt(dx*dx+dy*dy)
        points[i], points[2*count+1-i] = {p[1]+u, p[2]-v}, {p[1]-u, p[2]+v}
    end
    return points
end

-- One full swell from the left to the right.
function Outline.wave(y, reach, height, half, steps)
    local line = {}
    for i = 0, steps do
        local t = i/steps
        line[i+1] = {reach*(2*t-1), y + height*sin(rad(360*t))}
    end
    return Outline.band(line, half)
end

-- Move every edge of a closed outline inwards by the same distance.
function Outline.inset(points, distance)
    local moved, count = {}, #points
    for i, p in ipairs(points) do
        local a, b = points[(i-2)%count+1], points[i%count+1]
        local ux, uy, vx, vy = p[1]-a[1], p[2]-a[2], b[1]-p[1], b[2]-p[2]
        local u, v = math.sqrt(ux*ux+uy*uy), math.sqrt(vx*vx+vy*vy)
        ux, uy, vx, vy = ux/u, uy/u, vx/v, vy/v
        local share = distance / math.max(0.4, 1 + ux*vx + uy*vy)
        moved[i] = {p[1] - (uy+vy)*share, p[2] + (ux+vx)*share}
    end
    return moved
end

return Outline
