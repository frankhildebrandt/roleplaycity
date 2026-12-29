local M = require("games.linden.scenery.materials")
local cycles = require("games.linden.scenery.city.cycles")
local street = require("games.linden.scenery.city.street")
local iron, zinc = M.iron+0x353c3a, M.iron+0x767975
local amber,stone = M.iron+0xbf8d37, M.concrete+0x847f73

local function fence(k)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        local x = 3.9*s
        k:box(x,1.16,0,0.077,0.072,14.4,zinc)
        k:box(x,0.51,0,0.052,0.081,14.4,iron)
        for i = -3,3 do
            k:box(x,0.62,2.4*i,0.11,1.2,0.11,iron)
            if i%3==0 then k:box(x,0.96,2.4*i,0.125,0.19,0.123,amber) end
        end
    end
end

local function lamp(k)
    k:post(0,0,0,0.33,0.92,stone,0.23)
    k:post(0,0.92,0,0.103,4.41,iron,0.073)
    k:box(0,5.33,0,0.34,0.21,2.36,iron)
    k:box(0,5.21,0,0.24,0.052,2.1,0x18ffdb9c)
    if k.detail > 1 then return end
    for s = -1,1,2 do k:rod(0,4.61,0,0,5.28,s*0.89,0.039,zinc) end
    k:post(0,0.82,0,0.253,0.094,amber)
end

local function curb(k,bikes,seed)
    if k.detail > 1 then return end
    local raised = k:at(0,0.095,0)
    if bikes then cycles.rack(raised,{seed=seed}) else street.bin(raised,{seed=seed}) end
end

-- Keep the way down the middle clear for arrivals and both outside paths clear for boarding.
return function(site,x,bay)
    for s = -1,1,2 do
        local z = 12024+s*28
        local side = x+1.67*s
        site.part(fence,x,z,0)
        for t = -1,1,2 do site.solid(x+3.9*t,z,0.11,14.41,1.2) end
        site.part(lamp,side,z,0)
        site.solid(side,z,0.65,0.65,5.45)
        site.light(side,5.13,z,9.5,0xffd29b,1.43)
        site.part(curb,x-1.67*s,z+4*s,0,false,bay+2*s)
        site.solid(x-1.67*s,z+4*s,0.61,0.61,1.11)
        if bay == 2+s then
            site.part(curb,x,z-3*s,0,true,bay+1)
            site.solid(x,z-3*s,2.42,1.8,1.21)
        end
    end
end
