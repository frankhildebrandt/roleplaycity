local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local mat = require("games.linden.klint.airport.terminal.mat")
-- Sleeve the last 20 mm of each wall in steel, including the end of the hardwood bumper.
local F = {jamb=0.135}
F.recess = F.jamb-0.02
local iron,brass,teal = M.iron+0x303c40,0xb3935e,0x2d4648
local oak,stone = M.planks+0x614334,M.concrete+0x666860

-- Keep exterior runoff on the outside. Interior sills carry the window rails and the heaters.
function F.sill(k,w,side)
    local f=k:at(0,0,0,side==1 and 0 or 180)
    f:box(0,0.67,0.19,w-0.006,0.76,0.043,stone)
    f:box(0,0.16,0.215,w,0.26,0.06,iron)
    f:box(0,1.038,0.155,w,0.076,0.167,teal)
    f:box(0,1.039,0.239,w,0.022,0.015,brass)
    f:box(0,5.565,0.215,w-0.006,1.4,0.04,M.plaster+0x979487)
    f:box(0,4.76,0.238,w+0.006,0.21,0.09,iron)
    f:box(0,4.69,0.289,w,0.037,0.026,brass)
end

-- Two-tone glazed dado, kick plate and hardwood bumper below the existing stripe.
function F.dado(k,w,d)
    w = w-0.034
    k:box(0,0.728,0,w-0.006,1.39,d+0.034,M.plaster+0x586864)
    k:box(0,0.123,0,w,0.192,d+0.068,iron)
    k:bevel(0,1.37,0,w,0.114,d+0.089,oak,0.017)
    k:box(0,1.44,0,w,0.019,d+0.078,brass)
    k:box(0,2.18,0,w,0.068,d+0.031,0xc98b38)
    if k.detail>0 then return end
    k:box(0,1.294,0,w,0.019,d+0.047,0x293734)
    k:box(0,0.229,0,w,0.022,d+0.064,0x737973)
    k:box(0,2.117,0,w,0.016,d+0.024,teal)
    local n=math.ceil(w/1.26)
    for i=1,n-1 do
        local x=w*(i/n-0.5)
        k:box(x,0.77,0,0.017,1.09,d+0.044,teal)
        k:box(x,1.37,0,0.075,0.115,d+0.095,iron)
        k:box(x,1.37,0,0.018,0.018,d+0.103,brass)
    end
end

-- The pressed fins return into the backing plate. Both ends sit inside the header rails.
local function fold(k,x,z,u,v)
    local enamel = M.iron+0x7d8178
    k:tri(x,0.311,z, u,0.311,v, u,0.881,v, enamel)
    k:tri(x,0.311,z, u,0.881,v, x,0.881,z, enamel)
end

local function radiator(k)
    if k.detail>1 then return end
    k:bevel(0,0.596,0,1.91,0.63,0.17,iron,0.026)
    if k.detail==0 then
        for s=-1,1,2 do
            k:bevel(0,0.596+s*0.285,0.083,1.922,0.063,0.137,0x888d85,0.022)
            k:post(s*1.08,0.031,0,0.072,0.041,0x929990,nil,10)
            k:post(s*1.08,0.67,0,0.053,0.061,brass)
            k:rod(s*0.951,0.75,0,s*1.013,0.75,0,0.057,0x9f9e8d,8)
            k:post(s*1.08,0.824,0,0.049,0.035,0x555a59,nil,10)
        end
        for i=-10,10 do
            local x = i*0.089
            fold(k,x-0.028,0.082,x-0.017,0.143)
            fold(k,x-0.017,0.143,x+0.017,0.143)
            fold(k,x+0.017,0.143,x+0.028,0.082)
        end
    else
        for i=-10,10 do k:box(i*0.089,0.596,0.089,0.056,0.57,0.108,0x7d8178) end
    end
    for s=-1,1,2 do
        k:rod(0.94*s,0.75,0,1.08*s,0.75,0,0.037,brass)
        k:post(1.08*s,0.03,0,0.028,0.72,iron)
        k:post(1.08*s,0.77,0,0.055,0.074,0x9d8e74)
    end
end

local function service(k,w)
    if k.detail>1 then return end
    k:box(0,5.62,0,w,0.52,0.71,M.iron+0x576365)
    k:rod(-w/2,5.49,0.51,w/2,5.49,0.51,0.064,0x893e31,8)
    k:rod(-w/2,5.74,0.51,w/2,5.74,0.51,0.038,iron,8)
    local n=math.ceil(w/3.6)
    for i=0,n-1 do
        local x=w*((i+0.5)/n-0.5)
        k:box(x,5.63,0,0.073,0.625,0.79,iron)
        k:box(x,5.32,0.064,0.073,0.063,1.19,iron)
        k:post(x,5.32,0.616,0.018,0.96,iron)
        k:post(x,5.82,-0.27,0.018,0.47,iron)
        if k.detail==0 then
            k:box(x,6.204,0.616,0.19,0.09,0.13,iron)
            k:box(x,5.324,0.609,0.131,0.036,0.135,0x818b88)
            k:rod(x-0.065,5.49,0.51,x+0.065,5.49,0.51,0.089,iron,10)
            k:rod(x-0.052,5.74,0.51,x+0.052,5.74,0.51,0.055,0x88908d,8)
            for s=-1,1,2 do
                k:rod(x+s*0.078,5.49,0.51,x+s*0.096,5.49,0.51,0.073,brass,10)
                Paint.face(k,x,5.63+s*0.242,0.397,0.029,0.029,0xadada1,45)
            end
        end
        if i%2==0 then
            k:box(x+0.83,5.61,0.366,1.26,0.37,0.047,0x19282b)
            for j=-2,2 do k:box(x+0.83,5.61+0.065*j,0.4,1.17,0.023,0.046,0x7a8280) end
        end
    end
end

local function panelling(k,w,h)
    if k.detail>1 then return end
    k:box(0,(h+0.3)/2,0,w,h-0.3,0.115,oak)
    k:box(0,0.15,0,w,0.3,0.142,iron)
    k:box(0,h,0,w,0.117,0.18,iron)
    k:box(0,h-0.089,0,w,0.032,0.14,brass)
    local n=math.ceil(w/0.4)
    for i=0,n do k:box(w*(i/n-0.5),(h+0.3)/2,0,0.039,h-0.3,0.135,0x372a22) end
end

function F.install(site)
    site.part(panelling,74.7,17.225,0,9.24,3.8)
    site.part(panelling,81.47,17.225,0,2.39,2.53)
    site.part(panelling,77,16.775,180,8.34,4.12)
    site.part(panelling,69,9.865,180,5.66,3.68)
    site.part(panelling,91.81,11.72,-90,10.32,3.84)
    site.part(panelling,88.3,47.775,180,2.14,3.7)
    site.part(panelling,80.07,47.775,180,2.14,3.7)
    for _,x in ipairs({64.6,87.05}) do site.part(radiator,x,17.303,0) end
    for _,x in ipairs({57.32,70.08,80.18,94.73}) do site.part(radiator,x,0.31,0) end
    for _,v in ipairs({{76.1,18.05,0,29.3},{70.24,15.92,180,34.3},
                       {91.37,34.54,-90,14.84},{101.36,32.53,90,30.36}}) do
        site.part(service,unpack(v))
    end
    site.part(mat,84,1.61,0,4.65,2.59,-0.36,-1)
    site.part(mat,84,46.39,0,4.65,2.59,0.27,1)
    site.part(mat,84,28.27,0,4.13,2.14,-0.16)
    site.part(mat,89.35,24.21,90,3.15,2.14)
    site.part(mat,98,5.19,0,4.14,1.6)
end

return F
