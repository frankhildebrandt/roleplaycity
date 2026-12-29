local M = require("games.linden.scenery.materials")
local suitcase = require("games.linden.scenery.traces.models.lost").rollkoffer
local iron,zinc,rubber = M.iron+0x414442,M.iron+0x99978f,0x212324
local ochre,cream = M.iron+0xb68536,M.iron+0xb2ad9e

local function chassis(k,r,w)
    k:box(0,r*2,0,2.52,0.27,w,iron)
    for s=-1,1,2 do
        for t=-1,1,2 do
            local x,z = s*0.86,t*w/2
            k:rod(x,r,z-0.09,x,r,z+0.09,r,rubber,9)
            if k.detail==0 then k:rod(x,r,z-0.096,x,r,z+0.096,r*0.49,zinc,8) end
        end
    end
end

local function tug(k)
    chassis(k,0.31,1.42)
    k:box(0,0.91,0,2.73,0.49,1.47,ochre)
    k:box(-0.49,1.51,0,1.43,0.84,1.34,M.glass+0x34494b)
    k:box(-0.49,1.97,0,1.56,0.15,1.52,cream)
    k:post(-0.05,2.04,0,0.108,0.17,0x18ef9f32)
    for s=-1,1,2 do
        for t=-1,1,2 do k:box(-0.49+0.69*t,1.52,s*0.64,0.079,0.85,0.1,iron) end
        k:box(-1.39,0.938,s*0.53,0.061,0.15,0.29,0xb7b2a1)
    end
end

local function trailer(k,loaded)
    chassis(k,0.21,1.34)
    for s=-1,1,2 do
        k:box(1.11*s,1.09,0,0.111,1.08,1.36,zinc)
        k:box(0,0.69,s*0.64,2.27,0.23,0.099,ochre)
    end
    k:box(0,1.68,0,2.48,0.119,1.46,cream)
    k:box(-1.63,0.39,0,0.85,0.103,0.14,iron)
    if not loaded or k.detail>1 then return end
    k:box(-0.21,0.73,0.12,1.29,0.34,0.61,0x343b3c)
    k:box(-0.42,1.04,0.08,0.69,0.28,0.44,0x834634)
    if k.detail==0 then suitcase(k:at(0.73,0.561,0.02,-8)) end
end

local function train(k)
    if k.detail==3 then return end
    tug(k:at(-3.33,0,0))
    trailer(k,true)
    trailer(k:at(3.33,0,0),false)
end

return function(site)
    site.part(train,110,13120,-9)
    site.solid(110,13120,9.3,1.59,1.97,0,-9)
end
