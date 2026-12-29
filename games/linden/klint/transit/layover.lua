local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local repair = require("games.linden.scenery.traces.models.repairs")
local spills = require("games.linden.scenery.traces.models.spills")
local ochre,cream = M.chalk+0xb58947,M.chalk+0xccc6af

local function layover(k)
    k:box(0,-0.064,0,45,0.189,15.9,M.asphalt+0x494848)
    k:box(0,-0.052,-8.65,33,0.22,1.46,M.flags+0x77746b)
    if k.detail > 2 then return end
    for s=-1,1,2 do
        for i=-1,1 do
            local x,z = 10*s,i*3.94
            for j=-1,1,2 do
                Paint.sheet(k,x,0.035,z+j*1.97,13.43,0.106,ochre)
                Paint.sheet(k,x+j*6.66,0.035,z,0.099,3.98,ochre)
            end
            if k.detail < 2 then
                spills.oelhaut(k:at(x+2,0.035,z+0.38,34*s))
                for j=-1,1,2 do Paint.sheet(k,x+j*1.08,0.037,z,1.59,0.089,cream) end
            end
        end
    end
    if k.detail > 1 then return end
    for j=-2,2 do Paint.sheet(k,j*0.72,0.038,6.7,0.45,2.38,cream) end
    repair.teerflicken(k:at(5,0.034,5,21))
    for j=-5,5 do Paint.sheet(k,0,0.036,1.32*j,6.1,0.146,ochre) end
end

local function mast(k)
    k:post(0,0,0,0.27,0.72,M.concrete+0x787263)
    k:post(0,0.69,0,0.111,6.53,M.iron+0x333735,0.076)
    k:box(0,7.18,0,2.65,0.122,0.124,M.iron+0x333735)
    for s=-1,1,2 do
        k:box(1.11*s,7.08,0.18,0.85,0.25,0.55,M.iron+0x474947)
        k:box(1.11*s,6.932,0.18,0.76,0.05,0.515,0x18fff0cd)
    end
end

return function(site)
    site.part(layover,84,13028,0)
    site.bus(74,13031.94,90,3)
    site.bus(94,13031.94,90,5)
    site.bus(94,13024.06,-90,6)
    for _,x in ipairs({72,96}) do
        site.part(mast,x,13019.35,0)
        site.light(x,6.85,13021,14.4,0xffd099,1.83)
        site.solid(x,13019.35,0.53,0.53,7.22)
    end
end
