local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Spill = require("games.linden.scenery.traces.models.spills")
local iron, zinc = M.iron+0x323838, M.iron+0x7d827e
local safety = M.iron+0xc39335

local function pump(k)
    k:box(0,0.84,0,0.62,1.43,0.8,M.iron+0x833e31)
    k:box(0,1.67,0,0.76,0.74,0.93,zinc)
    k:box(0,1.72,0.47,0.62,0.37,0.07,iron)
    k:box(0,1.8,0.513,0.46,0.106,0.037,0x1895c395)
    if k.detail > 1 then return end
    for i = -1,1 do k:box(i*0.17,1.62,0.53,0.086,0.05,0.049,safety) end
    k:cord(0.034,iron,{0.32,1.86,0, 0.62,2.07,0.21, 0.83,1.83,0.29, 0.94,0.56,0.39,
        0.81,0.33,0.48, 0.66,0.32,0.53, 0.45,0.51,0.59, 0.23,1.13,0.56})
    k:rod(0.23,1.1,0.56,0.15,1.33,0.41,0.073,safety)
end

-- Leave the refuelling lane clear of the workshop wall and the pump island.
local function island(k)
    k:box(0,0.11,0,16,0.22,2.34,M.concrete+0x7c786e)
    k:box(0,4.91,0.83,16.3,0.32,5.48,iron)
    k:box(0,4.98,3.54,16.34,0.38,0.14,M.iron+0x935438)
    for s = -1,1,2 do
        k:box(s*4.87,2.43,-0.52,0.36,4.81,0.37,zinc)
        k:box(s*4.87,4.66,2.07,2.43,0.12,0.46,0x18ffdeb0)
        k:post(s*7.42,0.22,0.62,0.141,1.11,safety)
        if k.detail < 3 then pump(k:at(s*3.35,0.22,0.13)) end
        if k.detail < 2 then
            k:rod(s*4.87,3.51,-0.52,s*4.87,4.77,1.76,0.094,iron)
            k:post(s*7.42,0.88,0.62,0.15,0.19,iron)
            Paint.sheet(k,s*3.38,0.042,3.9,5.94,0.16,M.chalk+0xbd9448)
        end
        if k.detail == 0 then Spill.oelhaut(k:at(s*3.71,0.036,2.86,41*s)) end
    end
end

return function(site)
    site.part(island,1006,12155,180)
    site.solid(1006,12155,16,2.34,0.22)
    site.solid(1006,12154.17,16.34,5.48,0.42,4.66)
    for s = -1,1,2 do
        site.solid(1006+s*4.87,12155.52,0.36,0.37,4.81)
        site.solid(1006+s*3.35,12154.87,0.76,0.93,2.26)
        site.solid(1006+s*7.42,12154.38,0.3,0.3,1.33)
        site.light(1006+s*4.87,4.49,12152.93,9,0xffd49c,1.3)
    end
end
