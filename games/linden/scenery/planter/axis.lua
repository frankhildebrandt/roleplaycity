local Axis = {}
local cos, sin, pi = math.cos, math.sin, math.pi

-- A flower looks along a unit axis. Return the point at a radius, an angle and a height in its own frame.
function Axis.frame(x, y, z, a, rise, r)
    local c, s = cos(a), sin(a)
    local out = math.sqrt(1 - rise*rise)
    return function(radius, angle, lift)
        local u, v, n = r*radius*cos(angle), r*radius*sin(angle), r*lift
        return x - s*u + c*rise*v + c*out*n, y - out*v + rise*n, z + c*u + s*rise*v + s*out*n
    end
end

-- Fan a ring of points around the axis. The outside of a trumpet faces the stem instead of the viewer.
function Axis.fan(g, at, sides, turn, lift, radius, height, color, outside)
    local x, y, z = at(0, 0, lift)
    local ax, ay, az = at(radius, turn, height)
    for i = 1, sides do
        local bx, by, bz = at(radius, turn + (i % sides) * 2*pi/sides, height)
        if outside then
            g:triangle(x,y,z, bx,by,bz, ax,ay,az, color)
        else
            g:triangle(x,y,z, ax,ay,az, bx,by,bz, color)
        end
        ax, ay, az = bx, by, bz
    end
end

return Axis
