local Materials = require("games.linden.scenery.materials")
local Foliage = require("games.linden.scenery.nature.foliage")
local Shoots = require("games.linden.scenery.gardens.shoots")
local palettes = Materials.palette(Materials.leaves, {
    {0x34472d, 0x456331, 0x557638, 0x75914c, 0x91a858},
    {0x2d3e2d, 0x385337, 0x496a43, 0x5b8251, 0x7d9953},
    {0x35432c, 0x4d612f, 0x637b36, 0x859e48, 0x99ac57},
})
local sin, cos = math.sin, math.cos

-- Stitch the cut faces into one continuous hedge. The root flare follows the soil between stems.
local function seam(k, x, a, u, b, color)
    k:tri(x,a[1],a[2], x,a[3],a[4], u,b[3],b[4], color)
    k:tri(x,a[1],a[2], u,b[3],b[4], u,b[1],b[2], color)
end

local function cap(k, x, section, color, side)
    local bottom = section[1][1]
    k:tri(x,section[3][1]-0.29,0, x,bottom,0.23*side, x,bottom,-0.23*side, color)
    for i = 1, #section do
        local edge = section[i]
        k:tri(x,section[3][1]-0.29,0, x,edge[1],edge[2]*side, x,edge[3],edge[4]*side, color)
    end
end

return function(k, site, height)
    local colors = palettes[site.paint%#palettes+1]
    local n = math.ceil(site.width/(k.detail == 2 and 2 or 0.62))
    local previous, last
    for i = 0, n do
        local s = site.seed + i*7
        local u = (i/n-0.5)*site.width
        local ground = height(site:point(u,0))
        local y = ground - k.y
        local h = site.h*(0.94+0.029*cos(s*3.1)+0.018*sin(s))
        local w = 0.386+0.022*sin(s*5.7)
        local g, a, b, c = y-0.092, y+h*0.16, y+h*0.81, y+h*0.948
        local section = {
            {g,-0.23,a,-w}, {a,-w,b,-w}, {b,-w,c,-0.29}, {c,-0.29,c,0.29},
            {c,0.29,b,w}, {b,w,a,w}, {a,w,g,0.23},
        }
        if previous then
            for j, edge in ipairs(section) do
                local tone = 4-math.abs(j-4)
                seam(k, last,previous[j], u,edge, colors[tone])
            end
        end
        if i == 0 then cap(k, u, section, colors[2], -1) end
        if i == n then cap(k, u, section, colors[2], 1) end
        if i > 0 and k.detail < 2 then
            local t = (last+u)/2
            local x, z = k.x+t*k.c, k.z-t*k.s
            local base = height(site:point(t, 0))
            if k.detail == 0 then
                Shoots.trimmed(k, x,base,z, h,palettes,site.paint+i*3)
            else
                Foliage.spray(k.g, x,base+h*0.88,z, 0.414,0.18,s,colors,3,8)
            end
        end
        previous, last = section, u
    end
end
