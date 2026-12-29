local M = require("games.linden.scenery.materials")
local iron,steel,pad = 0x252e34,0x939fa1,0x233d4a
local rubber,amber,red = 0x20262b,0xc79446,0x933f32

local function bar(k,x,y,z,half,radius,paint)
    k:rod(x-half,y,z,x+half,y,z,0.023,steel,8)
    for s=-1,1,2 do
        local u = x+s*(half-0.085)
        k:rod(u-0.051,y,z,u+0.051,y,z,radius,paint,16)
        k:rod(u-0.054,y,z,u+0.054,y,z,radius*0.68,rubber,12)
        k:rod(u-0.061,y,z,u+0.061,y,z,radius*0.27,steel,10)
    end
end

local function station(k,squat)
    k:box(0,0.016,0,2.95,0.027,3.54,rubber)
    k:box(0,0.035,0,1.3,0.016,3.53,M.planks+0xb18859)
    for s=-1,1,2 do
        local x = 0.6*s
        k:box(x,0.095,0,0.123,0.13,2.47,iron)
        k:box(x,1.24,-0.65,0.093,2.39,0.092,iron)
        k:box(x,1.22,-0.601,0.049,2.07,0.01,steel)
        for i=0,9 do k:box(x,0.39+i*0.19,-0.59,0.035,0.033,0.02,rubber) end
        local y = squat and 1.55 or 1.10
        k:box(x,y-0.052,-0.53,0.109,0.067,0.27,amber)
        k:box(x,y-0.563,-0.07,0.084,0.085,1.08,amber)
        k:rod(x,1.06,-0.65,x,0.14,-1.13,0.047,iron,6)
    end
    k:rod(-0.65,2.39,-0.65,0.65,2.39,-0.65,0.039,iron,10)
    bar(k,0,squat and 1.55 or 1.1,-0.49,1.11,0.227,squat and red or pad)
    if squat then return end
    for _,z in ipairs({-0.49,0.66}) do
        k:box(0,0.079,z,0.55,0.068,0.1,iron)
        k:box(0,0.25,z,0.105,0.33,0.105,steel)
    end
    k:box(0,0.407,0.075,0.362,0.071,1.50,iron)
    k:box(0,0.47,-0.175,0.366,0.083,1.02,pad)
    k:box(0,0.47,0.59,0.366,0.083,0.45,pad)
end

local function treadmill(k)
    k:box(0,0.113,0,0.96,0.185,2.11,iron)
    k:box(0,0.206,0,0.727,0.023,2.05,rubber)
    k:box(0,0.251,-0.89,0.905,0.149,0.35,pad)
    for s=-1,1,2 do
        local x = 0.433*s
        k:box(x,0.207,0,0.088,0.033,2.12,steel)
        k:box(x,0.229,0.91,0.09,0.022,0.144,amber)
        k:rod(x,0.15,-0.49,x,1.47,-0.85,0.045,steel,8)
        k:rod(x,1.13,-0.77,x,1.05,-0.099,0.038,iron,8)
        k:rod(x,1.13,-0.77,x,1.10,-0.51,0.04,amber,8)
    end
    k:box(0,1.39,-0.822,0.957,0.419,0.147,iron)
    k:box(0,1.435,-0.741,0.447,0.216,0.021,M.backlit+0x17464e)
    for i=-4,4 do
        local h = 0.039+0.012*(i+4)
        k:box(i*0.039,1.356+h/2,-0.727,0.027,h,0.009,0x0193d9bd)
    end
    k:box(0,1.235,-0.739,0.135,0.058,0.061,red)
end

local function rack(k)
    for s=-1,1,2 do
        k:box(1.67*s,0.475,0,0.083,0.95,0.569,iron)
        k:box(1.67*s,0.062,0,0.119,0.124,0.772,rubber)
    end
    for row=0,1 do
        local y,z = 0.36+row*0.459,0.167-row*0.33
        k:box(0,y,z,3.36,0.051,0.318,steel)
        for i=-3,3 do
            local r = 0.089+i*0.005+0.021*(1-row)
            bar(k,i*0.452,y+0.026+r,z,0.213,r,row==0 and iron or pad)
        end
    end
end

-- Keep collision dimensions and rendered equipment in one placement list.
return function(k,b)
    local function place(draw,x,z,w,d,yaw,variant)
        if b then b:solid(x,0.6,z,w,1.2,d)
        else draw(k:at(x,0,z,yaw),variant) end
    end
    for i=0,3 do place(treadmill,-15.52+2.74*i,47.55,0.96,2.11,180) end
    for _,x in ipairs({-14.34,-8.32}) do
        place(station,x,34.62,2.34,2.47,0,true)
        place(station,x,41.54,2.34,2.47,180,false)
    end
    for _,z in ipairs({20.51,25.4,30.1}) do
        place(rack,-15.19,z,3.43,0.78,0)
    end
end
