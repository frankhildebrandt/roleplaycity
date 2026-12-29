local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Tools = require("games.linden.scenery.traces.models.tools")
local Rigging = require("games.linden.scenery.traces.models.rigging")
local Frame = require("games.linden.scenery.coast.frame")
local Posters = require("games.linden.scenery.traces.models.posters")
local Hull = require("games.linden.places.docks.hull")
local Yard = {distance = 22}
local steel, yellow, salt = M.iron+0x364f54, M.iron+0xd19038, M.concrete+0x8c8a7b

function Yard.build(site)
    Hull.build(site)
    for s = -1, 1, 2 do
        site:box(s*7,-0.5,-1, 2.08,2.1,31.9,salt)
        site:box(s*8.74,5.47,5.7, 0.94,10.94,0.94,yellow)
        site:box(s*8.74,0.48,5.7, 1.37,0.96,5.82,steel,2)
        site:light(s*7.72,6.16,6.06, 12.5,0xffcb89,1.58,true)
    end
    site:box(0,-0.28,-17, 12,2.58,2,steel,2)
    site:box(0,10.91,5.7, 21.68,1.74,1.02,yellow)
    site:box(6.72,9.12,5.7, 2.66,1.91,2.33,steel)
    site:box(-4.22,7.44,5.7, 0.81,5.26,0.74)
    site:box(-11.72,1.63,-8.32, 6.58,3.26,0.18,M.brick+0xa46548)
    site:box(-14.97,1.63,-5.27, 0.18,3.26,5.91,M.brick+0xa46548)
    site:box(-8.57,1.63,-2.36, 0.24,3.26,0.24,steel)
    site:box(-11.72,3.4,-5.27, 7.29,0.28,6.98,steel)
    site:box(-13.23,0.48,-6.46, 2.77,0.96,1.17)
    site:bench(-10.22,0,-7.41)
    site:bench(11.65,0,9.3,-90)
    site:label("HELLING & SOHN",0,10.92,6.33, 1.04,C.cream)
    site:label("DOCK 2",0,0.44,-15.932, 0.58,C.cream)
    site:label("SPANT 8",0,2.35,-12.584, 0.39,C.cream,180)
    site:light(-11.72,2.81,-5.03, 6.4,0xffbe78,1.26)
    site:light(5.36,0.35,-8, 7.2,0xffd69a,1.36,true)
end

-- The old rail-mounted gantry still holds its empty hook above the starboard passage.
local function crane(k)
    k:box(0,10.91,6.24, 11.6,1.44,0.11,steel)
    k:box(0,11.86,5.7, 21.84,0.187,1.38,steel)
    k:box(6.7,9.37,6.84, 2.39,1.16,0.18,M.glass+0x668683)
    k:box(-4.22,9.72,5.7, 2.46,0.68,1.28,C.rust)
    if k.detail > 2 then return end
    for side = -1, 1, 2 do
        local x = side*8.74
        k:rod(x,7.78,5.7, x*0.68,10.37,5.7, 0.216,yellow)
        k:box(x,0.06,-1, 0.173,0.12,32.51,C.iron)
        k:box(side*7.72,6.48,6.06, 1.57,0.52,0.59,steel)
        k:box(side*7.72,6.207,6.06, 1.41,0.063,0.47,0x18ffd594)
        k:rod(-4.22+side*0.57,9.63,5.7, -4.22+side*0.23,5.47,5.7, 0.036,C.coal)
        for t = -1, 1, 2 do k:rod(x,6.57,5.7, x,0.7,5.7+t*2.35, 0.205,yellow) end
    end
    k:box(-4.22,5.47,5.7, 0.84,0.65,0.52,yellow)
    k:cord(0.102,steel,{-4.22,5.18,5.7, -4.22,4.87,5.7, -4.01,4.68,5.7, -3.76,4.72,5.7, -3.66,4.96,5.7})
    if k.detail > 0 then return end
    for i = -10, 10 do k:box(i,12.39,5.11, 0.046,0.99,0.046,steel) end
    k:box(0,12.86,5.11, 20.02,0.052,0.052,steel)
    for i = -2, 2 do
        Paint.face(k,-4.22+i*0.146,5.47,5.973, 0.077,0.56,C.coal,22)
        k:box(6.7+i*0.55,9.37,6.957, 0.052,1.23,0.064,yellow)
    end
end

local function basin(k)
    Paint.sheet(k,0,-1.47,-4, 11.88,23.96,M.concrete+0x75796e)
    for side = -1, 1, 2 do
        k:box(side*7,0.574,-1, 2.17,0.067,31.99,steel)
        for i = -2, 2 do
            local z = 5.85*i
            k:box(side*5.96,-0.39,z, 0.165,2.18,0.47,C.iron)
            k:post(side*6.92,0.6,z, 0.185,0.47,C.coal)
            k:post(side*6.92,1.07,z, 0.257,0.096,C.iron)
            if k.detail == 0 then
                k:at(side*5.76,0.03,z,90):loop(0,0,0, 0.42,0.42,0.147,C.coal,true,9)
            end
        end
        for i = -8, 8 do Paint.sheet(k,side*6.26,0.617,i*1.83, 0.39,1.01,C.yellow,-26) end
    end
    k:box(5.73,0.35,-8, 0.54,0.49,0.67,steel)
    k:box(5.44,0.35,-8, 0.064,0.39,0.56,0x18ffdd92)
end

local function workshop(k)
    k:box(-11.72,3.21,-5.03, 3.11,0.09,0.22,0x18ffda92)
    k:box(-13.23,0.9,-6.46, 2.77,0.12,1.17,C.wood)
    for _, x in ipairs({-14.43,-12.03}) do k:box(x,0.42,-6.46, 0.132,0.84,1,steel) end
    if k.detail > 0 then return end
    k:box(-12.72,1.95,-8.178, 3.84,1.45,0.1,C.oak)
    k:box(-12.72,1.24,-7.96, 3.99,0.079,0.441,C.wood)
    Posters.regattaplakat(k:at(-11.36,1.58,-8.12))
    for i = 0, 3 do
        local x = -14.1+i*0.633
        k:rod(x,2.31,-8.1, x,2.31,-7.91, 0.042,C.iron)
        k:loop(x,2.046,-8.004, 0.185,0.302,0.051,i%2 == 0 and C.rope or C.coal,true,9)
    end
    local ring = k:at(-9.57,2.08,-8.11)
    ring.cream, ring.red = Frame.cream, Frame.red
    Frame.lifeRing(ring,0,0,0)
    Tools.rohrzange(k:at(-13.83,0.96,-6.12,15))
    Tools.hammer(k:at(-12.75,0.96,-6.8,5))
    Tools.werkzeugkasten(k:at(-14.1,0.96,-6.74,-11))
    Tools.lackdose(k:at(-12.29,0.96,-6.72))
    Tools.pinsel(k:at(-12.46,0.96,-6.21,-38))
    Rigging.tauschnecke(k:at(-13.27,0.96,-6.46))
    Rigging.klampe(k:at(6.9,0.61,8.52))
end

function Yard.draw(k)
    crane(k)
    Hull.draw(k)
    if k.detail >= 2 then
        for _, z in ipairs({-10,0,4}) do k:box(0,-1.11,z, 1.26,0.78,1,C.oak) end
    else
        basin(k)
        workshop(k)
    end
end

return Yard
