local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Wear = require("games.linden.klint.arcade.wear")
local stock = require("games.linden.klint.arcade.stock")
local iron,steel = M.iron+0x353c3d, M.iron+0x797874
local tar,wall = M.roof+0x303338, M.exterior(M.plaster)+0x756f60

-- The delivery door opens on the exposed gable, clear of the stock shelves.
local function utility(k,b)
    local s = b.unit.outer
    local door = k:at(s*b.w/2,0,0,s*90)
    door:box(0,1.21,0,1.37,2.42,0.15,iron)
    door:box(0,1.2,0.08,1.14,2.26,0.041,steel)
    door:box(0,2.54,0.11,1.45,0.15,0.38,iron)
    door:box(0.39,1.05,0.15,0.19,0.049,0.089,iron)
    for i = 0,4 do door:box(0,1.6+i*0.095,0.107,0.78,0.049,0.044,iron) end
    local rear = k:at(0,0,-b.face,180)
    rear:box(0,0.23,0,b.w-0.36,0.47,0.12,iron)
    rear:box(0,2.83,0.02,b.w-0.36,0.099,0.12,steel)
    rear:box(0,2.04,0.04,1.39,0.94,0.14,steel)
    rear:rod(-0.15,2.04,0.11,-0.15,2.04,0.125,0.39,iron,10)
    for i = -3,3 do rear:box(-0.15,2.04+0.096*i,0.13,0.81,0.036,0.036,steel) end
    rear:cord(0.031,iron,{0.6,1.6,0.1, 0.6,1.32,0.09, 1.33,1.16,0.08, 1.55,1.36,0.08, 1.55,2.87,0.08})
end

-- Cut-metal emblems on the left end of each light box.
local function sign(k,b)
    local c = b.ink
    local function stroke(x,y,u,v)
        k:rod(x,y,0,u,v,0,0.022,c,4)
    end
    if b.trade == "news" then
        Paint.face(k,0,0,0,0.39,0.34,c)
        for i = -1,1 do Paint.face(k,0,i*0.086,0.01,0.29,0.038,b.paint) end
    elseif b.trade == "tires" then
        for _, r in ipairs({0.18,0.095}) do k:loop(0,0,0,r,r,0.024,c,true,12) end
    elseif b.trade == "keys" then
        k:loop(-0.13,0,0,0.09,0.09,0.023,c,true)
        stroke(-0.04,0,0.22,0)
        stroke(0.18,0,0.18,-0.1)
        stroke(0.08,0,0.08,-0.066)
    elseif b.trade == "deli" then
        for i = -1,1 do stroke(-0.2,i*0.089,0.2,i*0.089) end
        stroke(-0.21,0.1,-0.13,0.16)
        stroke(0.21,0.1,0.13,0.16)
        stroke(-0.13,0.16,0.13,0.16)
    elseif b.trade == "radio" then
        for i = -2,2 do
            local r = 0.21-0.065*math.abs(i)
            stroke(0.089*i,-r,0.089*i,r)
        end
    elseif b.trade == "coffee" then
        k:loop(0,0,0,0.15,0.2,0.024,c,true,12)
        stroke(-0.054,-0.17,0.054,0.17)
    elseif b.trade == "tools" then
        stroke(-0.12,-0.18,0.08,0.14)
        stroke(-0.11,0.06,0.23,0.23)
    else
        k:loop(0,0,0,0.19,0.19,0.024,c,true,12)
        stroke(0,0,0,0.14)
        stroke(0,0,0.09,-0.04)
    end
end

-- Press the stiffener out of the front sheet and taper both ends back into it.
local function fold(k,x,z)
    local left,right,tip = x-0.018,x+0.018,z+0.036
    local lo,hi = 0.195,1.025
    local a,b = lo+0.026,hi-0.026
    k:tri(left,lo,z, right,lo,z, x,a,tip, iron)
    k:tri(left,lo,z, x,a,tip, x,b,tip, iron)
    k:tri(left,lo,z, x,b,tip, left,hi,z, iron)
    k:tri(x,a,tip, right,lo,z, right,hi,z, iron)
    k:tri(x,a,tip, right,hi,z, x,b,tip, iron)
    k:tri(left,hi,z, x,b,tip, right,hi,z, iron)
end

-- The first and last ribs are hidden inside the posts.
local function ribs(k,w,z)
    local inset = k.detail == 0 and 1 or 0
    for i = inset,7-inset do
        local x = (i/7-0.5)*(w-0.66)
        if k.detail == 0 then fold(k,x,z-0.03)
        else k:box(x,0.61,z-0.02,0.036,0.83,0.052,iron) end
    end
end

return function(k,b)
    local w,z = b.w,b.face
    local paint = M.iron+b.paint
    k:box(0,0.08,0,w,0.16,2*z,iron)
    k:box(0,1.7,0.1-z,w-0.36,3.08,0.2,wall)
    k:box(0,3.36,0,w,0.24,b.d+0.08,tar)
    for s = -1,1,2 do
        k:box(s*(w/2-0.09),1.7,0,0.18,3.08,2*z,paint)
        k:box(s*(w/2-0.28),1.69,z-0.1,0.46,3.3,0.26,paint)
    end
    k:box(0,0.57,z-0.36,w-0.28,1.08,0.66,paint)
    k:bevel(0,1.1,z-0.29,w-0.29,0.1,0.88,steel,Wear.bevel)
    k:box(0,2.91,z-0.1,w-0.17,0.65,0.33,b.paint)
    k:box(0,2.56,z-0.1,w+0.08,0.07,0.92,iron)
    if k.detail > 1 then return end
    k:box(0,2.51,z-0.1,w-1.16,0.044,0.19,0x01000000+b.light)
    sign(k:at(0.49-w/2,2.91,z+0.11),b)
    k:box(0,3.19,z+0.06,w-0.14,0.058,0.095,b.ink)
    ribs(k,w,z)
    for s = -1,1,2 do
        k:box(s*w*0.37,1.77,z-0.1,0.059,1.42,0.12,steel)
        k:box(s*w*0.24,2.74,-0.14,1.58,0.072,0.18,0x01000000+b.light)
        k:box(s*w*0.24,2.81,-0.14,1.72,0.091,0.26,iron)
        k:rod(s*w*0.24,2.8,-0.14,s*w*0.24,3.32,-0.14,0.025,iron)
    end
    stock(k,b)
    if k.detail == 0 then utility(k,b) end
end
