local M = require("games.linden.scenery.materials")
local Routes = require("games.linden.klint.transit.routes")
local ivory,navy,gold = M.iron+0xccc6ad,M.iron+0x1b3544,M.iron+0xc18332
local tyre,glass,seal,chrome = 0x191a1a,M.glass+0x26373e,0x151d21,M.iron+0x888983

local function wheel(k,s,z)
    k:rod(s*0.89,0.54,z,s*1.29,0.54,z,0.51,tyre,14)
    if k.detail > 1 then return end
    k:rod(s*1.29,0.54,z,s*1.31,0.54,z,0.33,chrome,12)
    k:rod(s*1.31,0.54,z,s*1.32,0.54,z,0.265,seal,12)
    k:rod(s*1.32,0.54,z,s*1.335,0.54,z,0.188,chrome,10)
    if k.detail > 0 then return end
    for i=0,5 do
        local a = i*math.pi/3
        k:box(s*1.35,0.54+0.12*math.sin(a),z+0.12*math.cos(a),0.03,0.039,0.039,seal)
    end
end

local function entrance(k,z)
    k:box(-1.266,1.42,z,0.045,2.26,1.32,seal)
    for s=-1,1,2 do
        local at = z+s*0.32
        k:box(-1.299,1.48,at,0.026,2.07,0.592,chrome)
        k:box(-1.313,1.53,at,0.026,1.92,0.533,glass)
        k:box(-1.337,1.11,at,0.024,0.054,0.56,seal)
        k:rod(-1.343,0.87,at,-1.343,1.52,at,0.021,gold)
    end
    k:box(-1.293,0.344,z,0.08,0.065,1.3,0xe6b64b)
end

local function vehicle(k)
    k:box(0,0.64,0,2.48,0.69,10.64,navy)
    k:box(0,1.18,0,2.51,0.53,10.67,ivory)
    k:box(0,1.97,0,2.48,1.22,10.63,seal)
    k:box(0,2.78,0,2.51,0.45,10.72,ivory)
    k:box(0,3.105,-1.29,1.94,0.23,5.59,M.iron+0x8e9089)
    k:box(0,2.736,5.376,2.34,0.428,0.08,0x101715)
    k:box(0,1.85,5.33,2.35,1.289,0.06,glass)
    k:box(0,1.72,-5.32,2.18,0.74,0.04,glass)
    for s=-1,1,2 do
        k:box(1.254*s,1.034,0,0.032,0.128,10.64,gold)
        wheel(k,s,2.83)
        wheel(k,s,-3.27)
        if k.detail < 3 then
            for i=-3,3 do
                k:box(s*1.246,1.984,i*1.49,0.025,1.036,1.395,glass)
                if k.detail < 2 then
                    k:box(s*1.265,2.253,i*1.49,0.017,0.04,1.41,seal)
                    k:box(s*1.246,0.63,i*1.49,0.015,0.56,0.018,seal)
                end
            end
            k:box(0,0.46,s*5.36,2.54,0.24,0.155,tyre)
            k:box(0,0.77,s*5.35,0.52,0.14,0.052,0xc0ad76)
        end
        if k.detail < 2 then
            k:box(s*0.97,0.91,5.357,0.43,0.215,0.077,seal)
            k:box(s*0.94,0.93,5.399,0.26,0.105,0.029,0x18fff2da)
            k:box(s*1.116,0.93,5.399,0.08,0.115,0.029,0x18ffa433)
            k:rod(s*1.078,2.506,5.29,s*1.483,2.506,5.49,0.037,seal)
            k:box(s*1.483,2.292,5.49,0.206,0.46,0.102,seal)
            k:box(s*1.11,1.13,-5.359,0.16,0.436,0.066,0x01992718)
            k:rod(s*0.11,1.21,5.388,s*0.89,1.658,5.388,0.021,seal)
        end
    end
    if k.detail > 1 then return end
    entrance(k,4.42)
    entrance(k,-0.46)
    k:box(0,1.874,5.38,0.054,1.34,0.04,seal)
    for i=0,7 do
        k:box(0,2.205+i*0.072,-5.34,1.95,0.042,0.066,seal)
        k:box(0,3.223,-3.61+i*0.24,1.64,0.032,0.086,chrome)
    end
    for _,z in ipairs({-4.9,-2.16,1.46,4.95}) do
        for s=-1,1,2 do k:box(s*1.267,0.57,z,0.039,0.076,0.156,0x18de8929) end
    end
end

return function(site,x,z,degrees,n)
    local a = math.rad(degrees)
    local name = ("0%d  %s"):format(n,Routes.lines[n].name:upper())
    site.part(vehicle,x,z,degrees)
    site.solid(x,z,2.56,10.8,3.24,0,degrees)
    site.sign(name,x+5.426*math.sin(a),2.755,z+5.426*math.cos(a),degrees,0.193,0xffbb49)
end
