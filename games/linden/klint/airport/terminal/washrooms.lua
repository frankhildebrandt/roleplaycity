local F = require("games.linden.klint.airport.terminal.fixtures")
local M = require("games.linden.scenery.materials")
local tile, teal, white = M.plaster+0xb7bdaf,0x345551,0xe2dfd2
local metal = 0x888f89
local sinks = require("games.linden.klint.airport.terminal.vanity")

local function cubicle(k)
    k:box(0,0.49,0.27,0.56,0.96,0.27,white)
    k:post(0,0.055,-0.13,0.17,0.35,white,0.29,12)
    k:post(0,0.41,-0.13,0.31,0.049,teal,nil,12)
    k:post(0,0.46,-0.13,0.22,0.013,0x69716a,nil,12)
    k:box(-0.46,0.72,0.18,0.18,0.15,0.16,white)
    k:box(0,0.97,0.26,0.09,0.03,0.054,metal)
end

return function(site)
    local function wall(x,z,w,d,h,c)
        site.part(function(k) k:box(0,h/2,0,w,h,d,c) end,x,z,0)
        site.solid(x,z,w,d,h)
    end
    local function entrance(id,x,z)
        for s=-1,1,2 do wall(x,z+s*1.73,0.14,1.66,3.75,teal) end
        site.washroomDoor(id,x,z,90,1.8)
        site.part(function(k)
            k:box(0,3.32,0,1.8,0.94,0.15,teal)
        end,x,z,90)
        F.sign(site,"RESTROOMS",x+0.22,3.35,z,90,3.15)
    end
    local function ceiling(x,z,w,d)
        site.part(function(k)
            k:box(0,3.75,0,w,0.16,d,teal)
            k:box(0,3.63,0,2.25,0.063,0.28,0x01fff8e4)
            k:box(0,0.036,0,w,0.014,d,0x687977)
        end,x,z,0)
        site.light(x,3.45,z,5.1,0xfff2d5,1.15)
    end
    -- A private washroom within the police office.
    entrance(24,95.8,9.2)
    ceiling(93.95,9.2,3.74,5.22)
    wall(93.94,11.76,3.8,0.14,3.75,tile)
    site.part(sinks,93.94,7.08,0)
    site.solid(93.94,7.08,3.15,0.73,0.96)
    site.part(cubicle,92.62,10.45,-90)
    site.solid(92.62,10.45,0.89,0.65,0.98)
    wall(93.18,9.73,2.04,0.12,2.95,teal)

    -- Two public stalls open off the meeting hall, outside both controlled areas.
    entrance(25,71.9,12.56)
    ceiling(69,13.47,5.8,6.86)
    wall(69,10,5.8,0.15,3.75,tile)
    wall(66.1,13.45,0.15,6.9,3.75,tile)
    wall(71.9,16,0.14,1.8,3.75,teal)
    site.part(sinks,68.44,10.51,0)
    site.solid(68.44,10.51,3.15,0.73,0.96)
    wall(69,15.59,0.13,2.56,2.93,teal)
    for i=0,1 do
        local x=67.59+2.82*i
        for s=-1,1,2 do wall(x+s*1.01,14.31,0.8,0.13,2.93,teal) end
        site.washroomDoor(26+i,x,14.31,0)
        site.part(cubicle,x,16.24,0)
        site.solid(x,16.24,0.64,0.93,0.98)
    end

    -- The processing washroom has its own entrance and a clear aisle beside the cubicles.
    F.sign(site,"RESTROOMS",70.27,3.43,34.71,180,3.09)
    site.part(sinks,68.25,37.28,90)
    site.solid(68.25,37.28,0.73,3.15,0.96)
    site.part(function(k)
        k:box(0,3.6,0,4.14,0.16,12.5,teal)
        k:box(0,0.037,0,4,0.019,12.42,0x697776)
        for i=-1,1 do k:box(0.82,3.45,i*4,0.32,0.08,2.4,0x01fff7d9) end
    end,69.85,41.45,0)
    for i=0,2 do
        local z=40.8+i*2.7
        wall(68.99,z-1.35,2.47,0.11,2.93,teal)
        for s=-1,1,2 do wall(70.17,z+s*0.98,0.12,0.74,2.93,teal) end
        site.washroomDoor(18+i,70.17,z,90)
        site.part(cubicle,68.23,z,-90)
        site.solid(68.29,z,0.86,0.64,0.98)
        site.light(70.5,3.26,z-1.6,5.1,0xfff1de,1.1)
    end
    wall(68.99,47.55,2.47,0.11,2.93,teal)
    wall(95.5,42,9,0.16,3.65,tile)
    wall(91,42.85,0.18,1.7,3.65,teal)
    wall(91,46.8,0.18,2.4,3.65,teal)
    site.part(function(k)
        k:box(0,3.6,0,9.3,0.2,6,teal)
        k:box(0,3.44,0,5,0.06,0.32,0x01fff7d9)
        k:box(0,0.032,0,8.9,0.01,5.6,0x6a7571)
    end,95.5,45,0)
    F.sign(site,"RESTROOMS",90.84,3.09,44.68,-90,3.9)
    site.light(95.5,3.32,44.5,6.8,0xfff1de,1.47)
    wall(92.55,46.06,0.12,3.46,2.8,teal)
    wall(99.9,44.9,0.16,5.9,3.65,tile)
    site.part(sinks,96.8,42.49,0)
    site.solid(96.8,42.49,3.15,0.73,0.96)
    for i=0,2 do
        local x=93.86+i*2.42
        wall(x-1.21,46.6,0.095,2.45,2.49,teal)
        for s=-1,1,2 do wall(x+s*0.91,45.4,0.6,0.12,2.49,teal) end
        site.washroomDoor(14+i,x,45.4,0)
        site.part(cubicle,x,47.26,0)
        site.solid(x,47.18,0.64,0.92,0.98)
    end
end
