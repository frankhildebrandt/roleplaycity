local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local iron, zinc = M.iron+0x303636, M.iron+0x7d817c
local oak, cream = M.planks+0x76513a, 0xd7c5a5
local fabrics = {0x673230,0x354651,0x877254,0x413b36,0x3e564e,0xb19a76,0x87523b}

-- Both slopes face the sky. The sewn edge hangs below the frame at either side.
local function canvas(k,width,tint)
    local step = width/9
    for i = -4,4 do
        local x = i*step
        local color = i%2==0 and tint or cream
        for s = -1,1,2 do
            local a,b,z = x-step/2*s,x+step/2*s,0.54*s
            k:tri(a,2.38,0,a,2.16,z,b,2.16,z,color)
            k:tri(a,2.38,0,b,2.16,z,b,2.38,0,color)
            k:tri(a,2.38,0,b,2.16,z,a,2.16,z,color)
            k:tri(a,2.38,0,b,2.38,0,b,2.16,z,color)
            k:box(x,2.074,z,step,0.18,0.029,color)
        end
    end
    for s = -1,1,2 do
        local x = s*(width/2-0.18)
        k:box(x,1.19,0,0.055,2.38,0.055,iron)
        k:bevel(x,0.07,0,0.24,0.14,0.93,iron,0.023)
        if k.detail < 2 then
            for t = -1,1,2 do k:rod(x,1.89,0,x,2.13,t*0.52,0.021,zinc) end
        end
    end
end

local function coat(k,seed)
    local cloth = fabrics[seed%#fabrics+1]
    local hem = 0.46+seed%5*0.073
    k:box(0,(hem+1.66)/2,0,0.397,1.66-hem,0.118,cloth)
    for s = -1,1,2 do
        k:box(s*0.224,1.283,0,0.116,0.601,0.111,cloth)
    end
    k:rod(0,1.64,0,0,1.863,0,0.011,zinc)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        k:rod(s*0.255,1.565,0,0,1.741,0,0.019,oak)
        k:tri(0,1.416,s*0.064,0.103*s,1.661,s*0.064,-0.103*s,1.661,s*0.064,cream)
        if k.detail == 0 then Paint.face(k,s*0.114,hem+0.19,0.063,0.094,0.022,iron,14*s) end
    end
    if k.detail == 0 then Paint.face(k,0,(hem+1.47)/2,0.064,0.014,1.47-hem,zinc) end
end

local function clothing(k,item)
    canvas(k,3.98,fabrics[item.seed%4+1])
    k:rod(-1.83,1.865,0,1.83,1.865,0,0.032,zinc)
    for i = -2,2 do coat(k:at(i*0.612,0,0,7*(i%3)-6),item.seed+i) end
    if k.detail > 0 then return end
    k:bevel(0,0.144,0,3.46,0.104,0.653,oak,0.013)
    for i = -2,2 do
        for j = 1,2+i%2 do
            k:box(i*0.61,0.161+0.067*j,0,0.489,0.066,0.418,fabrics[(item.seed+i+j)%7+1],i*3+j)
        end
    end
end

local function chair(k,color)
    k:bevel(0,0.397,0,0.487,0.065,0.442,color,0.016)
    k:bevel(0,0.719,0.225,0.464,0.236,0.044,color,0.012)
    for s = -1,1,2 do
        local x = s*0.214
        k:rod(x,0.016,0.242,x,0.383,-0.208,0.022,iron)
        k:rod(x,0.016,-0.222,x,0.442,0.194,0.022,iron)
        k:rod(x,0.442,0.194,x,0.817,0.243,0.022,iron)
        if k.detail == 0 then k:rod(x,0.21,0,x*1.14,0.21,0,0.029,zinc) end
    end
end

local function cafe(k,item)
    local color = item.trim or fabrics[item.seed%5+1]
    canvas(k,3.21,color)
    k:post(0,0,0,0.26,0.067,iron)
    k:post(0,0.058,0,0.057,0.61,zinc)
    k:post(0,0.666,0,0.425,0.082,oak,nil,12)
    for s = -1,1,2 do
        chair(k:at(s*0.86,0,0,90*s),color)
        if k.detail == 0 then
            k:post(s*0.24,0.75,0,0.098,0.012,cream)
            k:post(s*0.24,0.762,0,0.044,0.081,cream,0.063)
            k:post(s*0.24,0.844,0,0.053,0.004,0x352418)
            k:loop(s*0.307,0.811,0,0.027,0.027,0.008,cream,true,7)
        end
    end
end

return {
    clothing = {3.98,1.11,2.38,draw=clothing},
    cafe = {3.21,1.11,2.38,draw=cafe,seat=0.86},
}
