local cos, sin, pi, sqrt = math.cos, math.sin, math.pi, math.sqrt
local Loft = {}

-- Join loops of points into one skin without hidden caps. A loop runs counterclockwise when seen from the next one.
-- One color covers the skin, a list colors each strip along it. A pinched loop has shrunk to its centre.
function Loft.skin(k, loops, color)
    for i = 2, #loops do
        local from, to = loops[i-1], loops[i]
        for j = 1, #from do
            local n = j%#from + 1
            local a, b, c, d = from[j], from[n], to[n], to[j]
            local shade = type(color) == "table" and color[j] or color
            if not from.pinched then k:tri(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], shade) end
            if not to.pinched then k:tri(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3], shade) end
        end
    end
end

function Loft.pinch(x, y, z, sides)
    local loop = {pinched = true}
    for j = 1, sides do loop[j] = {x, y, z} end
    return loop
end

local function unit(x, y, z)
    local n = sqrt(x*x + y*y + z*z)
    return x/n, y/n, z/n
end

-- Follow the direction of the path. Bends take the mean of both neighbours.
local function heading(path, i)
    local a, b, c = 0, 0, 0
    for n = math.max(i-1,1), math.min(i,#path/3-1) do
        local d, e, f = unit(path[n*3+1]-path[n*3-2], path[n*3+2]-path[n*3-1], path[n*3+3]-path[n*3])
        a, b, c = a+d, b+e, c+f
    end
    return unit(a, b, c)
end

-- Sweep a round section along a polyline of x, y, z. The radius may change per point.
-- Closed ends get a cap, "tip" leaves out the hidden one at the start.
function Loft.tube(k, path, radius, color, sides, closed)
    local loops = {}
    local u, v, w
    for i = 1, #path/3 do
        local a, b, c = heading(path, i)
        if not u then
            if math.abs(c) < 0.9 then u, v, w = b, -a, 0 else u, v, w = 0, c, -b end
        end
        local along = u*a + v*b + w*c
        u, v, w = unit(u-a*along, v-b*along, w-c*along)
        local p, q, s = b*w-c*v, c*u-a*w, a*v-b*u
        local r = type(radius) == "table" and radius[i] or radius
        local x, y, z = path[i*3-2], path[i*3-1], path[i*3]
        local loop = {}
        for j = 1, sides do
            local t = (j-0.5)*2*pi/sides
            local m, n = r*cos(t), r*sin(t)
            loop[j] = {x+m*u+n*p, y+m*v+n*q, z+m*w+n*s}
        end
        loops[#loops+1] = loop
    end
    if closed == true then table.insert(loops, 1, Loft.pinch(path[1], path[2], path[3], sides)) end
    if closed then
        loops[#loops+1] = Loft.pinch(path[#path-2], path[#path-1], path[#path], sides)
    end
    Loft.skin(k, loops, color)
end

-- Turn a closed profile of z and radius around an axle. It runs from the right side over the rim to the left.
-- Without angles the wheel closes, otherwise it covers the arc between them.
function Loft.turn(k, x, y, profile, segments, color, from, to)
    local start, span, loops = from or 0, to and to-from or 2*pi, {}
    for i = 0, segments do
        local t = start + span*i/segments
        local c, s, loop = cos(t), sin(t), {}
        for j, point in ipairs(profile) do loop[j] = {x+point[2]*c, y+point[2]*s, point[1]} end
        loops[i+1] = loop
    end
    if not to then loops[#loops] = loops[1] end
    Loft.skin(k, loops, color)
end

-- Give the round sections drawn by the callback one smooth highlight in the near mesh. Steep steps keep their edge.
function Loft.round(k, draw)
    local first = k.detail == 0 and k.g.smooth and k.g:triangles()
    draw()
    if first then k.g:smooth(62, first) end
end

-- Close the front of a lamp with a shallow lens towards positive or negative X.
function Loft.lens(k, x, y, z, across, up, deep, color, sides)
    local loops, way = {}, deep < 0 and -1 or 1
    for i = 0, 2 do
        local a, loop = i*pi/6, {}
        for j = 1, sides do
            local t = (j-0.5)*2*pi/sides
            loop[j] = {x+deep*sin(a), y+up*cos(a)*sin(t), z-way*across*cos(a)*cos(t)}
        end
        loops[i+1] = loop
    end
    loops[4] = Loft.pinch(x+deep, y, z, sides)
    Loft.skin(k, loops, color)
end

return Loft
