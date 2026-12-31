local Turned = {}
local cos, sin, pi = math.cos, math.sin, math.pi

-- Remember where rounded geometry starts. Plain test meshes go without averaged normals.
function Turned.start(g)
    return g.smooth and g:triangles()
end

function Turned.finish(g, start, degrees)
    if start then g:smooth(degrees, start) end
end

-- Close the wall between two levels of radius and height around an upright axis. There are no caps to hide.
function Turned.band(g, x, y, z, r, lower, upper, sides, color)
    local ax, ay, az, bx, by, bz
    for i = 0, sides do
        local a = (i % sides) * 2 * pi / sides
        local u, v = cos(a) * r, sin(a) * r
        local cx, cy, cz = x + u*lower[1], y + r*lower[2], z + v*lower[1]
        local dx, dy, dz = x + u*upper[1], y + r*upper[2], z + v*upper[1]
        if ax then
            g:triangle(ax,ay,az, dx,dy,dz, cx,cy,cz, color)
            g:triangle(ax,ay,az, bx,by,bz, dx,dy,dz, color)
        end
        ax, ay, az, bx, by, bz = cx, cy, cz, dx, dy, dz
    end
end

-- Fill a level from its edge to a slightly raised middle.
function Turned.mound(g, x, y, z, r, edge, rise, sides, color)
    local radius, level = edge[1] * r, y + edge[2] * r
    local ax, az
    for i = 0, sides do
        local a = (i % sides) * 2 * pi / sides
        local bx, bz = x + radius * cos(a), z + radius * sin(a)
        if ax then g:triangle(x,level+rise*r,z, bx,level,bz, ax,level,az, color) end
        ax, az = bx, bz
    end
end

return Turned
