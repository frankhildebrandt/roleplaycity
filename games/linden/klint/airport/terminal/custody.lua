local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local amber,steel,slate=0xd2a053,M.iron+0x353c3e,0x35434a

-- Keep the escort lane clear of the counter, lockers and cell door swings.
local function lane(k)
    if k.detail>1 then return end
    for s=-1,1,2 do
        Paint.sheet(k,s*1.22,0.041,0,0.074,28.6,amber)
        Paint.sheet(k,s*1.29,0.042,0,0.052,28.6,slate)
    end
    for i=-2,2 do
        local z=i*6
        Paint.sheet(k,2.1,0.044,z,1.42,1.63,slate)
        for j=-2,2 do Paint.sheet(k,2.16,0.048,z+j*0.267,1.03,0.073,amber,21) end
    end
end

local function camera(k)
    if k.detail>1 then return end
    k:box(0,0.07,0,0.26,0.28,0.15,steel)
    k:rod(0,0,0,0,0,0.46,0.055,steel,8)
    k:box(0,-0.13,0.42,0.29,0.23,0.52,0xb4b5a8)
    k:box(0,-0.13,0.69,0.23,0.19,0.025,0x1e2526)
    k:rod(0,-0.135,0.701,0,-0.135,0.74,0.065,0x405962,10)
    k:box(0.081,-0.075,0.714,0.026,0.022,0.021,0x01ff5932)
end

local function cell(k)
    if k.detail>1 then return end
    k:box(0,3.54,0,8.66,0.16,5.74,M.concrete+0x969586)
    k:box(0,3.42,0,1.76,0.12,0.43,steel)
    k:box(0,3.35,0,1.56,0.04,0.35,0x01e3f2ed)
    k:box(4.23,2.64,0,0.12,0.47,1.59,steel)
    for i=-2,2 do k:box(4.15,2.63+i*0.081,0,0.07,0.024,1.36,0x87938c) end
    k:box(3.83,0.79,-0.46,0.93,0.086,1.31,0x747e7d)
    k:box(4.13,0.41,-0.46,0.17,0.75,1.12,steel)
end

return function(site)
    site.part(lane,108,32,0)
    for i=0,4 do
        local z=20+i*6
        site.part(cell,115.5,z,0)
        site.solid(115.5,z,8.66,5.74,0.16,3.46)
        site.solid(119.33,z-0.46,0.93,1.31,0.84)
        site.light(115.5,3.21,z,5.15,0xd1e4eb,1.45)
        site.part(camera,110.81,z-1.42,-90)
        site.part(function(k)
            k:box(0,2.91,0,0.94,0.48,0.099,slate)
            k:box(0,2.69,0.053,0.94,0.042,0.02,amber)
        end,110.82,z,-90)
        site.sign("0"..(i+1),110.73,2.92,z,-90,0.36)
    end
end
