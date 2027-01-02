local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local repair = require("games.linden.scenery.traces.models.repairs")
local spill = require("games.linden.scenery.traces.models.spills")
local wrappers = require("games.linden.scenery.traces.models.wrappers")
local length = 96-2*require("games.linden.klint.lanes.profile").road
local line, yellow = M.chalk+0xbfb9a5, M.chalk+0xc28b33
local curb = M.concrete+0x9d998e
local grate = M.iron+0x373a38

local function crossing(k)
    for i = 0,3 do Paint.sheet(k,4.52+i*0.94,0.042,16,0.48,3.38,line) end
    Paint.sheet(k,5.94,0.042,13.54,3.52,0.24,line)
    Paint.sheet(k,5.61,0.042,22,0.21,2.4,line)
    k:tri(4.96,0.042,23.1,5.61,0.042,24.3,6.26,0.042,23.1,line)
    Paint.sheet(k,5.61,0.042,-22,0.21,2.4,line)
    k:tri(4.96,0.042,-20.9,5.61,0.042,-19.7,6.26,0.042,-20.9,line)
    for i = 0,3 do Paint.sheet(k,4.52+i*0.94,0.042,-16,0.48,3.38,line) end
end

-- Keep the warning bands continuous and expose the concrete slab joints between them.
local function edge(k)
    k:box(3.88,0.046,0,0.24,0.14,38,curb)
    Paint.sheet(k,3.52,0.116,0,0.37,38,yellow)
    Paint.sheet(k,3.18,0.116,0,0.072,38,line)
    Paint.sheet(k,2.395,0.116,4,1.46,0.12,yellow)
    Paint.sheet(k,4.27,0.039,6,0.13,13.4,yellow)
    Paint.sheet(k,5.71,0.039,6,2.96,0.14,yellow)
    if k.detail > 1 then return end
    for i = -1,1 do
        Paint.sheet(k,3.52+i*0.104,0.121,0,0.039,37.98,M.chalk+0xe2af52)
    end
    for i = -12,12 do
        k:joint(3.65,0.125,i*1.5,0.67,0.029,0.5)
    end
    for i = -1,1,2 do
        Paint.sheet(k,4.32,0.036,i*10.4,0.39,1.05,grate)
        if k.detail == 0 then
            for j = -4,4 do Paint.sheet(k,4.32,0.042,i*10.4+j*0.1,0.29,0.05,0x151919) end
        end
    end
end

local function grime(k,bay)
    local offset = bay*0.72
    repair.teerflicken(k:at(5.62,0.035,-9-offset,18*bay))
    repair.schieberdeckel(k:at(-5.09,0.035,19+offset,33*bay))
    spill.oelhaut(k:at(5.61,0.035,-3.44,45*bay))
    spill.oelhaut(k:at(-5.53,0.035,4.95-offset,155))
    wrappers.folienrest(k:at(-1.28,0.113,-3.96-offset,68*bay))
    wrappers.schmutzbeutel(k:at(0.57,0.113,7.53,47*bay))
end

return function(k,bay)
    for s = -1,1,2 do
        k:box(6*s,-0.067,0,4,0.2,length,M.asphalt+0x414244)
        k:box(0,0.005,28.5*s,8,0.18,19,M.pavers+0x73706a)
    end
    k:box(0,0.015,0,k.detail==3 and 8 or 7.52,0.19,38,M.flags+0x807e76)
    if k.detail == 3 then return end
    for s = -1,1,2 do
        local lane = k:at(0,0,0,s==1 and 0 or 180)
        edge(lane)
        crossing(lane)
        Paint.sheet(k,7.89*s,0.04,0,0.093,76,yellow)
        Paint.sheet(k,3.96*s,0.04,28.5*s,0.11,19,line)
        Paint.sheet(k,3.96*s,0.04,-28.5*s,0.11,19,line)
    end
    if k.detail > 1 then return end
    for i = -6,6 do k:joint(0,0.113,3*i,6.33,0.022,0.5) end
    for i = -1,1 do k:joint(2.09*i,0.114,0,0.021,38,0.5) end
    if k.detail == 0 then grime(k,bay) end
end
