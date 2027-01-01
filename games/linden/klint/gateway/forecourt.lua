local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local pale,dark = M.lacquer+0xe6dcc9,M.lacquer+0x2a2c2d
local shades = {0x4b6a35,0x5e7d3f,0x42573a}

-- Pale stone leads from the bus bays to the hotel. Darker bands repeat the fins of its front.
local function paving(k)
    Paint.sheet(k,0,0.028,0,36,5.6,M.pavers+0x8d8577)
    if k.detail>2 then return end
    for i=-4,4 do Paint.sheet(k,i*3.7,0.032,0,0.5,5.6,M.flags+0x6f6a60) end
    Paint.sheet(k,0,0.034,0,4.4,5.6,M.flags+0xa39a87)
end

-- A long planter with a wooden bench along its sunny side.
local function bench(k)
    k:bevel(0,0.34,-0.3,4.6,0.68,1,pale,0.12,0.05,true)
    for i=-6,6 do k:ball(i*0.34,0.78+(i*i%3)*0.06,-0.3,0.3,M.leaves+shades[i%3+1],0.36) end
    for i=-1,1 do k:box(0,0.45,0.42+i*0.14,4,0.05,0.12,M.planks+0x9a7448) end
    if k.detail>1 then return end
    for s=-1,1,2 do k:box(s*1.7,0.21,0.42,0.06,0.42,0.4,dark) end
end

local function bollard(k)
    k:post(0,0,0,0.07,0.86,dark,nil,12)
    k:post(0,0.86,0,0.072,0.07,0x18ffdda4,nil,12)
    k:post(0,0.93,0,0.08,0.03,dark,nil,12)
end

return function(site)
    local x0,z = 84,13016
    site.part(paving,x0,z,0)
    for s=-1,1,2 do
        local x = x0+s*9.4
        site.part(bench,x,z+0.3,0)
        site.solid(x,z,4.6,1,0.7)
        site.solid(x,z+0.72,4,0.42,0.46)
        for i=-1,1 do site.seat(x+i*1.25,z+0.74,180) end
        for i=0,1 do
            site.part(bollard,x0+s*(2.7+i*12.4),z+2.2,0)
            site.solid(x0+s*(2.7+i*12.4),z+2.2,0.16,0.16,0.96)
        end
        site.light(x0+s*2.7,1,z+2.2,4,0xffdda4,0.8)
    end
end
