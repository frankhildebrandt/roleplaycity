local quad = require("games.linden.vehicles.surfaces").quad
local sqrt = math.sqrt
local Loft = {}

local function mirror(p)
    return {-p[1], p[2], p[3]}
end

-- Cars further away keep only some rows of a section.
function Loft.thin(rows, level, keep)
    if level == 0 then return rows end
    local few = {}
    for i, index in ipairs(keep) do few[i] = rows[index] end
    return few
end

-- Draw a face of the right half of the car and its mirror image on the left.
function Loft.face(g, a, b, c, d, colour)
    quad(g, a, b, c, d, colour)
    quad(g, mirror(d), mirror(c), mirror(b), mirror(a), colour)
end

-- Give each point of a curve its share of the way and the direction across it in the plane of the road. "side" turns
-- that direction: 1 for a curve round the car from the nose, -1 for one along the tail.
function Loft.frames(points, side)
    local frames, length = {}, 0
    for i, p in ipairs(points) do
        local a, b = points[math.max(1, i-1)], points[math.min(#points, i+1)]
        local dx, dz = b[1]-a[1], b[3]-a[3]
        local size = sqrt(dx*dx + dz*dz)
        if i > 1 then length = length + sqrt((p[1]-a[1])^2 + (p[3]-a[3])^2) end
        frames[i] = {x = p[1], y = p[2], z = p[3], nx = side*dz/size, nz = -side*dx/size, way = length}
    end
    for _, frame in ipairs(frames) do frame.share, frame.rest = frame.way/length, length-frame.way end
    return frames
end

-- Run a cross section along a curve. "section" gives rows of {out, up, colour} for a frame, always equally many. The
-- colour paints the strip that ends at its row. Open ends away from the middle of the car are closed.
function Loft.sweep(g, frames, side, section)
    local last, first
    for i, frame in ipairs(frames) do
        local rows = {}
        for j, p in ipairs(section(frame)) do
            rows[j] = {frame.x + p[1]*frame.nx, frame.y + p[2], frame.z + p[1]*frame.nz, colour = p[3]}
        end
        if last then Loft.skin(g, last, rows, side < 0) end
        first, last = first or rows, rows
        if i == 1 and frame.x > 0.01 then Loft.cap(g, rows, side < 0) end
    end
    if frames[#frames].x > 0.01 then Loft.cap(g, last, side > 0) end
end

function Loft.skin(g, a, b, flip)
    for j = 2, #a do
        local colour = b[j].colour
        if flip then Loft.face(g, a[j-1], a[j], b[j], b[j-1], colour)
        else Loft.face(g, a[j-1], b[j-1], b[j], a[j], colour) end
    end
end

-- Close the end of a section in the colour of its top by joining its rows from both sides towards the middle.
function Loft.cap(g, rows, flip)
    local i, j, colour = 1, #rows, rows[2].colour
    while j - i > 1 do
        local a, b, c, d = rows[i], rows[i+1], rows[j-1], rows[j]
        if flip then a, b, c, d = d, c, b, a end
        Loft.face(g, a, b, c, d, colour)
        i, j = i+1, j-1
    end
end

-- An upright plate at the distance x from the middle. Each pair of {y, z} gives its two edges along the way.
function Loft.plate(g, x, thickness, pairs, colour)
    local u, v, last = x-thickness/2, x+thickness/2, nil
    for i, pair in ipairs(pairs) do
        local a, b = pair[1], pair[2]
        local row = {{u,a[1],a[2]}, {v,a[1],a[2]}, {v,b[1],b[2]}, {u,b[1],b[2]}}
        if last then
            for j = 1, 4 do
                local k = j%4+1
                Loft.face(g, last[j], last[k], row[k], row[j], colour)
            end
        end
        if i == 1 then Loft.face(g, row[4], row[3], row[2], row[1], colour) end
        last = row
    end
    Loft.face(g, last[1], last[2], last[3], last[4], colour)
end

return Loft
