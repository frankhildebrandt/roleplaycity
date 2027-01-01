local M = require("games.linden.scenery.materials")
local stone = M.exterior(M.concrete)
local zinc = M.iron+0x474948
local leaves = M.palette(M.leaves,{0x3a5135,0x293f2d,0x526040})

-- Folded shades on the window heads, clear of the balcony above.
local function shade(k, x, y, z, w, color)
    local edge = z+0.82
    k:box(x,y-0.21,z+0.35, w,0.075,1.08,color,nil,0.43)
    k:hem(y-0.41, function()
        k:box(x,y-0.505,edge, w+0.014,0.19,0.072,color)
        k:panel(x,y-0.551,edge+0.056,w,0.037,0xbdaa86)
    end)
end

local function garden(k, x, y, z, seed)
    k:box(x,y+0.32,z+0.72, 2.18,0.45,0.52, M.exterior(M.planks)+0x533e2a)
    for i = -2,2 do
        local u = x+i*0.411
        local h = y+0.92+(seed+i*3)%7*0.068
        k:tube(u,y+0.5,z+0.72, u,h,z+0.72, 0.29,0.14,6,leaves[(seed+i)%3+1])
    end
end

local function residences(k, b, p, color, floors, step, count, gap)
    local z = b.d/2
    local width = b.w*(0.23+math.floor(p.seed/13)%5*0.04)
    local h = 0.62+math.floor(p.seed/7)%6*0.16
    local trim = p.seed%2 == 0 and stone+0x9e8d75 or zinc
    k:box(0,b.h+0.16,0, b.w+0.62,0.38,b.d+0.62, color)
    if p.seed%3 == 0 then
        for s = -1,1,2 do
            local x = s*(b.w-0.24)*0.3
            k:box(x,b.h+0.31+h/2,z-0.28, width*0.49,h,0.92, trim)
            k:box(x,b.h+0.31+h,z-0.28, width*0.54,0.18,1.05, color)
        end
    else
        for i = 1,3 do
            k:box(0,b.h+0.31+(i-0.5)*h/3,z-0.28, width*(1-i*0.19),h/3,0.93, trim)
        end
    end
    if k.detail > 0 then return end
    local pitch = 2+math.floor(p.seed/3)%3
    local fabric = M.wear+color%0x1000000
    for i = 1,math.min(6,floors) do
        local y = 4.12+(i-1)*step
        if (b.seed+i)%3 == 0 then
            local side = (p.seed+i)%2 == 0 and 1 or -1
            garden(k,side*(b.w-0.24)*0.3,y,z,p.seed+i)
        elseif i%pitch == 1 or p.kind == "hotel" then
            for j = 1,count do
                if (j+p.seed)%pitch == 0 then
                    shade(k,(j-(count+1)/2)*gap,y+step*0.82,z,gap*0.72,fabric)
                end
            end
        end
    end
end

-- Town houses only. The towers bring the order of their facade down to the shops.
return function(k, b, p, color)
    local rise = b.h-0.39-4.12
    local floors = math.max(1,math.floor(rise/3.2+0.5))
    local count = math.max(2,math.floor((b.w-0.24)/2.85))
    residences(k,b,p,color,floors,rise/floors,count,(b.w-0.24)/count)
end
