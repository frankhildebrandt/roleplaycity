local M = require("games.linden.scenery.materials")
local Planting = require("games.linden.klint.planting")
local Paint = require("games.linden.scenery.traces.paint")
local bay = require("games.linden.klint.transit.routes").shelter
local F = require("games.linden.klint.airport.terminal.fixtures")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local iron, zinc = M.iron+0x373936, M.iron+0x878a85
local amber, cream = M.chalk+0xbd8b33, M.chalk+0xc6c0ad
local navy = M.iron+0x20303a

local function pavement(k)
    k:box(0,-0.032,0,24,0.15,10.6,M.flags+0x686967)
    if k.detail > 1 then return end
    for i = -4,3 do Paint.sheet(k,i*3,0.045,0,0.026,10.6,iron) end
    for i = -1,1 do Paint.sheet(k,0,0.046,i*2.7,24,0.023,iron) end
    Paint.sheet(k,0,0.048,-4.92,24,0.26,amber)
    if k.detail == 0 then Repairs.nahtverguss(k:at(5,0.048,-2.5,23)) end
end

local function crosswalk(k)
    if k.detail == 3 then return end
    for i = -4,4 do Paint.sheet(k,0,0.068,i*0.76,4.4,0.41,cream) end
    for s = -1,1,2 do Paint.sheet(k,s*3.86,0.068,-s*1.72,0.31,3.21,cream) end
end

local function bollard(k)
    if k.detail > 1 then return end
    k:post(0,0,0,0.214,0.115,iron)
    k:post(0,0.108,0,0.134,0.948,iron)
    k:post(0,1.055,0,0.139,0.061,zinc,0.07)
    for i=1,2 do k:post(0,0.61+0.15*i,0,0.137,0.094,amber) end
end

local function carts(k)
    if k.detail > 1 then return end
    for i=-2,2 do
        local x=i*0.61
        k:box(x,0.236,0,1.06,0.073,0.58,zinc)
        k:box(x+0.39,0.87,0,0.28,0.261,0.61,navy)
        k:rod(x+0.63,1.07,-0.35,x+0.63,1.07,0.35,0.041,iron)
        for side=-1,1,2 do
            local z = side*0.31
            k:rod(x+0.344,0.23,z,x+0.63,1.07,z,0.026,zinc)
            if k.detail == 0 then
                k:rod(x+0.37,0.13,z-0.037,x+0.37,0.13,z+0.037,0.098,iron)
                k:rod(x-0.45,0.24,z,x+0.37,0.24,z,0.027,zinc)
                k:rod(x+0.24,0.74,z,x+0.62,0.74,z,0.026,zinc)
                k:rod(x+0.24,0.96,z,x+0.62,0.96,z,0.026,zinc)
            end
        end
    end
end

local function shelter(k)
    k:bevel(0,3.16,0,10.1,0.26,3.25,navy,0.057)
    k:bevel(0,3.23,-1.62,10.12,0.067,0.061,amber,0.014)
    if k.detail > 2 then return end
    for i=-2,2 do k:box(i*2.41,1.54,1.18,0.143,3.12,0.14,zinc) end
    k:box(0,1.59,1.19,9.56,2.38,0.078,M.glass+0x34454a)
    k:box(0,1.29,1.12,9.69,0.096,0.06,amber)
    -- Keep all three legends on the same fascia, below the roof and ahead of the supports.
    k:bevel(0,2.69,-1.331,9.42,0.71,0.13,navy,0.032)
    for s=-1,1,2 do k:box(s*2.59,2.69,-1.402,0.034,0.46,0.012,amber) end
    for s = -1,1,2 do
        k:box(s*3.37,3.02,0,1.78,0.035,0.23,0x01ffdda1)
        k:bevel(s*4.82,1.56,-1.16,0.143,3.12,0.14,zinc,0.022)
    end
end

return function(site)
    for _,x in ipairs({60,84,108}) do site.part(pavement,x,-5.24,0) end
    site.part(crosswalk,84,-14.29,0)
    for _,x in ipairs({56.5,77.5,90.5,111.5}) do
        local bed = {w=4.2,seed=8,style="terminal"}
        site.part(Planting.trough,x,-0.77,180,bed)
        site.solid(x,-0.77,bed.w,0.78,0.94)
    end
    for _,x in ipairs({66,76,79,81,87,89,92,102}) do
        site.part(bollard,x,-8.51,0)
        site.solid(x,-8.51,0.31,0.31,1.11)
    end
    for _,x in ipairs({70,98}) do
        site.part(carts,x,-2.62,0)
        site.solid(x,-2.62,3.72,0.74,1.13)
    end
    for _,x in ipairs({80,88}) do site.light(x,3.72,-3.4,6.8,0xffdba8,1.36) end
    site.part(shelter,103,-6.76,0)
    site.sign("BAY "..bay.platform,106.59,2.69,-8.17,180,0.351,0xffbb4e)
    site.sign("GROUND TRANSPORT",103,2.69,-8.17,180,0.31)
    site.sign("0"..table.concat(bay.lines,"   0"),99.41,2.69,-8.17,180,0.351,0xffbb4e)
    site.solid(103,-5.58,9.8,0.16,3.12)
    for s=-1,1,2 do
        site.solid(103+s*4.82,-7.92,0.15,0.15,3.12)
        F.seats(site,103+s*2.22,-6.51,0,5)
    end
    site.light(103,2.91,-7.2,6.32,0xc0dfef,1.13)
end
