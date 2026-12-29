local F = require("games.linden.klint.airport.terminal.fixtures")
local M = require("games.linden.scenery.materials")
local iron,steel,cream = M.iron+0x3e4544, 0x797e7c, 0xbcb8a4
local amber,navy = 0xcd8b32,0x243b44

local function scanner(k)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        k:box(s*1.14,1.31,0,0.27,2.62,0.86,cream)
        k:box(s*1.14,1.75,0.44,0.26,0.89,0.067,navy)
        k:box(s*1.14,1.96,0.48,0.14,0.084,0.02,0x016dbc79)
        k:box(s*1.14,0.21,0,0.35,0.38,1.01,iron)
    end
    k:box(0,2.63,0,2.56,0.32,0.89,cream)
    k:box(0,2.63,0.45,1.76,0.19,0.047,navy)
    k:box(0,2.63,0.48,0.48,0.067,0.046,0x018fbd7e)
    k:box(0,0.031,0,2.1,0.01,3.6,navy)
end

local function conveyor(k)
    if k.detail > 1 then return end
    k:box(0,0.42,0,1.83,0.81,5.18,iron)
    k:box(0,1.32,0,1.94,1.82,2.33,cream)
    for s = -1,1,2 do
        k:box(0,1.36,1.18*s,1.39,0.99,0.092,0x191d1b)
        k:box(0,2.023,1.18*s,1.86,0.108,0.09,amber)
        k:box(s*0.87,0.86,0,0.09,0.16,5.28,steel)
        if k.detail == 0 then
            for i = 1,8 do
                local z = s*(1.15+i*0.17)
                k:rod(-0.83,0.81,z,0.83,0.81,z,0.073,steel,6)
            end
            for i = -4,4 do k:box(i*0.145,1.39,s*1.241,0.095,0.94,0.035,iron) end
        end
    end
    k:box(0,1.11,1.95,0.86,0.45,0.71,M.iron+0x784832)
    k:box(0,1.36,1.95,0.32,0.079,0.075,iron)
end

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
    F.sign(site,"SECURITY",lane,3.54,18.43,0,3.66)
    F.sign(site,"CITY EXIT",84,3.54,2.34,0,6.7)
    F.sign(site,"ARRIVALS",84,3.68,44,180,6.31)
    site.part(scanner,lane,19.65,0)
    for s = -1,1,2 do
        site.solid(lane+s*1.14,19.65,0.35,1.01,2.68)
    end
    site.part(conveyor,lane+2.85,20.29,0)
    site.solid(lane+2.85,20.29,1.94,5.28,2.23)
    timetable(site)
end
