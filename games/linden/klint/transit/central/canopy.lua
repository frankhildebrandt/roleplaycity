local M = require("games.linden.scenery.materials")
local iron, zinc = M.iron+0x293533, M.iron+0x737771
local ochre, green = M.iron+0xc18a39, M.iron+0x42605a
local tar, glass = M.roof+0x424846, M.glass+0x516362

-- Two pitched roofs step up to a continuous strip of high windows above the bus exhaust.
local function slope(k,a,b,c,d,material)
    local f = 18.4
    k:tri(a,b,-f, a,b,f, c,d,f, material)
    k:tri(a,b,-f, c,d,f, c,d,-f, material)
    k:tri(a,b,-f, c,d,f, a,b,f, iron)
    k:tri(a,b,-f, c,d,-f, c,d,f, iron)
end

local function roof(k)
    slope(k,1.97,6.65,7.85,5.3,tar)
    slope(k,0,7.86,2.24,7.37,green)
    k:box(1.97,7,0,0.12,0.78,36.76,glass)
    k:box(7.81,5.19,0,0.2,0.36,36.83,iron)
    k:box(2.22,7.34,0,0.12,0.14,36.86,iron)
    k:box(1.97,6.58,0,0.26,0.2,36.81,green)
    if k.detail > 1 then return end
    for i = -9,9 do
        local z = i*2
        k:box(1.97,6.99,z,0.17,0.82,0.075,iron)
        k:rod(2,6.66,z,7.83,5.32,z,0.043,zinc)
    end
end

local function support(k,z)
    k:bevel(1.68,0.51,z,0.66,1.02,0.66,M.concrete+0x747163,0.056)
    k:bevel(1.68,2.98,z,0.31,4.14,0.32,green,0.021)
    if k.detail > 1 then return end
    k:bevel(1.68,1.05,z,0.49,0.16,0.48,iron,0.023)
    k:bevel(1.68,4.91,z,0.57,0.34,0.44,iron,0.023)
    k:rod(1.68,3.54,z,4.49,5.11,z,0.14,green)
    k:bevel(1.68,1.49,z,0.36,0.22,0.36,ochre,0.025)
    if k.detail > 0 then return end
    for s = -1,1,2 do
        k:box(1.68+s*0.153,2.94,z,0.064,3.61,0.41,iron)
        k:box(1.68,1.84,z+0.189*s,0.21,0.31,0.043,zinc)
        k:box(1.68,1.84,z+0.21*s,0.14,0.23,0.022,iron)
    end
    k:post(1.53,0.91,z+0.28,0.056,4.18,iron)
end

local function truss(k,z)
    if k.detail<3 then
        k:rod(0,7.8,z,2.2,7.32,z,0.13,green)
        k:rod(1.97,6.59,z,7.81,5.24,z,0.14,green)
    end
    k:box(1.97,6.26,z,0.17,2.28,0.18,green)
    k:box(3.96,5.09,z,7.89,0.21,0.19,iron)
    if k.detail > 1 then return end
    k:rod(0,5.11,z,1.97,6.54,z,0.077,zinc)
    k:rod(1.97,6.54,z,3.41,5.11,z,0.077,zinc)
    k:rod(3.41,5.11,z,4.56,5.94,z,0.077,zinc)
    k:rod(4.56,5.94,z,5.58,5.11,z,0.077,zinc)
    k:rod(5.58,5.11,z,6.31,5.58,z,0.077,zinc)
end

local function light(k,z)
    if k.detail<2 then k:box(2.69,4.74,z,0.43,0.15,3.42,iron) end
    k:box(2.69,4.65,z,0.31,0.059,3.22,0x18ffe7bd)
    if k.detail > 0 then return end
    for i = -1,1,2 do k:post(2.69,4.8,z+1.44*i,0.022,1.57,zinc) end
end

return function(k)
    k:box(0,7.87,0,0.24,0.18,36.86,iron)
    k:box(0,6.55,0,3.89,0.089,36.77,glass)
    for s = -1,1,2 do
        local face = k:at(0,0,0,s==1 and 0 or 180)
        roof(face)
        for z = -12,12,12 do support(face,z) end
        truss(face,18.3)
        if k.detail < 3 then
            truss(face,-18.3)
            for z = -12,12,6 do truss(face,z) end
            face:box(1.68,5.02,0,0.32,0.27,36.71,green)
            for z = -15,15,6 do light(face,z) end
        end
    end
end
