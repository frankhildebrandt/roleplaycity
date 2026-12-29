local F = require("games.linden.klint.airport.terminal.fixtures")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local C = require("games.linden.klint.airport.clearance")
local iron, amber, white = M.iron+0x293d41, 0xe7a342, 0xe8e3cc
local teal = 0x226a62
local worn = M.plaster

-- Leave a clear sight line between the two bands of smoked safety glass.
local function screen(k,w)
    if k.detail > 1 then return end
    local n = math.ceil(w/2.1)
    k:box(0,0.54,0,w,1.02,0.06,M.glass+0x547077)
    k:box(0,4.58,0,w,3.54,0.06,M.glass+0x415c64)
    for _,y in ipairs({0.12,1,2.8,4.72,6.21}) do k:box(0,y,0,w,0.105,0.16,iron) end
    k:box(0,1.29,0,w,0.083,0.04,amber)
    for i=0,n do
        local x=w*(i/n-0.5)
        k:box(x,3.18,0,0.09,6.36,0.18,iron)
        if i<n then
            for j=1,7 do k:box(x+j*w/n/8,1.43,0,0.093,0.042,0.035,white) end
            k:rod(x+0.12,1.92,0,x+0.47,2.55,0,0.013,0x93aaad)
            k:rod(x+0.27,2,0,x+0.48,2.38,0,0.008,0x93aaad)
        end
    end
end

local function guide(k,color)
    Paint.sheet(k,0,0.052,0.191,0.163,0.993,worn+color)
    for s=-1,1,2 do
        Paint.sheet(k,s*0.163,0.054,-0.279,0.513,0.153,worn+color,-45*s)
    end
end

local function paths(k)
    if k.detail > 1 then return end
    for _,x in ipairs({-1.23,1.23}) do
        Paint.sheet(k,x,0.043,9.7,0.085,20.6,worn+teal)
        Paint.sheet(k,x*1.1,0.043,9.7,0.04,20.6,worn+white)
    end
    for z=3,18,4 do guide(k:at(0,0,z),teal) end
    Paint.stroke(k,0.047,0.13,worn+amber,{0,-0.9,-1.2,-2.1,-23,-2.1,-23,6.65})
    for _,x in ipairs({-4,-10,-16,-21}) do guide(k:at(x,0,-2.1,90),amber) end
    for _,z in ipairs({1,5.7}) do guide(k:at(-23,0,z,180),amber) end
    for _,z in ipairs({-2.1,3.5}) do
        Paint.sheet(k,-24.27,0.047,z,2.54,0.13,worn+amber)
        guide(k:at(-25.5,0,z,90),amber)
    end
    guide(k:at(C.lane-84,0,-5),teal)
end

local function pad(k)
    Paint.sheet(k,0,0.042,0,1.638,1.428,0x293b39)
    Paint.sheet(k,0,0.044,0,1.59,1.37,worn+white)
    Paint.sheet(k,0,0.048,0,1.5,1.28,worn+teal)
    for s=-1,1,2 do
        local shoe=k:at(0.135*s,0,0,-9*s)
        Paint.spot(shoe,0,0.053,-0.079,0.079,0.137,worn+white,{1,0.96,0.92,0.84,0.85,1,1.04,1.01,1,1})
        Paint.spot(shoe,0,0.053,0.129,0.059,0.055,worn+white,{1,1,1,1,1,1,1,1})
        for i=-1,1 do
            Paint.sheet(shoe,0,0.055,-0.091+i*0.044,0.163,0.009,teal,7*s)
        end
        for t=-1,1,2 do
            Paint.sheet(k,s*0.61,0.052,t*0.51,0.16,0.023,worn+white)
            Paint.sheet(k,s*0.68,0.052,t*0.45,0.023,0.14,worn+white)
        end
    end
end

return function(site)
    for _,v in ipairs({{77.25,10.5},{92.75,14.5}}) do
        local x,w=unpack(v)
        site.part(screen,x,27,0,w)
        site.solid(x,27,w,0.18,6.35)
    end
    local door=site.door(13,84,27,0,3,"blue",0)
    door.automatic,door.teamOnly=true,false
    site.part(function(k)
        k:box(0,4.61,0,3,3.51,0.17,M.glass+0x3c535d)
        k:box(0,2.95,0,3.4,0.21,0.33,iron)
    end,84,27,0)
    site.part(paths,84,27,0)
    F.sign(site,"IMMIGRATION",84,3.57,27.3,0,6.1)
    F.sign(site,"<  INTERVIEWS   /   GROUP",82,3.85,23.75,0,6.7)
    F.sign(site,"CLEARANCE",C.x,3.14,21.38,0,4.25)
    local desks=require("games.linden.klint.airport.terminal.desks")
    desks.clearance(site)
    desks.police(site)
    site.part(pad,C.x,C.mark-13056,0)
    F.seats(site,87,18.3,180,5)
    F.seats(site,65.7,33.96,0,6)
    F.lamp(site,60,24)
    F.lamp(site,70,31)
end
