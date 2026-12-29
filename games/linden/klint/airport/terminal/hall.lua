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

local function queue(k)
    if k.detail > 1 then return end
    for i = -1,1 do
        k:post(0,0,i*2.35,0.24,0.09,iron)
        k:post(0,0.09,i*2.35,0.046,0.95,steel)
        k:post(0,0.88,i*2.35,0.078,0.19,navy)
    end
    k:box(0,0.94,0,0.028,0.091,4.7,navy)
end

local function board(k)
    if k.detail > 1 then return end
    k:box(0,2.75,0,8.65,3.13,0.24,iron)
    k:box(0,4.12,0.13,8.56,0.29,0.063,amber)
    for i = 0,5 do
        k:box(0,1.55+i*0.41,0.128,8.51,0.38,0.053,0x191c1e)
    end
end

local function timetable(site)
    site.part(board,60,0.39,0)
    site.sign("GROUND TRANSPORT",60,4.13,0.57,0,0.25,navy)
    local lines = {"Ironhook","Crown Point","Slate Row","Spindle Yard","Mist Wharf","Ashbank"}
    for i,destination in ipairs(lines) do
        local y = 4.01-i*0.41
        site.sign("0"..i,56.44,y,0.58,0,0.28,0xffb550)
        site.sign(destination,59.42,y,0.58,0,0.29)
        site.sign("Bay "..(i%3+1),63.09,y,0.58,0,0.26,0xffb550)
    end
end

return function(site)
    for x = 54,114,10 do F.lamp(site,x,8) end
    for x = 74,94,10 do for z = 22,46,11 do F.lamp(site,x,z) end end
    F.sign(site,"SECURITY",84,3.84,23,0,6.8)
    F.sign(site,"CITY EXIT",84,3.54,2.34,0,6.7)
    F.sign(site,"ARRIVALS",84,3.68,44,180,6.31)
    site.part(scanner,84,21,0)
    for s = -1,1,2 do
        site.solid(84+s*1.14,21,0.35,1.01,2.68)
        site.part(queue,84+s*1.53,26,0)
        site.solid(84+s*1.53,26,0.37,5.08,1.07)
        F.seats(site,84+s*13.53,35,-s*90,5)
        for _, z in ipairs({6,12}) do F.seats(site,84+s*12,z,0,6) end
    end
    site.part(conveyor,80.93,21.2,0)
    site.solid(80.93,21.2,1.94,5.28,2.23)
    F.desk(site,88.18,21.15,3.53)
    F.desk(site,110,12,4.6)
    F.sign(site,"INFORMATION",110,3.29,11.8,0,4.83)
    timetable(site)
end
