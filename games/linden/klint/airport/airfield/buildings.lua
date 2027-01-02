local M = require("games.linden.scenery.materials")
local works = require("games.linden.klint.rooftops.works")
local iron, zinc = M.iron+0x353c3d, M.iron+0x838981
local stone, asphalt = M.concrete+0x77766f, M.roof+0x464d4b
local glass, ochre = M.glass+0x354953, M.iron+0xb27c32
local towerRadius = 4.58

local function hangar(k)
    k:box(0,5.43,0,58,11.06,38,M.salt+0x6a726e)
    for s=-1,1,2 do
        local x,z = s*29.57,s*19.56
        k:tri(0,15,z,-29.57*s,10.93,z,29.57*s,10.93,z,iron)
        k:tri(0,15,-z,0,15,z,x,10.93,z,asphalt)
        k:tri(0,15,-z,x,10.93,z,x,10.93,-z,asphalt)
        k:box(s*28.99,7.36,0,0.22,2.1,34,glass)
        k:box(0,10.61,s*19.12,58.4,0.33,0.42,ochre)
        k:box(s*11.7,4.76,19.14,23.32,9.52,0.27,M.iron+0x565c59)
        k:box(s*11.7,6.42,19.31,23.25,1.34,0.113,glass)
        k:box(s*23.56,4.89,19.21,0.44,9.78,0.53,iron)
        if k.detail < 2 then
            for i=-5,5 do
                k:box(s*29.11,5.39,i*3.48,0.27,10.78,0.21,iron)
                k:rod(0,15.03,i*3.48,x,10.96,i*3.48,0.085,zinc)
            end
        end
    end
    if k.detail == 3 then return end
    k:box(0,9.79,19.35,48.87,0.47,0.89,iron)
    k:box(-26.1,1.47,19.09,1.77,2.89,0.24,iron)
    for i=-10,10 do k:box(i*2.33,4.81,19.38,0.113,9.51,0.19,zinc) end
    for i=-2,2 do
        k:box(10*i,10.05,19.76,2.12,0.26,0.7,iron)
        k:box(10*i,9.91,19.76,1.88,0.062,0.49,0x18ffdda4)
    end
    if k.detail > 0 then return end
    for i=-50,50 do
        k:box(i*0.46,2.92,19.289,0.068,5.68,0.057,iron)
        k:box(i*0.46,8.34,19.289,0.068,2.42,0.057,iron)
    end
end

local function office(k)
    k:box(0,3.54,0,22,7.18,30,M.exterior(M.brick)+0x714836)
    k:box(0,7.21,0,22.62,0.46,30.53,asphalt)
    k:box(0,2.23,15.05,7.2,4.48,0.28,iron)
    k:box(0,5.73,15.1,20.2,1.36,0.23,glass)
    for s=-1,1,2 do
        k:box(s*11,5.73,0,0.26,1.36,27.5,glass)
        k:box(s*7,2.26,15,4.3,1.76,0.26,glass)
        k:box(s*4.8,8.33,1,5.4,2.01,7.5,zinc)
        k:post(s*4.8,9.28,1,1.77,0.51,iron)
    end
    works(k,22,30,7.44,9,{{x=0,z=1,w=16,d=8.5}})
    if k.detail > 1 then return end
    for i=-6,6 do k:box(i*1.59,5.73,15.21,0.103,1.47,0.19,iron) end
    for i=-8,8 do k:box(0,2.23+i*0.252,15.23,7.21,0.028,0.096,zinc) end
end

-- Cant the glass out over a narrow service gallery around the control room.
local function tower(k)
    k:post(0,0,0,towerRadius,2.44,stone,4.22,10)
    k:post(0,2,0,3.51,14,stone,2.82,10)
    k:post(0,15.5,0,2.9,3.51,iron,5.42,10)
    k:post(0,18.86,0,6.04,0.38,zinc,6.04,10)
    k:post(0,19.18,0,4.61,1.14,iron,4.61,10)
    k:post(0,20.27,0,4.61,3.21,glass,5.53,10)
    k:post(0,23.42,0,5.92,0.62,iron,5.82,10)
    k:post(0,24,0,5.84,0.18,ochre,5.83,10)
    k:post(0,24.15,0,5.79,0.92,asphalt,2.6,10)
    k:post(0,25.05,0,0.21,5.32,iron,0.088)
    k:post(0,30.31,0,0.161,0.37,0x18ff4331)
    if k.detail==3 then return end
    for i=1,10 do
        local p=k:at(0,0,0,i*36)
        p:rod(0,20.13,4.59,0,23.53,5.57,0.103,iron)
        p:post(0,19.22,5.93,0.053,1.17,iron)
        p:box(0,9,3.13,0.24,14.4,0.33,iron)
    end
    k:loop(0,20.38,0,5.93,5.93,0.052,iron,false,10)
    k:box(0,1.33,4.43,1.54,2.68,0.36,iron)
    k:rod(-1.9,27.6,0,1.9,27.6,0,0.11,zinc)
    k:post(-2.87,24.2,0,0.073,3.67,zinc)
end

local function flood(k)
    k:post(0,0,0,0.55,0.91,stone,0.42)
    k:post(0,0.84,0,0.213,13.43,iron,0.109)
    k:box(0,14.2,0,3.06,0.26,0.31,iron)
    for i=-1,1 do
        k:box(i,14.16,0,0.84,0.67,0.61,iron)
        k:box(i,14.02,0.294,0.71,0.42,0.086,0x18ffdaa3)
    end
end

local function sock(k)
    k:post(0,0,0,0.18,0.79,stone)
    k:post(0,0.74,0,0.068,5.92,iron)
    for i=0,4 do
        k:tube(i*0.64,6.6-i*0.16,0,(i+1)*0.64,6.44-i*0.16,0,0.44-i*0.055,
            0.385-i*0.055,10,i%2==0 and 0xd3542d or 0xcac8b9)
    end
end

return function(site)
    site.part(hangar,-47,13085,0)
    site.solid(-47,13085,58,38,12)
    site.part(office,3,13089,0)
    site.solid(3,13089,22,30,7.45)
    site.part(tower,24,13085,0)
    -- Each strip joins two opposite faces of the ten-sided tower base.
    local half = math.pi/10
    for angle=18,162,36 do
        site.solid(24,13085,2*towerRadius*math.sin(half),2*towerRadius*math.cos(half),19,0,angle)
    end
    site.solid(24,13089.43,1.54,0.36,2.67)
    site.part(sock,-157,13212,-12)
    site.solid(-157,13212,0.37,0.37,6.69)
    for _,x in ipairs({-97,37,134,189}) do
        site.part(flood,x,13107,0)
        site.solid(x,13107,1.06,1.06,14.5)
        site.light(x,13.81,13110,25,0xffdba8,1.64)
    end
    for _,x in ipairs({-67,-27}) do site.light(x,9.62,13105,14,0xffd295,1.36) end
end
