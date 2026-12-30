local F = require("games.linden.klint.airport.terminal.fixtures")
local M = require("games.linden.scenery.materials")
local iron,steel = M.iron+0x3e4544, 0x797e7c
local amber,navy = 0xcd8b32,0x243b44

local scanner = require("games.linden.klint.airport.terminal.screening").detector
local conveyor = require("games.linden.klint.airport.terminal.xray")

local boardZ = 3
local lines = require("games.linden.klint.airport.destinations")

local function board(k)
    if k.detail > 1 then return end
    for s=-1,1,2 do
        k:box(s*3.48,5.83,0,0.076,0.64,0.076,iron)
        k:box(s*3.48,5.96,0,0.34,0.07,0.23,steel)
        k:box(s*3.48,5.56,0,0.28,0.11,0.19,steel)
    end
    k:box(0,4.2,0,8.65,2.7,0.24,iron)
    k:box(0,5.32,0.13,8.56,0.33,0.063,amber)
    for i=1,#lines do
        k:box(0,5.27-i*0.36,0.128,8.51,0.33,0.053,0x191c1e)
    end
end

local function timetable(site)
    site.part(board,60,boardZ,0)
    site.solid(60,boardZ,8.65,0.32,2.7,2.85)
    local z = boardZ+0.18
    site.sign("GROUND TRANSPORT",60,5.32,z,0,0.25,navy)
    for i,destination in ipairs(lines) do
        local y = 5.27-i*0.36
        site.sign("0"..i,56.44,y,z,0,0.26,0xffb550)
        site.sign(destination,59.42,y,z,0,0.27)
        site.sign("Bay "..(i%3+1),63.09,y,z,0,0.25,0xffb550)
    end
end

return function(site)
    for x = 54,114,10 do F.lamp(site,x,8) end
    for x = 74,94,10 do for z = 22,46,11 do F.lamp(site,x,z) end end
    local lane = require("games.linden.klint.airport.clearance").lane
    F.sign(site,"SECURITY",lane,3.72,18.43,0,3.66)
    F.sign(site,"CITY EXIT",84,3.54,2.34,0,6.7)
    F.sign(site,"ARRIVALS",84,3.68,44,180,6.31)
    local z = require("games.linden.klint.airport.clearance").detector-13056
    site.part(scanner,lane,z,0)
    for s = -1,1,2 do
        site.solid(lane+s*1.14,z,0.35,1.01,2.68)
    end
    site.part(conveyor,lane+2.85,20.29,0)
    site.solid(lane+2.85,20.29,1.94,5.28,2.23)
    timetable(site)
end
