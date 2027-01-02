local Materials = require("games.linden.scenery.materials")
local Wood = require("games.linden.scenery.nature.wood")
local sin, cos = math.sin, math.cos
local needles = Materials.palette(Materials.needles, {
    {0x354b3b, 0x455e48, 0x577053, 0x66815e, 0x819970},
    {0x3d4e37, 0x516443, 0x667a4f, 0x798c59, 0x94a46c},
    {0x334b42, 0x436052, 0x557562, 0x66876e, 0x839f82},
    {0x3c513f, 0x4f674c, 0x647e59, 0x769066, 0x92a777},
})

-- One spray of needles, seen from above and from below. Its first corner sits on the wood.
local function fan(g, x, y, z, ax, ay, az, bx, by, bz, upper, lower)
    g:triangle(x,y,z, ax,ay,az, bx,by,bz, upper)
    g:triangle(x,y-0.004,z, bx,by,bz, ax,ay,az, lower)
end

-- Three sprays spread along a drooping bough and shorter twigs hang below it. Silver fir tips turn back upwards.
-- The middle distance keeps the broad upper side and the hanging twigs.
local function bough(g, x, y, z, u, v, drop, spread, colors, tone, up, detail)
    local tip = y - drop * (up and 0.50 or 0.80)
    local cx, cy, cz = x + u*0.50, y - drop*0.40, z + v*0.50
    local lx, lz, rx, rz = x + u*0.70 + v*spread, z + v*0.70 - u*spread, x + u*0.70 - v*spread, z + v*0.70 + u*spread
    local low = y - drop * (up and 0.62 or 0.86)
    local ex, ez = x + u*0.66, z + v*0.66
    if detail == 0 then
        fan(g, x,y,z, rx,low,rz, lx,low,lz, colors[tone], colors[tone-1])
        fan(g, cx,cy,cz, x+u-v*spread*0.55,tip,z+v+u*spread*0.55, x+u+v*spread*0.55,tip,z+v-u*spread*0.55, colors[tone+1], colors[tone])
        fan(g, x+u*0.22,y-drop*0.14,z+v*0.22, x+u*0.80-v*spread*1.25,low-drop*0.10,z+v*0.80+u*spread*1.25,
            x+u*0.86,tip,z+v*0.86, colors[tone], colors[tone-1])
    else
        g:triangle(x,y,z, x+u-v*spread,tip,z+v+u*spread, x+u+v*spread,tip,z+v-u*spread, colors[tone+1])
    end
    fan(g, x+u*0.12,y-drop*0.05,z+v*0.12, x+u*0.94,tip,z+v*0.94, ex,y-drop*1.25,ez, colors[tone], colors[tone])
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
        local tone = 2 + math.floor(t * 2.6)
        local n = 7 - math.floor(t * 3)
        local depth = peak - base
        local angle = seed + i * 2.4
        local cap = math.min(1, peak + step*0.31)
        skirt(g, x, cap, z, angle, r*0.50, (cap-base)*0.80, 4, colors, 2)
        for j = 1, n do
            local a = angle + (j + 0.16 * sin(j * 9.1 + seed)) * 2 * math.pi / n
            local length = r * (0.83 + 0.17 * sin(a * 31 + i))
            local u, v = cos(a) * length, sin(a) * length
            local drop = depth * (0.70 + 0.20 * cos(a * 17 + j)) * (i == 1 and 0.75 or 1)
            local y = peak - depth * (0.16 + 0.16 * sin(a * 11 + i * 3))
            bough(g, x, y, z, u, v, drop, 0.34 + sin(a * 13) * 0.08, colors, tone, form.name == "fir", detail)
            if detail == 0 and i < 3 then
                Wood.branch(g, x,y-drop*0.05,z, x+u*0.72,y-drop*0.55,z+v*0.72, form.width*0.145, bark)
            end
        end
    end
end
