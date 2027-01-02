local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Spill = require("games.linden.scenery.traces.models.spills")
local Repair = require("games.linden.scenery.traces.models.repairs")
local Profile = require("games.linden.klint.lanes.profile")
local iron, zinc = M.iron+0x353b39, M.iron+0x848682
local yellow, white = M.chalk+0xb99041, M.chalk+0xbcb7a4
local stone = M.concrete+0x6a6862

local function paving(k,n)
    k:box(0,-0.066,0,38,0.2,38,M.asphalt+0x414241)
    if k.detail > 1 then return end
    for i = -1,1 do
        Paint.sheet(k,i*11.3,0.036,0,0.057,37.95,M.wear+0x343738)
    end
    if k.detail > 0 then return end
    Repair.teerflicken(k:at(5,0.036,2.1*n,31*n))
    Repair.schieberdeckel(k:at(10.47,0.036,-4.41*n,18*n))
    Spill.reifenbogen(k:at(10.3,0.036,7.37,58*n))
end

local function throat(k)
    local verge = Profile.wall-Profile.road-1
    k:box(0,-0.068,-verge/2,12,0.2,verge,M.asphalt+0x4b4b49)
    if k.detail == 3 then return end
    for s = -1,1,2 do
        Paint.sheet(k,s*5.7,0.041,-verge/2,0.16,verge,yellow)
        Paint.sheet(k,s*5.7,0.045,6,0.16,12,yellow)
        Paint.sheet(k,s*2.7,0.045,6,0.21,3.8,white)
        local p = k:at(s*2.7,0.046,6,s<0 and 0 or 180)
        p:tri(-0.74,0,1.53,0,0,3.21,0.74,0,1.53,white)
        Paint.sheet(k,s*0.12,0.046,7,0.086,13.8,yellow)
    end
end

local function parking(k,n)
    Paint.sheet(k,0,0.04,0,15,4.7,M.concrete+(n%2==0 and 0x5c5b55 or 0x5e5e58))
    k:bevel(6.48,0.131,0,0.26,0.21,3.12,stone,0.027)
    if k.detail == 3 then return end
    Paint.sheet(k,0,0.049,-2.31,15,0.14,white)
    Paint.sheet(k,-7.41,0.047,0,0.16,4.39,yellow)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        Paint.sheet(k,-1.16,0.044,0.92*s,12.61,0.36,M.wear+0x434342,0.32*n)
        k:box(6.48,0.239,s*1.14,0.253,0.019,0.37,yellow)
    end
    if k.detail == 0 then Spill.oelhaut(k:at(3.84,0.046,0.14,n*39)) end
end

local function canopy(k)
    k:bevel(0,5.08,0,15.2,0.34,23.5,M.roof+0x394244,0.041)
    k:box(-7.59,5.04,0,0.23,0.57,23.52,M.iron+0x925439)
    for i = -1,1 do
        local z = i*9.4-2.35
        k:bevel(4.21,2.47,z,0.37,5.06,0.34,iron,0.023)
        k:bevel(4.21,0.51,z,0.62,1.02,0.61,stone,0.049)
        k:bevel(0,4.82,z,15.08,0.3,0.32,iron,0.018)
        if k.detail < 2 then
            k:rod(4.21,2.88,z,-1,4.79,z,0.12,iron)
            k:rod(4.21,3.08,z,7.24,4.79,z,0.1,iron)
            k:box(-4.3,4.63,z,3.82,0.11,0.25,0x18e8f4eb)
        end
    end
    if k.detail > 1 then return end
    for i = -4,4 do k:box(i*1.68,5.27,0,0.06,0.067,23.45,zinc) end
end

local function mast(k)
    k:post(0,0,0,0.42,0.92,stone,0.37)
    k:post(0,0.92,0,0.17,9.78,zinc,0.091)
    k:box(-0.74,10.43,0,1.56,0.14,3.54,iron)
    for s = -1,1,2 do
        k:box(-0.74,10.32,s*1.14,1.36,0.18,0.77,0x18ffcc8f)
        if k.detail < 2 then k:rod(0,9.18,0,-0.83,10.41,s*1.13,0.057,iron) end
    end
end

local function wall(k,width)
    k:bevel(0,0.61,0,width,1.24,0.39,stone,0.05)
    k:box(0,2.18,0,width,0.081,0.1,iron)
    if k.detail > 1 then return end
    local n = math.ceil(width/3.8)
    for i = 0,n do
        local x = width*(i/n-0.5)
        k:box(x,1.13,0,0.15,2.26,0.16,iron)
    end
    k:box(0,1.71,0,width,0.046,0.069,zinc)
    if k.detail == 0 then
        for i = 1,3*n do k:box(width*((i-0.5)/(3*n)-0.5),1.69,0,0.045,0.99,0.05,iron) end
    end
end

local function perimeter(site)
    local function run(x,z,w,angle)
        site.part(wall,x,z,angle,w)
        site.solid(x,z,w,0.39,2.23,0,angle)
    end
    for _,x in ipairs({1013.25,1050.75}) do run(x,12157.5,37.5,0) end
    for _,z in ipairs({12101.625,12138.875}) do run(1069.5,z,37.25,90) end
    run(1054.25,12083,30.5,0)
    run(1000.25,12083,11.5,0)
    run(994.5,12120.25,74.5,90)
end

return function(site)
    require("games.linden.klint.transit.depot.dispatch")(site)
    require("games.linden.klint.transit.depot.workshop")(site)
    require("games.linden.klint.transit.depot.apron")(site)
    require("games.linden.klint.transit.depot.fuel")(site)
    require("games.linden.klint.transit.depot.tracks")(site)
    perimeter(site)
    site.part(throat,1032,12082,0)
    for s = -1,1,2 do
        for t = -1,1,2 do site.part(paving,1032+s*19,12120+t*19,0,s+2*t) end
    end
    -- Leave a cross aisle between the two ranks and a turning apron behind the shop.
    for i = 1,10 do
        local z = 12091.3+4.7*i+(i>5 and 8 or 0)
        site.part(parking,1059,z,0,i)
    end
    site.part(canopy,1059,12105.4,0)
    site.part(mast,1068,12137.6,0)
    site.solid(1068,12137.6,0.84,0.84,10.7)
    site.light(1066.91,9.96,12137.6,22,0xffc181,2.4)
    site.part(mast,1047,12084.2,90)
    site.solid(1047,12084.2,0.84,0.84,10.7)
    site.light(1047,9.96,12085.3,22,0xffc181,2.4)
    site.solid(1059,12105.4,15.3,23.5,0.58,4.74)
    for i = -1,1 do
        local z = 12103.05+9.4*i
        site.solid(1063.21,z,0.62,0.61,5.04)
        site.light(1054.7,4.4,z,10,0xc9def0,1.22)
    end
end
