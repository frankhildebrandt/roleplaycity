local F = require("games.linden.klint.airport.terminal.fixtures")
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local navy, gold, iron = 0x192f44,0xe9bd6c,M.iron+0x303a42
local enamel, stone = 0x405869,M.plaster+0xc1bdac

local function shield(k)
    for i=0,1 do
        local w=0.41-i*0.055
        local z=0.022+i*0.006
        local color=i==0 and gold or navy
        Paint.face(k,0,0.12,z,2*w,w,color)
        k:tri(-w,0.12-w/2,z,0,0.12-w*1.56,z,w,0.12-w/2,z,color)
    end
    for i=0,4 do
        local a=math.rad(i*72)
        Paint.face(k,math.sin(a)*0.109,math.cos(a)*0.109-0.017,0.04,0.089,0.226,gold,-72*i)
    end
end

-- The counter is open at eye height, with a continuous physical partition below the glazing.
local function window(k)
    k:box(0,0.56,0,4,1.12,0.35,navy)
    k:box(0,1.09,0,4.14,0.12,0.93,iron)
    k:box(0,1.03,0.46,4.12,0.044,0.037,gold)
    k:box(0,4.5,0,4,3.8,0.28,stone)
    for i=-1,1 do
        k:box(i*1.94,1.86,0,0.09,1.54,0.12,iron)
        if i~=0 then
            k:box(i*1,1.33,0,1.89,0.045,0.033,0x829ea4)
            k:rod(i-0.59,1.85,0,i-0.19,2.4,0,0.017,0x9caead)
        end
    end
    k:box(0,3.38,0.22,5.44,1.12,0.24,navy)
    k:box(0,2.87,0.35,5.44,0.044,0.03,gold)
    shield(k:at(-2.1,3.42,0.35))
    k:box(0,1.22,0.28,0.39,0.11,0.21,iron)
    k:rod(0,1.27,0.27,0,1.52,0.34,0.019,iron)
    k:ball(0,1.52,0.34,0.045,iron)
end

local function lockers(k)
    for i=-2,2 do
        local x=i*0.58
        k:box(x,1.15,0,0.58,2.27,0.62,iron)
        k:box(x,1.18,0.322,0.556,2.13,0.036,enamel)
        k:box(x+0.19,1.11,0.37,0.051,0.24,0.081,iron)
        k:box(x,1.7,0.342,0.22,0.075,0.017,0xd4caae)
        for j=0,3 do k:box(x,1.89+j*0.061,0.345,0.29,0.022,0.017,iron) end
    end
end

return function(site)
    local function wall(x,z,w,d)
        site.part(function(k)
            k:box(0,3.18,0,w,6.36,d,stone)
            k:box(0,0.6,0,w+0.027,1.2,d+0.027,navy)
            k:box(0,1.26,0,w+0.03,0.058,d+0.03,gold)
        end,x,z,0)
        site.solid(x,z,w,d,6.36)
    end
    wall(92,11.75,0.24,10.5)
    wall(105.8,3.25,0.24,6.5)
    wall(105.8,13.75,0.24,6.5)
    require("games.linden.klint.airport.terminal.wing")(site,wall)
    wall(94,6.5,4,0.26)
    wall(100.45,6.5,0.9,0.26)
    wall(104.45,6.5,2.7,0.26)
    site.part(window,98,6.5,180)
    site.solid(98,6.5,4,0.35,6.35)
    site.sign("AIRPORT POLICE",97.48,3.39,6.12,180,0.44,0xffe6b7)
    local door=site.door(21,102,6.5,0,2.2,"steel",0)
    door.automatic,door.teamOnly,door.access=true,false,"station"
    site.part(function(k)
        k:box(0,4.6,0,2.2,3.51,0.27,stone)
        k:box(0,3.17,0,2.16,0.59,0.34,navy)
        k:box(0,2.94,0,2.16,0.051,0.36,gold)
    end,102,6.5,0)
    site.sign("STAFF ONLY",102,3.2,6.31,180,0.24)
    F.seats(site,98,7.88,0,2)
    F.desk(site,100,12.88,2.97)
    site.part(lockers,92.53,14.47,90)
    site.solid(92.53,14.47,0.7,2.9,2.3)
    F.sign(site,"SECURITY",97,3.37,16.67,180,3.49)
    F.sign(site,"HOLDING",103,3.37,16.67,180,3.49)
    F.sign(site,"POLICE",97,3.42,17.4,0,3.05)
    F.lamp(site,96.8,13.8)
    F.lamp(site,103.6,13.8)
end
