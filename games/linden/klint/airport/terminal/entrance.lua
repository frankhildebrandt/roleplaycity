local M = require("games.linden.scenery.materials")
local iron,stone,brass = M.iron+0x343e41,M.concrete+0x837e6e,0xc39950
local brick = M.exterior(M.brick)+0x804d3d

local function pier(k)
    if k.detail>2 then return end
    k:box(0,3.24,0,1.04,6.48,0.6,brick)
    k:box(0,0.51,0,1.18,1.02,0.67,stone)
    k:box(0,1.03,0,1.21,0.107,0.78,iron)
    k:box(0,4.62,0,1.17,0.24,0.67,stone)
    k:box(0,6.36,0,1.24,0.32,0.72,iron)
    if k.detail>1 then return end
    k:box(0,3.08,0.356,0.34,1.45,0.12,iron)
    k:box(0,3.08,0.437,0.216,1.23,0.113,0x01ffdda1)
    for i=-2,2 do k:box(0,3.08+i*0.281,0.502,0.282,0.028,0.043,brass) end
end

local function soffit(k)
    if k.detail>1 then return end
    k:box(0,3.9,2.52,23.12,0.061,5.08,iron)
    for i=-14,14 do k:box(i*0.79,3.839,2.55,0.089,0.11,4.97,stone) end
    for s=-1,1,2 do
        k:box(s*4.4,3.78,3.6,2.47,0.096,0.42,iron)
        k:box(s*4.4,3.72,3.6,2.29,0.044,0.31,0x01ffe3b1)
        k:box(s*9.38,1.84,4.17,0.542,2.21,0.542,iron)
        for i=0,2 do k:box(s*9.38,0.94+i*0.21,4.17,0.552,0.093,0.552,brass) end
        k:box(s*1.78,1.56,0.25,0.28,3.12,0.48,iron)
        k:box(s*1.78,1.78,0.5,0.089,2.31,0.037,0x01fff3cd)
    end
    k:box(0,3.15,0.28,4.01,0.34,0.56,iron)
    k:box(0,3.12,0.58,0.34,0.07,0.05,0x019ccd89)
end

local function guard(k)
    if k.detail>1 then return end
    for i=-1,1 do
        k:post(i*2.35,0.033,0,0.167,0.105,iron)
        k:post(i*2.35,0.133,0,0.069,0.815,brass)
        k:post(i*2.35,0.66,0,0.073,0.13,iron)
    end
    k:rod(-2.35,0.91,0,2.35,0.91,0,0.053,brass,8)
    k:rod(-2.35,0.43,0,2.35,0.43,0,0.041,iron,8)
end

return function(site)
    for _,v in ipairs({{48,0,1},{0,180,-1}}) do
        local z,yaw,s=unpack(v)
        site.part(soffit,84,z,yaw)
        for _,x in ipairs({51,62,72.04,95.96,106,117}) do
            site.part(pier,x,z+s*0.239,yaw)
            site.solid(x,z+s*0.239,1.18,0.67,6.48)
        end
        for _,x in ipairs({82.22,85.78}) do site.solid(x,z+s*0.25,0.28,0.48,3.12) end
    end
    for _,x in ipairs({78.61,89.39}) do
        site.part(guard,x,52.26,0)
        site.solid(x,52.26,4.86,0.18,0.96)
    end
end
