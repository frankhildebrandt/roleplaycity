local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Parking = {}
local cab, tyre, chrome = M.iron+0xd16835, 0x262b2c, 0xbac7c7
local berth, spacing = -12.64, 4.42
local lorry = berth-3*spacing

-- Three pull-through bays stay empty. The tanker is a fixed backdrop in the outermost bay.
function Parking.build(site)
    site:box(lorry,1.93,5.92, 2.59,3.86,3.62)
    site:box(lorry,1.89,-1.98, 2.47,3.78,11.98)
    site:box(-29.59,3.85,9.95, 0.26,7.7,0.26,C.coal)
    site:label("P",-29.59,3.4,10.22, 0.98,C.cream)
    site:light(-28.14,7.36,9.95, 14,0xffdbac,1.38,true)
end

local function wheel(k, side, z)
    local x = 1.21*side
    k:rod(x*0.68,0.54,z, x,0.54,z, 0.54,tyre,10)
    if k.detail > 0 then return end
    k:rod(x,0.54,z, x*1.019,0.54,z, 0.31,chrome,9)
    k:rod(x*1.019,0.54,z, x*1.034,0.54,z, 0.172,C.iron,7)
end

local function tanker(k)
    k:box(0,0.83,0, 1.84,0.68,15.64,C.coal)
    k:box(0,2.28,5.93, 2.48,2.94,3.44,cab)
    k:box(0,2.56,6.53, 2.516,1.05,2.31,M.glass+0x304954)
    k:box(0,3.82,5.61, 2.32,0.27,2.69,cab)
    k:rod(0,2.52,-7.77, 0,2.52,3.89, 1.238,chrome,k.detail < 2 and 12 or 7)
    if k.detail >= 2 then
        for _, z in ipairs({-5.24,2.91,6.49}) do k:box(0,0.53,z, 2.42,1.06,1.13,tyre) end
    end
    if k.detail > 2 then return end
    k:box(0,1.22,7.691, 1.64,1.32,0.106,tyre)
    k:box(0,0.555,7.78, 2.49,0.35,0.18,C.iron)
    k:box(0,3.148,7.69, 2.56,0.126,0.51,C.coal)
    for s = -1, 1, 2 do
        k:box(s*1.235,2.55,7.657, 0.093,1.09,0.117,cab)
        k:box(s*1.046,0.848,7.698, 0.388,0.25,0.1,0x18ffedb9)
        k:box(s*1.219,2.5,-1.94, 0.064,0.53,11.51,0x2d7975)
        if k.detail < 2 then
            k:rod(s*1.19,2.91,7.49, s*1.55,2.91,7.53, 0.052,C.coal)
            k:box(s*1.55,2.72,7.53, 0.196,0.56,0.173,tyre)
            for _, z in ipairs({-6.57,-5.24,-3.91,2.39,3.68,6.49}) do wheel(k,s,z) end
        end
    end
    if k.detail > 0 then return end
    for i = 0, 4 do
        k:box(0,0.87+i*0.196,7.763, 1.52,0.045,0.036,chrome)
        k:rod(0,2.52,-7.36+2.67*i, 0,2.52,-7.22+2.67*i, 1.262,C.iron,12)
    end
    Paint.face(k,0,0.55,7.892, 0.59,0.14,C.cream)
    Paint.face(k,0,1.577,7.807, 0.22,0.22,C.tin,45)
end

function Parking.draw(k)
    tanker(k:at(lorry,0,0))
    k:box(-28.67,7.64,9.95, 2.14,0.146,0.23,C.coal)
    if k.detail > 2 then return end
    k:box(-28.14,7.49,9.95, 1.09,0.22,0.58,0x18ffedac)
    k:box(-29.59,3.4,10.132, 1.18,1.39,0.112,C.blue)
    for i = 0, 4 do
        local x = berth + (0.5-i)*spacing
        Paint.sheet(k,x,0.042,0, 0.147,17.92,C.cream)
        for side = -1, 1, 2 do Paint.sheet(k,x,0.043,side*8.95, 1.4,0.141,C.cream) end
    end
    if k.detail > 0 then return end
    for i = 0, 2 do
        local x = berth - i*spacing
        Paint.stroke(k,0.038,0.16,C.cream,{x-0.64,7.9, x,7.3, x+0.64,7.9})
        Paint.sheet(k,x,0.037,8.05, 0.158,1.49,C.cream)
    end
end

return Parking
