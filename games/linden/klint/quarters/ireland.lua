local M = require("games.linden.scenery.materials")
local face = require("games.linden.scenery.traces.paint").face
local Patina = require("games.linden.klint.quarters.patina")
local navy, pine, red = M.planks+0x173749, M.planks+0x195345, M.planks+0x963c32
local iron, brass, cream = M.iron+0x243336, 0xd5a657, 0xf1dfb8

-- Both faces of the cloth are visible. The short pieces let it wave.
local function tricolour(k,x,z)
    local colors = {0x149062,0xfff9e9,0xf2893b}
    local high,low = 7.72,6.3
    for i=1,9 do
        local a,b,color = x+(i-1)*0.29,x+i*0.29,colors[math.ceil(i/3)]
        k:tri(a,high,z,a,low,z,b,high,z,color)
        k:tri(b,high,z,a,low,z,b,low,z,color)
        k:tri(a,high,z,b,high,z,a,low,z,color)
        k:tri(b,high,z,b,low,z,a,low,z,color)
    end
end

-- A mooring line hangs over the cleat, with dark whipping on its free end.
local function line(k)
    local hemp = M.wear+0xc49961
    k:tube(0,1.465,0.261,0,1.465,0.419,0.038,0.031,8,iron)
    k:ball(0,1.492,0.422,0.056,M.iron+0x475553,0.066)
    k:loop(0,1.208,0.34,0.177,0.318,0.041,hemp,true)
    k:rod(-0.177,1.208,0.34,-0.143,0.7,0.37,0.024,hemp)
    k:rod(-0.143,0.7,0.37,-0.137,0.61,0.375,0.027,navy)
end

-- The mast sits on the pier beside the working hoist.
local function warehouse(k,b)
    local x = b.w/6
    k:box(x,5.68,0.27,0.32,0.96,0.14,iron)
    k:rod(x,5.28,0.3,x,6.08,1.42,0.044,iron)
    k:rod(x,6.08,0.3,x,6.08,1.42,0.055,iron)
    k:post(x,6,1.42,0.044,1.88,cream)
    k:ball(x,7.88,1.42,0.085,brass)
    k:flag(x,1.42,function() tricolour(k,x,1.42) end)
    for side=-1,1,2 do
        k:box(side*2.39,1.85,0.13,0.23,3.34,0.29,pine)
        if k.detail==0 then
            for i=1,3 do face(k,side*2.39,i*0.91,0.286,0.24,0.095,brass) end
            Patina.runs(k,side*2.39,0.862,0.281,0.31,M.wear+0x47786a)
            Patina.chip(k,side*2.39,0.439+side*0.08,0.281,0.22,0.146,0xb78256)
        end
    end
    if k.detail==0 then line(k:at(-2.39,0,0)) end
    k:box(0,3.57,0.22,5.21,0.24,0.49,pine)
end

-- Suspend the lanterns from the existing awning rail.
local function lantern(k,x)
    k:post(x,2.39,1.3,0.12,0.29,0x18ffca7b,0.17,6)
    k:post(x,2.65,1.3,0.22,0.14,iron,0.06,6)
    if k.detail>0 then return end
    k:post(x,2.35,1.3,0.14,0.055,brass)
    for s=-1,1,2 do
        k:rod(x+s*0.12,2.39,1.3,x+s*0.17,2.66,1.3,0.019,iron)
    end
end

-- Alternate which strand crosses over the other along the fascia.
local function braid(k)
    for i=-9,9 do
        local x = i*0.62
        for s=-1,1,2 do
            local a = s*24
            face(k,x,3.78,0.44,0.7,0.06,brass,a)
            if s==2*(i%2)-1 then
                face(k,x,3.78,0.45,0.31,0.112,navy,a)
                face(k,x,3.78,0.46,0.32,0.06,cream,a)
            end
        end
    end
end

local function loft(k,b)
    local w = b.w-0.7
    k:box(0,3.78,0.24,w,0.52,0.38,navy)
    k:box(0,4.05,0.26,w+0.14,0.09,0.49,brass)
    k:box(0,2.79,1.3,w,0.21,0.13,navy)
    face(k,0,2.73,1.375,w,0.038,cream)
    local span = b.w-4.48
    for i=0,3 do
        local x = 1.52+(i/3-0.5)*span
        k:box(x,1.88,0.14,0.15,2.53,0.19,navy)
        if i==0 or i==3 then lantern(k,x) end
        if k.detail==0 then face(k,x,1.82,0.244,0.032,2.04,brass) end
    end
    k:box(1.52,0.43,0.13,span+0.18,0.5,0.27,navy)
    if k.detail>0 then return end
    braid(k)
    -- A chalk tally survives above the scraped lower boards.
    for i=0,3 do face(k,4.36+i*0.07,0.5,0.271,0.021,0.166,cream,4-i*3) end
    face(k,4.47,0.498,0.277,0.376,0.026,cream,21)
    Patina.chip(k,4.02,0.397,0.271,1.24,0.134,0x966345)
    Patina.chip(k,-1.47,0.522,0.271,0.72,0.085,0xb9986c)
end

-- Fix the boxes below the sills, with trailing leaves over the outer lip.
local function flowers(k,x,y,z,color)
    k:box(x,y,z+0.07,1.84,0.28,0.56,pine)
    k:box(x,y+0.12,z+0.18,1.93,0.065,0.42,cream)
    for i=-2,2 do
        local u = x+i*0.34
        local h = y+0.21+0.06*(i%2)
        k:oval(u,h,z+0.24,0.27,0.17,0.26,4,M.leaves+0x49713a)
        if k.detail==0 then
            k:ball(u,h+0.105,z+0.39,0.102,color)
            k:ball(u-0.12,h+0.04,z+0.43,0.064,cream)
            k:oval(u+0.1,h-0.18,z+0.43,0.067,0.21,0.068,4,M.leaves+0x719646)
        end
    end
end

local function terrace(k,b)
    local bay = b.w*0.17
    for s=-1,1,2 do
        flowers(k,bay+s*1.09,4.22,0.94,0xec6661)
        k:box(s*1.19,1.88,0.1,0.17,2.7,0.24,red)
        k:box(s*1.19,0.42,0.12,0.25,0.49,0.3,red)
        if k.detail==0 then
            Patina.chip(k,s*1.19,0.659,0.276,0.233,0.082+s*0.028,0xcd9361)
            Patina.runs(k,s*1.19,0.539,0.276,0.24+s*0.072,0x63302c)
        end
    end
    flowers(k,-b.w*3/8,7.5,0.18,0xb99ce2)
    if k.detail>0 then return end
    for i=-3,3 do
        k:rod(0,2.46,0.24,i*0.245,2.87,0.24,0.017,brass)
    end
end

-- Two quick gulls stencilled on the workshop's second pane.
local function gull(k,x,y,w)
    local z = 0.097
    k:tri(x-w*0.5,y+w*0.12,z, x,y,z, x-w*0.22,y+w*0.19,z,cream)
    k:tri(x-w*0.22,y+w*0.19,z, x,y,z, x,y+w*0.088,z,cream)
    k:tri(x,y,z, x+w*0.25,y+w*0.16,z, x,y+w*0.088,z,cream)
    k:tri(x+w*0.25,y+w*0.16,z, x,y,z, x+w*0.52,y+w*0.08,z,cream)
end

local function workshop(k,b)
    for s=-1,1,2 do
        flowers(k,s*b.w/4,4.43,0.16,0xe89149)
    end
    lantern(k,-1.52)
    if k.detail>0 then return end
    gull(k,-0.68,1.332,1.03)
    gull(k,0.28,1.682,0.637)
    Patina.runs(k,-0.56,1.418,0.103,0.201,cream)
    Patina.chip(k,-0.74,0.747,0.226,1.612,0.106,M.iron+0x874631)
    Patina.chip(k,0.599,0.673,0.226,0.943,0.071,M.iron+0x553832)
end

return {
    ["126 Anchor Street"]=workshop,
    ["129 Anchor Street"]=warehouse,
    ["131 Anchor Street"]=loft,
    ["133 Anchor Street"]=terrace,
}
