local M = require("games.linden.scenery.materials")
local iron, zinc = M.iron+0x343a3b, M.iron+0x858780
local red, ivory = M.iron+0x9e3024, M.iron+0xbdb9a9
local yellow, rubber = M.iron+0xd7ad48, 0x222326

local function wheel(k,s,z)
    k:rod(0.84*s,0.53,z,1.32*s,0.53,z,0.51,rubber,12)
    if k.detail > 1 then return end
    k:rod(1.32*s,0.53,z,1.35*s,0.53,z,0.28,zinc,10)
    k:rod(1.35*s,0.53,z,1.39*s,0.53,z,0.142,iron,8)
end

local function cab(k,color)
    k:box(0,0.79,0,2.4,0.52,8.64,iron)
    k:box(0,1.48,3.06,2.57,0.97,2.45,color)
    k:box(0,2.51,3.08,2.48,1.09,2.32,M.glass+0x273b41)
    k:box(0,3.11,3.08,2.64,0.16,2.49,color)
    k:box(0,1.48,4.29,1.48,0.62,0.1,iron)
    for s=-1,1,2 do
        wheel(k,s,3.04)
        wheel(k,s,-2.14)
        wheel(k,s,-3.39)
        if k.detail < 2 then
            k:box(s*1.04,1.45,4.29,0.38,0.23,0.13,0xe2d6b7)
            k:box(s*1.21,2.52,4.21,0.11,1.1,0.12,color)
            k:box(s*1.21,2.52,2.05,0.11,1.1,0.29,color)
            k:box(s*1.38,2.73,3.98,0.46,0.063,0.081,iron)
            k:box(s*1.58,2.53,3.98,0.17,0.41,0.13,iron)
            k:post(s*0.88,3.18,3.6,0.117,0.17,0xb2661a)
        end
    end
    if k.detail==0 then
        for i=-2,2 do k:box(0,1.48+i*0.11,4.35,1.43,0.034,0.07,zinc) end
        k:box(0,2.5,4.25,0.081,1.03,0.073,iron)
    end
end

local function tender(k)
    k:box(0,2.04,-1.23,2.66,2.06,5.98,red)
    k:box(0,3.09,-1.23,2.69,0.14,6.06,iron)
    k:post(0,3.15,1.24,0.34,0.55,zinc)
    k:rod(0,3.64,0.84,0,3.88,2.91,0.136,red,8)
    k:rod(0,3.88,2.91,0,3.95,3.51,0.11,iron,8)
    if k.detail > 1 then return end
    for s=-1,1,2 do
        k:box(s*1.34,1.27,-1.23,0.071,0.21,5.99,yellow)
        k:box(s*1.29,1.27,3.06,0.071,0.21,2.45,yellow)
        for i=-1,1 do
            local z = -1.23+i*1.82
            k:box(s*1.34,2.17,z,0.055,1.34,1.65,zinc)
            if k.detail == 0 then
                for j=-4,4 do k:box(s*1.37,2.17+j*0.14,z,0.021,0.028,1.63,iron) end
            end
        end
        k:box(s*0.94,3.24,-1.33,0.081,0.13,5.33,zinc)
    end
end

local function tanker(k)
    k:rod(0,2.23,-4.21,0,2.23,1.66,1.14,ivory,16)
    k:box(0,3.44,-1.27,0.83,0.12,5.51,iron)
    for i=-1,1 do
        local z=-1.24+1.86*i
        k:rod(0,2.23,z,0,2.23,z+0.12,1.16,zinc,16)
        k:post(0,3.47,z,0.29,0.094,zinc)
    end
    if k.detail > 1 then return end
    for s=-1,1,2 do
        k:box(s*1.14,2.22,-1.27,0.063,0.26,5.79,red)
        k:box(s*1.03,1.34,0.34,0.51,0.68,2.23,iron)
        k:at(s*1.3,1.38,0.32,90):loop(0,0,0,0.36,0.36,0.056,rubber,true,12)
    end
end

local function truck(k,kind)
    if k.detail == 3 then return end
    cab(k,kind=="fire" and red or ivory)
    if kind=="fire" then
        tender(k)
    elseif kind=="fuel" then
        tanker(k)
    else
        k:box(0,2.44,-1.24,2.58,2.81,6.05,kind=="cold" and ivory or M.iron+0x455b62)
        k:box(0,3.87,-1.24,2.63,0.11,6.11,zinc)
        k:box(0,2.51,-4.28,2.44,2.41,0.063,zinc)
        if k.detail > 1 then return end
        for s=-1,1,2 do
            k:box(s*1.3,1.23,-1.24,0.05,0.144,6.05,yellow)
            k:box(s*0.46,2.51,-4.34,0.077,2.49,0.09,iron)
            k:box(s*1.05,0.84,-4.34,0.36,0.16,0.08,red)
        end
    end
end

return function(site,x,z,angle,kind)
    site.part(truck,x,z,angle,kind)
    site.solid(x,z,2.64,8.63,kind=="fire" and 3.17 or 3.66,0,angle)
end
