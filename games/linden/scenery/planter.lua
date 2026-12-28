local Foliage = require("games.linden.scenery.nature.foliage")
local Materials = require("games.linden.scenery.materials")
local Wood = require("games.linden.scenery.nature.wood")
local cos, sin = math.cos, math.sin
local leaves = Materials.palette(Materials.leaves, {0x214732, 0x386340, 0x528147, 0x75a355, 0x96b95d})
local flowers = {
    {0xdb5057, 0xf17570, 0xff9a87}, {0x8273be, 0xa999df, 0xccc6f9},
    {0xf0af45, 0xfacf6b, 0xffe6a2}, {0xf0cfbd, 0xfdedda, 0xfffdf0},
}

-- Face each cupped bloom partly upwards and partly out towards the pavement.
local function bloom(g, x, y, z, a, r, color, near)
    local u, v = cos(a), sin(a)
    local ax, ay, az
    local n = near and 15 or 5
    for j = 0, n do
        local angle = a + (j % n) * 2 * math.pi / n
        local w = near and j % 3 == 0 and 0.50 or 1
        local s, t = cos(angle)*r*w, sin(angle)*r*w
        local out = r * (w * 0.49 - 0.25)
        local d = 0.8*out - 0.6*t
        local bx, by, bz = x+v*s+u*d, y+0.8*t+0.6*out, z-u*s+v*d
        if ax then g:triangle(x,y,z, ax,ay,az, bx,by,bz, color) end
        ax, ay, az = bx, by, bz
    end
    if near then
        local w = r * 0.23
        local dx, dz = x+u*w*0.5, z+v*w*0.5
        g:triangle(dx+u*w*0.6,y-w*0.8,dz+v*w*0.6, dx+v*w,y,dz-u*w, dx-v*w,y,dz+u*w, 0xf6ac39)
        g:triangle(dx-u*w*0.6,y+w*0.8,dz-v*w*0.6, dx-v*w,y,dz+u*w, dx+v*w,y,dz-u*w, 0xffde65)
    end
end

local function pot(g, x, y, z, r, near)
    local sides = near and 16 or 6
    g:tube(x,y,z, x,y+1.415*r,z, r*0.69,r, sides, Materials.concrete+0xb56548)
    if near then
        g:tube(x,y+1.28*r,z, x,y+1.50*r,z, r*1.04,r*1.07, 16, Materials.concrete+0xd9895c)
        g:tube(x,y+1.49*r,z, x,y+1.52*r,z, r*0.93,r*0.93, 12, Materials.soil+0x5a422f)
    end
end

-- Indoor pots stay still. Outdoors only stems and flowers share a wind root.
return function(g, x, y, z, scale, seed, detail)
    local r, near = 0.36 * scale, not detail or detail == 0
    pot(g, x,y,z, r, near)
    local base = y + r * 1.51
    if seed then g:plant(x, base, z, 1.71*r, 1.3) end
    local phase = seed or 0
    local colors = flowers[phase % #flowers + 1]
    Foliage.tuft(g, x,base+0.46*r,z, r*1.15,r*0.8, phase, leaves, 3, 7, near)
    for i = 1, near and 9 or 4 do
        local a = phase + 2.4 * i
        local d = (0.83 + 0.14 * sin(a * 2.3)) * r
        local h = (0.86 + 0.21 * cos(a * 4.7)) * r
        local dx, dz = d*cos(a), d*sin(a)
        if near then
            Foliage.spray(g, x+dx*0.78,base+h*0.46,z+dz*0.78, r*0.63,h*0.73, a, leaves, 3+i%2, 14)
        end
        if seed then
            local px, py, pz = x+dx*1.14, base+h*1.32, z+dz*1.14
            if near then
                Wood.branch(g, x+dx*0.46,base+0.47*r,z+dz*0.46, px,py,pz, r*0.06, 0x43703c)
            end
            bloom(g, px,py,pz, a, r*(0.218+0.05*sin(a)), colors[1+i%3], near)
        end
    end
    Foliage.spray(g, x,base+r*0.92,z, r*0.78,r*0.76, phase, leaves, 4, near and 20 or 8)
    if seed then
        if near then
            for i = 1, 4 do
                local a = phase + i * math.pi/2
                local px, pz = x+r*0.52*cos(a), z+r*0.52*sin(a)
                Wood.branch(g, x,base+r,z, px,base+r*1.52,pz, r*0.05, 0x43703c)
                bloom(g, px,base+r*1.52,pz, a, r*0.18, colors[i%3+1], true)
            end
        end
        g:still()
    end
end
