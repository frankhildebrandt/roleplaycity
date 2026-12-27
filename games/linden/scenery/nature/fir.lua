local Wood = require("games.linden.scenery.nature.wood")
local sin, cos = math.sin, math.cos
local needles = {
    {0x12263f36, 0x12315343, 0x123e674f, 0x124b7b5b, 0x12648c64},
    {0x122a4334, 0x1239553d, 0x124c6c47, 0x12607f50, 0x127d985d},
    {0x12213f3c, 0x122c524e, 0x123d655d, 0x12517d6b, 0x126d9580},
    {0x122e463d, 0x123e604c, 0x12527656, 0x12668a61, 0x128ca673},
}

-- A folded evergreen spray with a hanging tip and a raised spine.
local function bough(g, x, y, z, u, v, drop, spread, colors, tone)
    local ax, ay, az = x + u * 0.54, y - drop * 0.38, z + v * 0.54
    local bx, by, bz = x + u, y - drop * 0.83, z + v
    local cx, cy, cz = ax - v * spread, y - drop * 0.84, az + u * spread
    local dx, dy, dz = ax + v * spread, y - drop * 0.73, az - u * spread
    g:triangle(x,y,z, cx,cy,cz, ax,ay,az, colors[tone])
    g:triangle(x,y,z, ax,ay,az, dx,dy,dz, colors[tone])
    g:triangle(ax,ay,az, cx,cy,cz, bx,by,bz, colors[tone+1])
    g:triangle(ax,ay,az, bx,by,bz, dx,dy,dz, colors[tone+1])
    g:triangle(x,y,z, bx,by,bz, cx,cy,cz, colors[tone-1])
    g:triangle(x,y,z, dx,dy,dz, bx,by,bz, colors[tone-1])
    local r = math.sqrt(u*u + v*v) * 0.12
    if u * v > 0 then cx, cy, cz = dx, dy, dz end
    g:tube((cx+ax)*0.5, (cy+ay)*0.5, (cz+az)*0.5, cx+u*0.26, y-drop*1.12, cz+v*0.26, r, 0, 4, colors[tone])
end

-- Join the tips into one folded skirt when the smaller sprays can no longer be seen.
local function skirt(g, x, y, z, seed, radius, drop, n, colors, tone)
    local ax, ay, az
    for j = 0, n do
        local a = seed + (j % n) * 2 * math.pi / n
        local r = radius * (0.95 + 0.09 * sin(a * 31))
        local bx, bz = x + r * cos(a), z + r * sin(a)
        local by = y - drop * (0.96 + 0.14 * cos(a * 17.4))
        if ax then
            g:triangle(x,y,z, bx,by,bz, ax,ay,az, colors[tone])
            g:triangle(x,y-drop*0.68,z, ax,ay,az, bx,by,bz, colors[tone-1])
        end
        ax, ay, az = bx, by, bz
    end
end

-- Keep the skirt, taper, lean and leader fixed as the individual whorls disappear.
return function(g, x, y, z, tree, detail)
    local seed, h = tree.variant, tree.h
    local colors = needles[seed % #needles + 1]
    local bark = Wood.trunk(g, x, y, z, tree, detail, "fir")
    local start = math.max(2.15 / h, 0.16 + seed % 13 * 0.009)
    if detail == 0 and h * start > 2.6 then
        for i = 1, seed % 3 do
            local a = seed + i * 2.4
            local by = y + h * start - 0.22 * i
            local w = tree.w
            g:tube(x, by, z, x + w * cos(a), by + w * 0.25, z + w * sin(a), w * 0.13, w * 0.055, 5, bark)
        end
    end
    local radius = h * (0.127 + seed % 11 * 0.0046)
    local levels = detail == 2 and 2 or 6 + seed % 3
    local step = (1 - start) / levels
    for i = 1, levels do
        local t = (i - 1) / levels
        local base = start + step * (i - 1)
        local peak = math.min(1, base + step * (detail == 2 and 1.54 or 1.46))
        local tx, tz = Wood.axis(tree, peak)
        local r = radius * (1 - t * (0.79 + seed % 5 * 0.03))
        local tone = 2 + math.floor(t * 3)
        local cy = y + h * peak
        local cx, cz = x + tx, z + tz
        local n = detail == 2 and 5 or 7 - math.floor(t * 2)
        local depth = h * (peak - base)
        if detail == 2 then
            local dx, dz = Wood.axis(tree, base)
            g:tube(x + dx, y + h * base, z + dz, cx, cy, cz, r, 0, n, colors[tone])
        elseif detail == 1 then
            local drop = math.min(depth, (cy - y - 2.1) / 1.1)
            skirt(g, cx, cy, cz, seed + i * 2.4, r, drop, n, colors, tone)
        else
            if i == levels then
                g:tube(cx, cy - depth, cz, cx, cy, cz, r * 0.42, 0, 6, colors[4])
            end
            for j = 1, n do
                local a = seed + i * 2.4 + j * 2 * math.pi / n
                local length = r * (0.91 + 0.135 * sin(a * 31 + i))
                local u, v = cos(a) * length, sin(a) * length
                local drop = math.min(depth * (0.99 + 0.14 * cos(a * 17 + j)), (cy - y - 2.1) / 1.12)
                bough(g, cx, cy, cz, u, v, drop, 0.31 + sin(a * 13) * 0.06, colors, tone)
                if i < 3 then
                    g:tube(cx, cy - drop * 0.21, cz, cx + u * 0.72, cy - drop * 0.84, cz + v * 0.72,
                           tree.w * 0.145, 0, 4, bark)
                end
            end
        end
    end
end
