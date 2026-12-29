local Parts = {}
local sin, cos, pi = math.sin, math.cos, math.pi

-- Turn each section perpendicular to the local tangent before wrapping it onto the fitted surface.
function Parts.wire(mesh, point, path, gauge, color, closed)
    local first, last
    for i, p in ipairs(path) do
        local a = path[i-1] or (closed and path[#path] or p)
        local b = path[i+1] or (closed and path[1] or p)
        local dx, dy, dz = b[1]-a[1], b[2]-a[2], b[3]-a[3]
        local planar = math.sqrt(dx*dx+dy*dy)
        local length = math.sqrt(planar*planar+dz*dz)
        local u, v, slope = dy/planar, -dx/planar, dz/length
        local row = {}
        for j = 0, 7 do
            local angle = j*pi/4
            local w, d = gauge*cos(angle), gauge*sin(angle)
            local x, y = p[1]+u*w+v*d*slope, p[2]+v*w-u*d*slope
            local z = p[3]+d*planar/length
            row[j+1] = point and point(x, y, z) or {x, y, z}
        end
        row[9] = row[1]
        if last then mesh:strip(last, row, color) else first = row end
        last = row
    end
    if closed then mesh:strip(last, first, color) end
end

-- Each row gives the depth, two half-extents and the finish of a clipped rectangular face.
function Parts.plate(mesh, point, rows)
    local last
    for _, row in ipairs(rows) do
        local out, w, h, color = unpack(row)
        local d = math.min(w, h)*.23
        local ring
        if w == 0 then
            local p = point(0, 0, out)
            ring = {p, p, p, p, p, p, p, p}
        else
            ring = {point(d-w, h, out), point(w-d, h, out), point(w, h-d, out), point(w, d-h, out),
                    point(w-d, -h, out), point(d-w, -h, out), point(-w, d-h, out), point(-w, h-d, out)}
        end
        ring[9] = ring[1]
        if last then mesh:strip(last, ring, color) end
        last = ring
    end
end

-- Keep the bore open even on the simplified pendant fittings.
function Parts.eye(mesh, point, radius, gauge, metal, edge, sides)
    local inner, outer = radius-gauge, radius+gauge
    mesh:loft({
        {-gauge, radius, radius}, {0, outer, outer, metal}, {gauge, radius, radius, edge},
        {0, inner, inner, metal}, {-gauge, radius, radius, metal},
    }, sides or 16, function(x, out, z) return point(x, -z, out) end)
end

return Parts
