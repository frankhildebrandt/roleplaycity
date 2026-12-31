local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local drape = require("games.linden.klint.clubs.velvet")
local steel, brass, black = M.iron+0x353434, M.iron+0x9e7856, 0x16161a
local ruby = 0x18e11d25

-- Double-sided blades read from along the sidewalk, below the first fire escape.
local function blade(k,v)
    local ink = 0x18000000+v.ink
    k:bevel(0,0,0,0.15,1.3,1.12,M.iron+v.color,0.038)
    k:box(0,0.6,0,0.17,0.04,1.12,ink)
    k:box(0,-0.6,0,0.17,0.04,1.12,ink)
    for s = -1,1,2 do
        k:box(0,s*0.41,-0.75,0.09,0.065,0.54,steel)
        local f = k:at(s*0.105,0,0,90*s)
        if v.mark == "glass" then
            f:cord(0.023,ink,{-0.32,0.26,0, 0.32,0.26,0, 0,-0.04,0, -0.32,0.26,0})
            f:rod(0,-0.04,0,0,-0.32,0,0.025,ink)
            f:rod(-0.2,-0.32,0,0.2,-0.32,0,0.023,ink)
        elseif v.mark == "stone" then
            f:cord(0.031,ink,{-0.34,0.12,0, -0.18,0.29,0, 0.18,0.29,0, 0.34,0.12,0,
                             0,-0.33,0, -0.34,0.12,0, 0.34,0.12,0})
        elseif v.mark == "fan" then
            for i = -2,2 do
                f:rod(0,-0.27,0,math.sin(i*0.44)*0.46,0.32-math.abs(i)*0.09,0,0.031,ink)
            end
        else
            f:rod(0,-0.39,0,0,0.39,0,0.034,ink)
            f:loop(0,0,0,0.26,0.26,0.024,ink,true,12)
        end
    end
end

-- Frosted doors behind the entry canopy, with two narrow brass push plates.
local function doors(k,v)
    k:box(0,1.42,0.32,2.57,2.88,0.17,black)
    for s = -1,1,2 do
        local x = 0.58*s
        k:box(x,1.4,0.41,1.12,2.7,0.074,steel)
        Paint.face(k,x,1.69,0.456,0.84,1.69,M.glass+0x271f23)
        k:box(s*1.35,1.43,0.37,0.069,2.83,0.08,0x18000000+v.light)
        if k.detail == 0 then
            k:box(s*0.16,1.18,0.51,0.049,0.68,0.076,brass)
            Paint.face(k,x,0.23,0.46,1.04,0.19,brass)
            Paint.face(k,x,2.17,0.46,0.86,0.032,brass)
        end
    end
end

local function drinks(k)
    for j = 0,1 do
        local y = 0.98+j*0.65
        k:box(0,y,0.37,3.04,0.075,0.38,brass)
        k:box(0,y+0.05,0.32,2.9,0.033,0.09,0x18ecab69)
        for i = -5,5 do
            local h = 0.22+(i*7+j)%5*0.027
            local c = i%3==0 and 0x472821 or 0x2a3326
            k:post(i*0.24,y+0.04,0.44,0.069,h,c,nil,5)
            k:post(i*0.24,y+0.04+h,0.44,0.032,0.105,c,nil,5)
            Paint.face(k,i*0.24,y+0.15,0.516,0.098,0.12,0xb38b5b)
        end
    end
end

local function window(k,v)
    k:box(0,1.7,0.31,3.04,2.04,0.07,black)
    Paint.face(k,0,1.72,0.353,2.83,1.81,0x18000000+v.light)
    k:bevel(0,0.66,0.32,3.19,0.13,0.43,steel,0.03,0.016)
    if v.mark == "glass" then
        Paint.face(k,0,1.66,0.36,2.86,1.54,black)
        if k.detail == 0 then drinks(k) end
    elseif v.mark == "stone" then
        drape(k,0,0.82,0.407,2.76,1.79,0.042,11,0x711526,M.velvet)
        k:box(0,1.72,0.459,2.89,1.88,0.009,M.pane+0xffe6dd)
    elseif v.mark == "pole" then
        for i = -5,5 do k:box(0,1.71+i*0.161,0.41,2.87,0.14,0.13,steel) end
    else
        local n = v.mark == "fan" and 8 or 13
        for i = -n,n do
            local x = i*1.36/n
            k:box(x,1.7,0.391,1.25/n,1.83,0.097,i%2 == 0 and 0x4f1322 or 0x781c29,17)
        end
    end
    for s = -1,1,2 do k:box(s*1.45,1.71,0.45,0.043,1.96,0.068,brass) end
end

return function(k,v,club)
    local width = v.mark == "fan" and 10.08 or 6.32
    if not club or k.detail>1 then k:box(0,1.92,0.12,10.4,3.84,0.34,M.iron+v.color) end
    k:bevel(0,3.22,0.82,width,0.86,1.42,M.iron+v.color,0.066,0.028,true)
    k:box(0,2.83,1.54,width,0.037,0.045,0x18000000+v.light)
    if k.detail > 1 then return end
    if not club then doors(k,v) end
    blade(k:at(-4.93,3.28,1.13),v)
    for s = -1,1,2 do
        window(k:at(s*3.23,0,0),v)
        k:box(s*width/2,3.22,0.83,0.057,0.84,1.5,brass)
        k:box(s*1.22,2.76,1.23,0.74,0.047,0.084,v.mark == "glass" and 0x18ffd594 or ruby)
        k:box(s*4.86,2.33,0.45,0.076,0.53,0.081,0x18000000+v.light)
    end
    if v.mark == "fan" then
        for i = -15,15 do k:ball(i*0.32,3.57,1.562,0.044,0x18e59859) end
    end
end
