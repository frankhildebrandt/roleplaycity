local Foliage = {}
local sin, cos = math.sin, math.cos

-- Hang small uneven tufts from the edge of a larger, shaded leaf mass.
function Foliage.tuft(g, x, y, z, w, h, angle, colors, tone, jitter)
    local ax, ay, az, bx, by, bz
    for i = 0, 6 do
        local a = angle + (i % 6) * math.pi / 3
        local u, v = cos(a) * w, sin(a) * w
        local width = 1 - (jitter or 0.16) * (1 - sin(a * 13.3))
        local cx, cy, cz = x + u * width, y - h * (0.32 + 0.29 * sin(a * 7.1)), z + v * width
        local dx, dy, dz = x + u * 0.73, y + h * (0.48 + 0.18 * cos(a * 4.3)), z + v * 0.73
        if ax then
            g:triangle(x,y-h,z, ax,ay,az, cx,cy,cz, colors[tone-1])
            g:triangle(ax,ay,az, bx,by,bz, dx,dy,dz, colors[tone])
            g:triangle(ax,ay,az, dx,dy,dz, cx,cy,cz, colors[tone])
            g:triangle(x,y+h,z, dx,dy,dz, bx,by,bz, colors[tone+1])
        end
        ax, ay, az, bx, by, bz = cx, cy, cz, dx, dy, dz
    end
end

function Foliage.cluster(g, x, y, z, w, h, seed, colors, tone, n)
    g:oval(x, y, z, w * 0.87, h, w * 0.84, 8, colors[tone])
    for i = 1, n do
        local a = seed + i * 2.4
        local r = w * (0.57 + 0.08 * sin(a * 5))
        local lift = 0.37 * cos(a * 3.8) - 0.065
        local size = 0.43 + 0.073 * sin(a * 12)
        local bx, by, bz = x + r * cos(a), y + h * lift, z + r * sin(a)
        local width, height = w * size, h * (0.56 + 0.11 * cos(a * 8))
        if i % 2 == 0 then
            g:oval(bx, by, bz, width, height, width * 0.87, 6, colors[lift > 0 and tone+1 or tone])
        else
            Foliage.tuft(g, bx, by, bz, width, height, a, colors, tone)
        end
    end
end

return Foliage
