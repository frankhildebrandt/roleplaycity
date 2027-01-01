local M = require("games.linden.scenery.materials")
local Drypoint = require("games.linden.klint.salons.drypoint")

-- Ribbed privacy screens stop direct sight lines from the pavement but leave a central aisle.
local function screens(b,s)
    local metal = M.iron+s.paint
    for side=-1,1,2 do
        local x = side*4.29
        b:wall(x,1.04,-3.69,4.76,2.06,0.095,metal)
        for i=-2,2 do
            local u = x+i*0.93
            b:box(u,1.32,-3.69,0.87,1.29,0.115,s.id=="ironmark" and 0x726760 or 0x828e94)
            b:box(u,0.42,-3.69,0.87,0.034,0.12,s.ink)
            if s.id=="threadline" then
                for j=-2,2 do
                    b:box(u+j*0.155,1.32,-3.69,0.086,1.28,0.14,j==0 and s.ink or s.paint)
                end
            else
                for j=1,3 do b:box(u,1.98-j*0.094,-3.69,0.54,0.038,0.145,metal) end
            end
        end
        for t=-1,1,2 do b:box(x+t*2.35,1.05,-3.69,0.074,2.1,0.17,s.ink) end
    end
end

local function salon(b,s)
    local brass = s.id=="brasscomb"
    for side=-1,1,2 do
        local x = side*1.76
        b:box(x,0.017,-4.26,0.044,0.009,8.48,s.paint)
        b:box(x+side*0.07,0.017,-4.26,0.025,0.009,8.48,s.ink)
        for _,z in ipairs({-4.62,-6.84}) do
            if brass or side==-1 or z< -6 then
                b:box(side*5.04,0.022,z,2.6,0.018,1.72,s.paint)
                for t=-1,1,2 do
                    b:box(side*6.92,1.79,z+t*0.79,0.089,1.45,0.048,0x01ffefcf)
                end
            end
        end
    end
    if brass then
        for i=-3,3 do
            b:box(i*0.48,3.54,-5.7,0.065,0.41,0.07,s.ink)
            b:box(i*0.48,3.25,-5.7,0.32,0.21,0.28,0x01ffe3ad)
        end
        b:light(0,3.02,-5.7,5.6,0xffdb9c,0.8)
    else
        for i=-6,6 do b:joint(i,0.015,-4.2,0.017,8.4,0.4) end
        for i=1,8 do b:joint(0,0.015,-i,14,0.017,0.4) end
    end
end

-- A copper drying rack with clipped sheets marks the way down from the gallery.
local function prints(b,s)
    for i=0,3 do
        local z = -1.02-i*0.86
        b:box(-6.962,1.65,z,0.072,1.09,0.77,s.paint)
        b:box(-6.918,1.65,z,0.018,0.97,0.68,0xefe1c9)
        for j=-4,4 do
            local length = 0.22+0.29*math.cos(j*0.39+i)^2
            b:box(-6.9,1.64+j*0.078,z,0.02,0.039,length,s.paint)
        end
        b:box(-6.89,2.16,z,0.081,0.16,0.13,s.ink)
    end
    b:box(-6.895,2.23,-2.31,0.078,0.078,3.42,s.ink)
end

return function(b)
    local s = b.site
    if not s.number then salon(b,s)
    elseif s.floor>0 then
        prints(b,s)
        Drypoint.build(b,s)
    else screens(b,s) end
end
