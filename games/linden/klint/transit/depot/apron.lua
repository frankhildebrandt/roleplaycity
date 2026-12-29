local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local spill = require("games.linden.scenery.traces.models.spills")
local iron,stone = M.iron+0x353639,M.concrete+0x726f66
local white,yellow = M.chalk+0xb1b1a3,M.chalk+0xab8242

local function drain(k)
    Paint.sheet(k,0,0.041,0,0.48,10.8,stone)
    Paint.sheet(k,0,0.043,0,0.35,10.8,iron)
    for i=-6,6 do Paint.sheet(k,0,0.046,0.82*i,0.345,0.049,stone) end
    if k.detail > 0 then return end
    for i=-52,52 do Paint.sheet(k,0,0.049,i*0.102,0.28,0.051,0x1c1d1b) end
end

local function apron(k,n)
    Paint.sheet(k,0,0.039,0,12.4,8.52,M.concrete+(n%2==0 and 0x585852 or 0x61605b))
    if k.detail > 1 then return end
    for s=-1,1,2 do
        Paint.sheet(k,-1.7,0.045,s*1.03,8.91,0.43,M.wear+0x393a38)
        Paint.sheet(k,0,0.047,s*4.09,12.4,0.12,yellow)
        Paint.sheet(k,-5.24,0.049,s*3.84,1.58,0.16,white)
        Paint.sheet(k,-0.46,0.052,s*2.7,11.38,0.029,iron)
    end
    Paint.sheet(k,2.01,0.051,0,0.041,8.34,iron)
    drain(k:at(5.82,0.018,0))
    if n==1 then
        for i=-4,4 do Paint.sheet(k,0,0.058,i*0.77,9.42,0.17,yellow,9) end
    elseif k.detail==0 then
        spill.reifenbogen(k:at(4.14,0.06,0.33,13*n))
        spill.oelhaut(k:at(-2.11,0.062,-0.31,97*n))
    end
end

local function aisle(k)
    if k.detail > 1 then return end
    for i=-7,7 do
        Paint.sheet(k,0,0.043,i*3.13,0.14,1.53,white)
        Paint.sheet(k,6.51,0.045,i*3.13,0.13,3.14,yellow)
    end
    for s=-1,1,2 do
        local p = k:at(3.21*s,0.044,10.22*s,s<0 and 0 or 180)
        Paint.sheet(p,0,0,0,0.21,3.42,white)
        p:tri(-0.67,0,1.68,0,0,3.14,0.67,0,1.68,white)
    end
end

return function(site)
    for i=1,4 do site.part(apron,1024.92,12090+12*i,0,i) end
    site.part(aisle,1043,12120,0)
end
