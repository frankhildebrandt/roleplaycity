local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local City = require("games.linden.scenery.city.fixtures")
local Local = require("games.linden.klint.furniture.fixtures")
local repairs = require("games.linden.scenery.traces.models.repairs")
local spills = require("games.linden.scenery.traces.models.spills")
local iron, zinc = M.iron+0x353838,M.iron+0x666659
local stone = M.concrete+0x928979

-- Service entrance behind the two eastern blocks on Approach Road.
local function lot(k)
    Paint.sheet(k,0,0.024,0,52,15.8,M.asphalt+0x4d4a47)
    Paint.sheet(k,0,0.031,6.21,52,3.38,M.flags+0x736e65)
    Paint.sheet(k,9,0.036,6.86,6.43,5.4,M.asphalt+0x3e3f3d)
    Paint.sheet(k,-3,0.027,-7.65,18,3.17,M.pavers+0x777067)
    if k.detail>1 then return end
    for i=-10,10 do
        if i<3 or i>4 then Paint.sheet(k,i*2.52,0.034,6.21,0.026,3.38,iron) end
    end
    for _,x in ipairs({5.66,12.34}) do
        Paint.sheet(k,x,0.041,5.74,0.098,4.52,M.chalk+0xbba16d)
        k:box(x,0.11,4.12,0.33,0.21,1.52,stone)
    end
    if k.detail>0 then return end
    spills.oelhaut(k:at(-10,0.028,1.36,27))
    repairs.teerflicken(k:at(6,0.03,1,69))
    repairs.schieberdeckel(k:at(9,0.043,4,43))
    repairs.nahtverguss(k:at(-15,0.029,1.6,72))
end

local function pole(k)
    k:post(0,0,0,0.169,7.53,M.bark+0x503b2b,0.119)
    k:box(0,6.83,0,0.157,0.152,2.4,zinc)
    k:rod(0,5.53,0,0,5.94,-1.64,0.067,iron)
    k:box(0,5.93,-1.75,0.61,0.17,0.87,iron)
    k:box(0,5.83,-1.75,0.54,0.061,0.74,0x18ffc079)
    if k.detail>1 then return end
    for s=-1,1,2 do
        k:rod(0,6.3,0,0,6.82,s*0.89,0.035,zinc)
        k:post(0,6.91,s,0.077,0.21,iron)
        k:post(0,0.52+s*0.121,0,0.174,0.109,M.iron+0xae8036)
    end
    k:box(0,1.77,0.213,0.392,0.65,0.221,zinc)
    k:post(0,1.92,0.2,0.023,4.46,iron)
end

local function wires(k,span)
    if k.detail>1 then return end
    for s=-1,1,2 do
        local y = 7.09
        for i=1,8 do
            local t = i/8
            local v = 7.09-3.1*t*(1-t)
            k:rod(span*(t-0.125),y,s,span*t,v,s,0.022,iron,3)
            y=v
        end
    end
end

local function furniture(k,draw,seed)
    if k.detail<3 then draw(k,{seed=seed}) end
end

local function fixture(site,kind,x,z,angle)
    local f = Local[kind] or City[kind]
    site.part(furniture,x,z,angle,f.draw,math.floor(x*19))
    site.solid(x,z,f[1],f[2],f[3],0,angle)
end

return function(site,parking)
    site.part(lot,147,13018,0)
    -- Keep a walk along the three façades ending at z=13013.5.
    parking(site,128,13017.25,180)
    parking(site,166,13021,0)
    local poles = {123,147,174.8}
    for i,x in ipairs(poles) do
        site.part(pole,x,13022,0)
        site.light(x,5.71,13020.3,11,0xffbb78,1.43)
        site.solid(x,13022,0.36,0.36,7.53)
        if poles[i+1] then site.part(wires,x,13022,0,poles[i+1]-x) end
    end
    for _,x in ipairs({126,130.3,134.6,138.9,143.2,149.5}) do fixture(site,"fence",x,13022.28,0) end
    fixture(site,"lime",124,13010,0)
    fixture(site,"lime",140,13020,0)
    fixture(site,"lime",176,13018,0)
    fixture(site,"cycles",146,13016.5,0)
    fixture(site,"dumpster",150.53,13016.3,90)
    fixture(site,"scrap",150.53,13019.4,90)
    fixture(site,"hydrant",120.7,13023.16,0)
    fixture(site,"mailbox",134.5,13023.21,0)
end
