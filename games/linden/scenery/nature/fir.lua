local Materials = require("games.linden.scenery.materials")
local Wood = require("games.linden.scenery.nature.wood")
local sin, cos = math.sin, math.cos
local needles = Materials.palette(Materials.needles, {
    {0x263f36, 0x315343, 0x3e674f, 0x4b7b5b, 0x648c64},
    {0x2a4334, 0x39553d, 0x4c6c47, 0x607f50, 0x7d985d},
    {0x213f3c, 0x2c524e, 0x3d655d, 0x517d6b, 0x6d9580},
    {0x2e463d, 0x3e604c, 0x527656, 0x668a61, 0x8ca673},
})

-- Fold two drooping side sprays around a raised spine. Silver fir tips turn back upwards.
local function bough(g, x, y, z, u, v, drop, spread, colors, tone, up)
    local ax, ay, az = x + u * 0.50, y - drop * 0.39, z + v * 0.50
    local bx, by, bz = x + u, y - drop * (up and 0.58 or 0.91), z + v
    for side = -1, 1, 2 do
        local k = side * spread
        local cx, cy, cz = ax - v*k, y - drop * (0.71 + k*0.25), az + u*k
        local dx, dy, dz = cx + u*0.25, y - drop*0.91, cz + v*0.25
        if side > 0 then
            g:triangle(x,y,z, cx,cy,cz, ax,ay,az, colors[tone])
            g:triangle(ax,ay,az, cx,cy,cz, dx,dy,dz, colors[tone])
            g:triangle(ax,ay,az, dx,dy,dz, bx,by,bz, colors[tone+1])
            g:triangle(x,y,z, bx,by,bz, dx,dy,dz, colors[tone-1])
            g:triangle(x,y,z, dx,dy,dz, cx,cy,cz, colors[tone-1])
        else
            g:triangle(x,y,z, ax,ay,az, cx,cy,cz, colors[tone])
            g:triangle(ax,ay,az, dx,dy,dz, cx,cy,cz, colors[tone])
            g:triangle(ax,ay,az, bx,by,bz, dx,dy,dz, colors[tone+1])
            g:triangle(x,y,z, dx,dy,dz, bx,by,bz, colors[tone-1])
            g:triangle(x,y,z, cx,cy,cz, dx,dy,dz, colors[tone-1])
        end
        if side * u * v > 0 then
            local mx, my, mz = ax - v*k*0.69, ay - drop*0.22, az + u*k*0.69
            local tx, ty, tz = dx + u*0.12, y - drop*(up and 0.86 or 1.07), dz + v*0.12
            Wood.branch(g, mx,my,mz, tx,ty,tz, drop*0.052, colors[tone])
        end
    end
end

-- The same bough from three triangles for the middle distance.
local function frond(g, x, y, z, u, v, drop, spread, colors, tone, up)
    local bx, by, bz = x + u, y - drop * (up and 0.58 or 0.91), z + v
    local cx, cy, cz = x + u*0.68 + v*spread, y - drop*0.91, z + v*0.68 - u*spread
    local dx, dy, dz = x + u*0.68 - v*spread, cy, z + v*0.68 + u*spread
    g:triangle(x,y,z, dx,dy,dz, bx,by,bz, colors[tone])
    g:triangle(x,y,z, bx,by,bz, cx,cy,cz, colors[tone+1])
    g:triangle(x,y-drop*0.2,z, cx,cy,cz, dx,dy,dz, colors[tone-1])
end

-- The dark core of a tier with an uneven rim fills the gaps between its boughs.
local function skirt(g, x, y, z, seed, radius, drop, n, colors, tone)
    local ax, ay, az
    for j = 0, n do
        local a = seed + (j % n) * 2 * math.pi / n
        local r = radius * (0.85 + 0.15 * sin(a * 31))
        local bx, bz = x + r * cos(a), z + r * sin(a)
        local by = y - drop * (0.94 + 0.06 * cos(a * 17.4))
        if ax then
            g:triangle(x,y,z, bx,by,bz, ax,ay,az, colors[tone])
            g:triangle(x,y-drop*0.68,z, ax,ay,az, bx,by,bz, colors[tone-1])
        end
        ax, ay, az = bx, by, bz
    end
end

return function(g, form, seed, detail)
    local colors = needles[seed % #needles + 1]
    local bark = Wood.trunk(g, form, seed, detail)
    local start = form.base + seed % 4 * 0.014
    local radius = form.radius * (0.94 + 0.06 * sin(seed * 15))
    local levels = form.limbs
    local step = (1 - start) / levels
    local build = detail == 0 and bough or frond
    if detail == 0 then
        for i = 1, 3 do
            local a = seed * 1.7 + i * 2.4
            local y = start - 0.01 + i*0.015
            local reach = form.width * (1.6 + 0.6*cos(a))
            local x, z = cos(a)*reach, sin(a)*reach
            Wood.branch(g, 0,y,0, x,y+0.009,z, form.width*0.16, bark)
            Wood.branch(g, x*0.6,y+0.005,z*0.6, x*0.84,y+0.025,z*0.84, form.width*0.08, bark)
        end
    end
    for i = 1, levels do
        local t = (i - 1) / levels
        local base = start + step * (i - 1) + t * (1 - t) * 0.09 * sin(seed + i * 4.1)
        local peak = math.min(1, base + form.lift * (1.09 - t * 0.06))
        local x, z = Wood.axis(form, seed, peak)
        local taper = form.name == "fir" and t^1.3 or t
        local r = radius * (1 - taper * (0.81 + seed % 4 * 0.03))
        local tone = 2 + math.floor(t * 3)
        local n = 7 - math.floor(t * 3)
        local depth = peak - base
        local angle = seed + i * 2.4
        local cap = math.min(1, peak + step*0.31)
        local core = i == 1 and 0.48 or 0.78
        skirt(g, x, cap, z, angle, r*core, cap-base-depth*(i == 1 and 0.38 or 0), 4, colors, tone)
        for j = 1, n do
            local a = angle + j * 2 * math.pi / n
            local length = r * (0.86 + 0.14 * sin(a * 31 + i))
            local u, v = cos(a) * length, sin(a) * length
            local drop = depth * (0.78 + 0.20 * cos(a * 17 + j))
            local y = peak - 0.062 * depth * (1 + sin(a * 11))
            build(g, x, y, z, u, v, drop, 0.29 + sin(a * 13) * 0.06, colors, tone, form.name == "fir")
            if detail == 0 and i < 3 then
                Wood.branch(g, x,peak-drop*0.21,z, x+u*0.72,peak-drop*0.81,z+v*0.72, form.width*0.145, bark)
            end
        end
    end
end
