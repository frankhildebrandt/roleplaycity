local F = require("games.linden.klint.airport.terminal.fixtures")
local M = require("games.linden.scenery.materials")
local recess = require("games.linden.klint.airport.terminal.finishes").recess
local iron,zinc = M.iron+0x303738,M.iron+0x737973
local linen,ceramic = 0x87908a,0xb7b9ac

local function files(k)
    if k.detail > 1 then return end
    for i = -2,2 do
        local x = i*0.78
        k:box(x,1,0,0.758,2,0.71,zinc)
        if k.detail == 0 then
            for j = 0,3 do
                local y = 0.294+j*0.47
                k:box(x,y,0.367,0.69,0.433,0.035,0x69716c)
                k:box(x,y,0.421,0.21,0.042,0.06,iron)
                k:box(x,y+0.12,0.387,0.19,0.068,0.014,0xd1c3a9)
            end
        end
    end
end

local function bed(k)
    if k.detail > 1 then return end
    k:box(0,0.19,0,2.29,0.38,0.97,iron)
    k:box(0,0.46,0,2.22,0.17,0.94,linen)
    k:box(0.82,0.59,0,0.47,0.128,0.63,ceramic)
    k:box(-0.49,0.56,0,1.21,0.065,0.958,0x5d685e)
    for i = 1,3 do k:box(-0.23+i*0.078,0.596,0,0.041,0.014,0.941,ceramic) end
end

local function basin(k)
    if k.detail > 1 then return end
    k:box(0,0.42,0,0.71,0.83,0.74,zinc)
    k:box(0,0.9,0,0.76,0.16,0.81,ceramic)
    k:post(0,0.979,0,0.268,0.008,iron,nil,10)
    k:post(0.27,0.98,0,0.027,0.201,zinc)
    k:rod(0.27,1.18,0,0.09,1.18,0,0.027,zinc)
    k:post(0,0,0.75,0.23,0.41,zinc,0.31,9)
    k:post(0,0.41,0.75,0.32,0.064,ceramic,nil,9)
    k:post(0,0.474,0.75,0.224,0.014,iron,nil,9)
end

local function bars(k,w)
    if k.detail > 1 then return end
    k:box(0,4.76,0,w,3.28,0.26,M.concrete+0x77776d)
    k:box(0,0.14,0,w,0.28,0.24,iron)
    k:box(0,3.1,0,w,0.13,0.22,iron)
    k:box(0,1.17,0,w,0.093,0.08,iron)
    local n = math.ceil(w/0.165)
    for i = 1,n do k:box((i-0.5)*w/n-w/2,1.65,0,0.056,2.98,0.058,iron) end
end

local function holding(site)
    F.sign(site,"HOLDING",99.64,3.52,22,-90,3.63)
    require("games.linden.klint.airport.terminal.custody")(site)
    for i = 0,4 do
        local z = 20+i*6
        for side = -1,1,2 do
            local w = side == 1 and i == 4 and 3.34 or 2.34
            local at = z+side*(0.66+w/2)
            site.part(bars,111,at+side*recess/2,90,w-recess)
            site.solid(111,at,0.22,w,6.4)
        end
        site.part(bed,116.8,z-2.27,0)
        site.solid(116.8,z-2.27,2.29,0.97,0.651)
        site.seat(116.45,z-2.27,180)
        site.part(basin,119.23,z+1.23,0)
        site.solid(119.23,z+1.61,0.76,1.56,1.2)
    end
    F.sign(site,"INTAKE",105.05,3.38,26.29,90,3.5)
    F.sign(site,"PROPERTY",101.14,3.22,34.29,90,3.9)
    F.sign(site,"INTERROGATION",107.82,3.38,17.4,0,3.82)
    for _, z in ipairs({22,34,44}) do F.lamp(site,105,z) end
end

local function offices(site)
    for i,z in ipairs({21.5,30.5,41.5}) do
        if i==3 then F.sign(site,"GROUP PROCESSING",61,3.48,34.69,180,5.7)
        else F.sign(site,"INTERVIEW 0"..i,57.26,3.12,i==1 and site.interview1 or z,90,3.67) end
        site.part(files,48.73,z,90)
        site.solid(48.73,z,0.71,3.89,2.04)
        for _, x in ipairs({53,63}) do F.lamp(site,x,z) end
        if i == 3 then
            for _, x in ipairs({54,64.41}) do
                F.desk(site,x,z-3.3,3.93)
                for j = 0,2 do F.seats(site,x,z+j*1.91,0,6) end
            end
        else
            F.desk(site,52.5,z-0.72,3.12)
            F.seats(site,52.5,z+0.96,0,2)
            F.seats(site,52.5,z+3.13,0,3)
        end
    end
end

return function(site)
    holding(site)
    offices(site)
end
