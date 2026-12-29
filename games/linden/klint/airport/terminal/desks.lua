local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local C = require("games.linden.klint.airport.clearance")
local iron,wood,brass=M.iron+0x26373e,M.planks+0x845d43,0xc0a67e
local Desks={}

local function clearance(k)
    k:box(0,0.736,0,3.54,0.106,1.04,wood)
    k:box(1.34,0.736,-1.34,0.86,0.106,1.64,wood)
    k:box(0,0.413,0.409,3.34,0.54,0.073,iron)
    k:box(1.66,0.413,-0.83,0.073,0.54,2.45,iron)
    for _,p in ipairs({{-1.36,0},{1.31,-1.78}}) do
        local x,z=unpack(p)
        k:box(x,0.36,z,0.66,0.65,0.71,iron)
        for i=0,2 do
            k:box(x,0.173+i*0.2,z-0.372,0.6,0.178,0.034,wood)
            k:box(x,0.209+i*0.2,z-0.407,0.23,0.021,0.045,brass)
        end
    end
    k:box(1.48,0.38,0.23,0.11,0.68,0.12,iron)
end

function Desks.clearance(site)
    local x,z=C.x,C.desk-13056
    site.part(clearance,x,z,0)
    site.solid(x,z,3.54,1.04,0.79)
    site.solid(x+1.34,z-1.34,0.86,1.64,0.79)
end

local function counter(k)
    k:box(0,0.55,0,3.13,1.06,0.82,0x192f44)
    k:box(0,1.09,0,3.28,0.099,1.02,wood)
    k:box(0,0.96,0.42,3.13,0.049,0.033,brass)
    k:box(-0.74,1.32,0,0.11,0.39,0.11,iron)
    k:box(-0.74,1.54,0,0.87,0.51,0.088,iron)
    k:box(-0.74,1.54,-0.047,0.79,0.43,0.015,0x01274d59)
    for i=-2,2 do k:box(-0.76,1.54+i*0.055,-0.058,0.45+i*0.065,0.016,0.006,0x0182c7b2) end
    k:box(-0.72,1.165,-0.3,0.62,0.05,0.213,iron)
    k:box(-0.23,1.165,-0.33,0.095,0.055,0.13,iron)
    Paint.sheet(k,0.71,1.143,-0.09,0.39,0.52,0xd5cfba,14)
end

-- Top lights span the whole opening. The sliding leaves retract behind the side panels.
local function partition(k)
    k:box(0,4.59,0,10,3.54,0.12,M.glass+0x425862)
    for _,y in ipairs({2.91,4.69,6.23}) do k:box(0,y,0,10,0.135,0.24,iron) end
    for _,x in ipairs({-4.91,-2.54,-0.54,0.57,3.85,4.93}) do
        k:box(x,3.17,0,0.114,6.34,0.24,iron)
    end
    k:box(2.21,4.59,0,0.093,3.53,0.2,iron)
    for _,v in ipairs({{-3.77,2.46},{0.015,1.11},{4.425,1.15}}) do
        local x,w=unpack(v)
        k:box(x,0.6,0,w,1.2,0.16,0x243b50)
        k:box(x,1.99,0,w,1.73,0.1,M.glass+0x49636e)
        k:box(x,1.17,0,w,0.081,0.22,brass)
        k:box(x,0.12,0,w,0.23,0.23,iron)
    end
end

-- Keep the clear centre readable against the room beyond with tinted edges and paired highlights.
local function glazing(k)
    local tint,edge=M.glass+0x739598,0xa9c5c6
    k:box(0,2.77,0,3.28,0.17,0.084,tint)
    k:box(0,2.84,0,3.35,0.102,0.68,iron)
    for s=-1,1,2 do
        k:box(1.59*s,1.98,0,0.1,1.74,0.69,iron)
        k:box(1.48*s,1.94,0,0.14,1.66,0.06,tint)
        k:box(0.94*s,1.235,0,1.09,0.19,0.062,tint)
        k:box(0.425*s,1.235,0,0.052,0.19,0.099,iron)
        k:rod(s*0.82,2.04,0,s*0.82+0.38,2.58,0,0.015,edge)
        k:rod(s*0.82+0.17,2.08,0,s*0.82+0.4,2.42,0,0.008,edge)
        for i=0,4 do k:box(s*(0.78+i*0.132),1.48,0,0.067,0.026,0.022,edge) end
    end
    k:box(0,1.339,0,2.93,0.028,0.066,edge)
    k:box(0,1.33,0,0.89,0.056,0.111,iron)
    k:box(0,1.16,-0.064,0.84,0.04,0.64,0x838b88)
    k:box(0,1.182,-0.064,0.74,0.008,0.54,0x424e50)
end

function Desks.police(site)
    local gate=site.door(33,91,20.46,90,2,"steel",0)
    gate.access,gate.automatic,gate.teamOnly="staff",true,false
    site.part(partition,91,22,-90)
    site.solid(91,22,0.2,10,3.5,2.85)
    for _,span in ipairs({{18.23,2.46},{22.015,1.11},{26.425,1.15}}) do
        site.solid(91,span[1],0.2,span[2],2.85)
    end
    site.part(counter,91,24.21,-90)
    site.solid(91,24.21,1.02,3.28,1.14)
    site.sign("AIRPORT POLICE",90.55,0.68,24.21,-90,0.259,0xffe6b7)
    site.part(glazing,90.75,24.21,-90)
    site.solid(90.75,24.21,0.08,3.28,1.55,1.3)
    for s=-1,1,2 do site.solid(90.75,24.21+s*1.02,0.08,1.24,0.16,1.14) end
    site.solid(90.75,24.21,0.64,0.84,0.046,1.14)
end

return Desks
