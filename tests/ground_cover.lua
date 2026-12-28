local Reference = {}
local sin, cos = math.sin, math.cos

-- Bend individual blades away from a shared crown at the terrain height.
function Reference.grass(g, x, y, z, seed, size, n, ...)
    local colors = {...}
    for i = 0, n - 1 do
        local a = seed * 31 + i * 2.4
        local u, v = cos(a), sin(a)
        local span = size * (0.18 + i * 0.069)
        local h = size * (1 - i * (0.051 + 0.022 * sin(a * 5)))
        local w = size * (n < 6 and 0.095 or 0.06) * (1 + 0.22 * sin(a))
        local bx, bz = x + span * 0.27 * u, z + span * 0.27 * v
        local mx, my, mz = x + span * 0.53 * u, y + h * 0.61, z + span * 0.53 * v
        local tx, ty, tz = x + span * u, y + h, z + span * v
        g:triangle(bx,y-0.09,bz, mx-v*w,my,mz+u*w, tx,ty,tz, colors[i % 3 + 1])
        g:triangle(bx,y-0.09,bz, tx,ty,tz, mx+v*w,my,mz-u*w, colors[i % 3 + 2])
    end
end

-- Sweep paired leaflets over a curved spine and taper each frond towards its tip.
function Reference.fern(g, x, y, z, seed, h, ...)
    local green = {...}
    for i = 0, 5 do
        local a = seed * 53 + i * 2.4
        local u, v = cos(a) * h * 1.42, sin(a) * h * 1.42
        local lift = h * (1 - 0.07 * i)
        local ax, ay, az = x, y - 0.06, z
        for j = 1, 6 do
            local t = j / 6
            local bx, by, bz = x + u * t, y + lift * (3 - 2*t) * t * 0.9, z + v * t
            local w = 0.19 - 0.13 * t
            g:triangle(ax,ay,az, bx-v*w,by-h*0.09,bz+u*w, bx,by,bz, green[1 + j % 3])
            g:triangle(ax,ay,az, bx,by,bz, bx+v*w,by-h*0.09,bz-u*w, green[2 + j % 3])
            ax, ay, az = bx, by, bz
        end
    end
end

return Reference
