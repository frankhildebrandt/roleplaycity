local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Posters = require("games.linden.scenery.traces.models.posters")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local Wagon = require("games.linden.places.docks.wagon")
local Props = require("games.linden.scenery.corners.props")
local Station = {distance = 14}
local iron, red, wall = M.iron+0x394845, M.iron+0x983e32, M.brick+0x94503b

function Station.build(site)
    Wagon.build(site)
    site:box(0,2.52,-1.69, 14.23,5.04,0.33,wall)
    site:box(-6.97,2.04,1.52, 0.34,4.08,6.12,wall)
    for i = -5, 5 do
        if i ~= -3 and i ~= 2 and i ~= 3 then
            site:box(i*1.34,4.29,3, 1.333,0.138,9.03,i%3 == 2 and 0x684338 or iron)
        end
    end
    site:box(0,3.85,7.44, 13.86,0.44,0.24,iron)
    site:box(0,4.41,7.59, 8.67,1.13,0.147,0x345254)
    site:box(9.03,4.11,9.9, 0.48,8.22,0.48,iron)
    for s = -1, 1, 2 do
        site:box(s*6.65,1.91,7.42, 0.26,3.82,0.26,iron)
        site:box(s*26.44,0.63,-6, 1.61,1.26,2.22)
    end
    site:bench(-4.42,0,0.45)
    site:box(4.76,0.56,2.05, 2.36,1.12,0.73)
    site:label("NACHLAUF",0,4.44,7.703, 0.91,C.cream)
    site:label("STÜCKGUT   04",-3.22,2.66,-1.403, 0.406,C.cream)
    site:light(-3.55,3.12,1.01, 6.72,0xffbe7f,1.04)
    site:light(9.03,6.59,10.39, 5.18,0xed6039,0.81,true)
end

-- Grass has reclaimed the outer sleepers, away from the loading ramp and waiting area.
local function weeds(k, x, z)
    for i = -2, 2 do
        local h = 0.26+0.12*((i+x)%3)
        local u, v = x+i*0.076,z+i*0.044
        local color = i%2 == 0 and C.moss or 0x91824a
        k:tri(u,0.032,v, u+0.119,0.032,v, u+0.108*i,h,v+0.063,color)
        k:tri(u,0.032,v, u-0.085,0.032,v, u+0.096*i,h*0.84,v-0.088,color)
    end
end

local function track(k)
    for s = -1, 1, 2 do
        k:box(0,0.08,s*0.72, 54,0.091,0.088,C.rust)
        k:box(s*26.44,1.09,0, 0.32,0.388,2.24,red)
        if k.detail < 2 then
            k:box(0,0.132,s*0.72, 54,0.022,0.105,C.iron)
            for _, v in ipairs({-0.72,0.72}) do
                k:rod(s*25.55,0.05,v, s*26.44,1.16,v, 0.123,C.rust)
                k:box(s*26.44,0.51,v, 0.214,0.93,0.227,C.coal)
            end
        end
    end
    Paint.sheet(k,0,0.014,0, 55.65,4.06,M.gravel+0x645d4e)
    for i = -27, 27, k.detail < 2 and 1 or 2 do
        if i < -2 or i > 10 then k:box(i,0.035,0, 0.23,0.058,2.65,C.oak) end
        if k.detail == 0 and math.abs(i) > 13 and i%3 ~= 0 then weeds(k,i+0.48,(i*1.77)%3.6-1.8) end
    end
end

-- The cracked station clock stopped just before the last departure.
local function dial(k)
    k:rod(0,0,0, 0,0,0.176, 0.638,iron,14)
    k:rod(0,0,0.176, 0,0,0.195, 0.558,C.paper,14)
    for i = 1, 12 do
        local a = i*math.pi/6
        Paint.face(k,0.451*math.sin(a),0.451*math.cos(a),0.203, 0.049,0.136,C.coal,-30*i)
    end
    k:rod(0,0,0.218, -0.194,0.347,0.218, 0.032,C.coal)
    k:rod(0,0,0.225, 0.248,0.047,0.225, 0.047,C.coal)
    k:cord(0.012,iron,{-0.4,-0.36,0.208, -0.31,-0.124,0.208, -0.179,-0.17,0.208, -0.088,0.066,0.208})
end

local function semaphore(k)
    k:rod(0,7.38,0, 3.66,7.38,0, 0.189,red)
    k:rod(3.66,7.38,-0.133, 3.66,7.38,0.132, 0.374,C.red,9)
    k:box(0,6.54,0.295, 0.697,1.21,0.149,C.coal)
    if k.detail > 2 then return end
    k:box(1.57,7.38,0.185, 2.96,0.174,0.051,C.cream)
    k:rod(0,6.59,0.376, 0,6.59,0.481, 0.217,0x18ff5431,9)
    for j = 0, 4 do k:box(0,1.52+j*0.988,0.23, 0.352,0.52,0.057,C.cream) end
    if k.detail == 0 then
        for i = 1, 15 do k:box(0,0.48*i,-0.31, 0.568,0.044,0.14,C.iron) end
        for s = -1, 1, 2 do k:box(s*0.281,3.76,-0.35, 0.046,7.5,0.084,C.coal) end
    end
end

-- Holes above the loading bay expose the trusses. The freight door itself has been boarded up.
local function canopy(k)
    if k.detail > 2 then return end
    for i = -3, 3 do
        k:box(i*2.23,4.125,3, 0.144,0.161,9.15,C.rust)
        k:rod(i*2.23,3.67,-1.52, i*2.23,4.07,0.86, 0.072,iron)
    end
    k:box(2.07,1.876,-1.462, 4.22,3.752,0.153,C.oak)
    for i = -1, 1 do Paint.face(k,2.07,1.83+i*0.79,-1.363, 4.29,0.25,C.wood,15*i+3) end
    k:box(-3.22,2.66,-1.492, 4.32,0.68,0.094,iron)
    k:rod(-3.55,4.12,1.01, -3.55,3.21,1.01, 0.036,iron)
    k:post(-3.55,3.17,1.01, 0.389,0.204,C.rust,0.087)
    k:post(-3.55,3.075,1.01, 0.132,0.114,0x18ffe7ac)
    if k.detail < 2 then dial(k:at(5.61,2.86,-1.52)) end
    if k.detail > 0 then return k:box(4.76,0.56,2.05, 2.36,1.12,0.73,C.wood) end
    Props.stains(k,0,3.8,7.592,12.76,25,0x623525)
    Props.spill(k,3.62,3.13,1.551,0.692,0x685d4b)
    Posters.fahrplanrest(k:at(-2.51,1.46,-1.49))
    Posters.abrisszettel(k:at(-3.37,1.58,-1.49,3))
    Posters.klebezettel(k:at(-4.26,1.74,-1.49,-4))
    for s = -1, 1, 2 do
        local pile = k:at(4.76+s*0.6,0.031,2.05)
        Cargo.holzpalette(pile)
        Cargo.frachtplombe(pile:at(0,0.152,0))
        Cargo.bruchkiste(pile:at(0,0.72,0,8*s))
    end
end

function Station.draw(k)
    canopy(k)
    Wagon.draw(k:at(4,0,-6))
    semaphore(k:at(9.03,0,9.9))
    if k.detail > 2 then
        Paint.sheet(k,0,0.036,-6, 54,2.77,C.iron)
        return
    end
    track(k:at(0,0,-6))
    Paint.sheet(k,0,0.026,3, 14.21,9.5,M.concrete+0x938a76)
    Paint.sheet(k,0,0.042,6.94, 13.36,0.12,C.ochre)
end

return Station
