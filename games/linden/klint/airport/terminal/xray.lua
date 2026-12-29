local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local fascia = require("games.linden.klint.airport.terminal.screening").fascia
local travelcase = require("games.linden.klint.airport.terminal.travelcase")
local frame,steel,zinc = M.iron+0x3c484b,0x818b8b,0xaab1ac
local deep,black,cream = 0x12181b,0x242b2d,0xb6b8ad
local blue,amber = 0x2a454d,0xd2963a

-- Stagger the flexible lead strips for a dark, overlapping curtain inside the mouth.
local function curtain(k)
    k:box(0,1.368,0.895,1.356,1.014,0.036,deep)
    if k.detail>0 then return end
    for i=-6,6 do
        local x=i*0.103
        local z=1.044+0.009*(i%2)
        local y=0.914+0.008*(i%3)
        local shade=i%2==0 and 0x303738 or 0x262d30
        k:box(x,(1.89+y)/2,z,0.101,1.89-y,0.011,shade)
        Paint.face(k,x-0.045,1.407,z+0.007,0.007,0.925,0x4c5555)
        Paint.face(k,x,y+0.02,z+0.008,0.098,0.034,black)
        Paint.face(k,x,1.806,z+0.008,0.026,0.016,steel)
    end
    k:box(0,1.838,1.091,1.332,0.074,0.081,black)
    k:box(0,1.788,1.089,1.292,0.011,0.047,0x01ffe0ae)
end

local function hood(k)
    fascia(k,0,2.025,1.156,1.883,0.251,0.071,blue,0.051)
    Paint.face(k,0,1.952,1.194,1.75,0.023,amber)
    if k.detail>0 then return end
    for s=-1,1,2 do
        local x=s*0.815
        k:box(x,1.414,1.149,0.063,0.84,0.046,black)
        for i=-3,3 do Paint.face(k,x,1.414+0.109*i,1.175,0.061,0.049,amber,-29*s) end
        for i=0,6 do Paint.face(k,s*(0.485+i*0.049),2.055,1.194,0.021,0.089,deep) end
        k:rod(s*0.864,2.053,1.19,s*0.864,2.053,1.198,0.014,zinc,6)
    end
    Paint.face(k,0,2.053,1.195,0.458,0.099,deep)
    for i=-2,2 do
        Paint.face(k,0.076*i,2.053,1.198,0.059,0.047,i==0 and 0x0149bf92 or 0x284244)
    end
end

local function motors(k)
    Paint.face(k,0,1.416,0.963,1.927,0.84,frame)
    Paint.face(k,0,1.416,0.965,1.901,0.812,0xa1a79f)
    Paint.face(k,0,0.467,0.918,1.977,0.414,blue)
    if k.detail>0 then return end
    Paint.face(k,0,1.415,0.967,0.019,0.801,steel)
    for s=-1,1,2 do
        for i=-3,3 do Paint.face(k,s*0.536,1.284+i*0.039,0.969,0.544,0.017,frame) end
        for t=-1,1,2 do
            Paint.face(k,s*0.897,1.411+t*0.343,0.968,0.021,0.021,blue)
        end
        Paint.face(k,s*0.107,1.563,0.968,0.068,0.162,black)
        Paint.face(k,s*0.105,1.566,0.97,0.031,0.126,steel)
    end
end

local function rollers(k)
    k:box(0,0.738,1.882,1.715,0.127,1.453,frame)
    k:box(0,k.detail==0 and 0.807 or 0.85,1.882,1.704,0.067,1.365,black)
    fascia(k,0,0.742,2.566,1.796,0.147,0.101,steel,0.041)
    for s=-1,1,2 do
        local x=s*0.737
        k:box(x,0.381,2.327,0.113,0.632,0.116,frame)
        k:post(x,0.027,2.327,0.093,0.071,black)
    end
    if k.detail>0 then return end
    k:box(0,0.264,2.327,1.439,0.078,0.087,frame)
    for s=-1,1,2 do
        k:box(s*0.737,0.608,2.327,0.139,0.138,0.143,steel)
        k:rod(s*0.751,0.423,2.291,s*0.751,0.678,1.93,0.034,steel,6)
        k:rod(s*0.796,0.74,2.615,s*0.796,0.74,2.624,0.02,frame,6)
    end
    for i=0,8 do
        local z=1.22+i*0.162
        k:rod(-0.827,0.812,z,0.827,0.812,z,0.073,i%3==0 and 0x929e9f or zinc,10)
    end
end

-- Keep the mushroom stop and the two recessed switches on the side rail.
local function controls(k)
    local x=-0.847
    k:bevel(x,0.938,2.214,0.218,0.123,0.599,blue,0.038,0.014,true)
    k:post(x,0.996,2.38,0.087,0.023,amber,nil,12)
    k:post(x,1.019,2.38,0.043,0.037,black)
    k:post(x,1.049,2.38,0.067,0.041,0xaa2f23,0.069,12)
    k:post(x,1.09,2.38,0.069,0.012,0xbd3c2b,0.059,12)
    for i=0,1 do
        local z=2.026+i*0.141
        k:post(x,0.996,z,0.051,0.024,steel,nil,10)
        k:post(x,1.02,z,0.039,0.013,i==0 and 0x0160be89 or black,nil,10)
    end
end

return function(k)
    if k.detail>1 then return end
    k:bevel(0,0.414,0,1.83,0.711,2.33,frame,k.detail==0 and 0.049 or 0)
    fascia(k,0,2.031,0,1.94,0.398,2.33,cream,0.103)
    for s=-1,1,2 do
        local f=k:at(0,0,0,s==1 and 0 or 180)
        k:bevel(s*0.811,1.345,0,0.298,1.06,2.294,cream,k.detail==0 and 0.049 or 0,0.02,true)
        k:box(s*0.648,1.352,0,0.039,0.966,2.278,black)
        k:bevel(s*0.87,0.86,0,0.092,0.16,5.28,steel,0.027,0.012)
        k:box(s*0.871,0.939,0,0.056,0.014,5.208,zinc)
        k:box(s*0.735,0.071,0,0.113,0.089,2.158,black)
        motors(k:at(0,0,0,s*90))
        hood(f)
        curtain(f)
        rollers(f)
        if k.detail==0 then controls(f) end
    end
    travelcase(k:at(0,0,1.95))
end
