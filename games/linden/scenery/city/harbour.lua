local Prints = require("games.linden.scenery.prints")
local C = require("games.linden.scenery.traces.palette")
local Terrace = require("games.linden.scenery.city.terrace")
local Signs = require("games.linden.scenery.traces.models.posters")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local Catch = require("games.linden.scenery.traces.models.fishery")
local M = require("games.linden.scenery.materials")
local Quay = require("games.linden.scenery.coast.frame")
local Harbour = {}
local iron, bronze, copper = 0x264448, 0x4c7b76, 0xc98b52

-- Old piles and two lengths of heavy line separate the market from the beach.
function Harbour.piles(k, item)
    for i = -1, 1 do
        local x = i*2.813
        k:post(x,-0.078,0, 0.175,1.391,C.oak,0.154,7)
        if k.detail < 2 then
            k:post(x,1.27,0, 0.183,0.092,C.iron,0.185,7)
            k:post(x,1.362,0, 0.173,0.041,C.pine,0.142,7)
        end
        if i ~= 1 then
            for h = 0.63, 1.14, 0.5 do
                k:cord(0.043,C.rope,{x,h,0, x+0.725,h-0.177,0,
                    x+1.406,h-0.232,0, x+2.106,h-0.179,0, x+2.813,h,0})
            end
        end
    end
    if k.detail == 0 and item.seed%2 == 0 then
        k.cream, k.red = C.cream, C.red
        Quay.lifeRing(k,0,0.842,0.23)
    end
end

-- Stack empty trays behind the fish auction and sealed crates in the loading bays.
function Harbour.cargo(k, item)
    if k.detail > 0 then
        k:box(0,0.324,0, 1.94,0.648,0.684,C.wood)
        k:box(-0.49,0.904,0, 0.885,0.488,0.612,item.kind == "ice" and C.tin or C.oak)
        return
    end
    Cargo.frachtplombe(k:at(-0.498,0,0))
    Cargo.frachtplombe(k:at(0.498,0,0))
    if item.kind == "ice" then
        Cargo.eiskiste(k:at(-0.507,0.568,0))
        Cargo.eiskiste(k:at(-0.506,0.789,0,5))
        Catch.hummerkorb(k:at(0.471,0.568,0,-6))
    else
        Cargo.frachtplombe(k:at(-0.498,0.568,0))
        Cargo.paketrolle(k:at(0.472,0.568,0,14))
    end
end

-- A salvaged stock anchor stands on a granite plinth, with a loose chain slung over its arm.
function Harbour.anchor(k)
    k:box(0,0.069,0, 3.68,0.364,1.92,C.stone)
    k:box(0,0.513,0, 3.34,0.547,1.65,M.concrete + 0x70695e)
    k:box(0,0.826,0, 3.5,0.128,1.74,C.stone)
    k:post(0,0.859,0, 0.225,3.643,iron,0.166)
    k:rod(-1.194,3.753,0, 1.194,3.753,0, 0.117,bronze,7)
    k:loop(0,4.809,0, 0.386,0.386,0.102,iron,true,12)
    for s = -1, 1, 2 do
        k:cord(0.157,iron,{0,1.031,0, s*0.629,1.235,0, s*1.152,1.622,0, s*1.607,2.372,0})
        k:rod(s*1.19,3.753,0, s*1.308,3.753,0, 0.169,copper,7)
        k:rod(s*1.329,2.361,0, s*1.841,2.022,0, 0.09,iron)
        k:tri(s*1.329,2.361,0, s*1.841,2.022,0, s*1.863,2.872,0,bronze)
        k:tri(s*1.329,2.361,0, s*1.863,2.872,0, s*1.841,2.022,0,bronze)
    end
    if k.detail ~= 0 then return end
    for i = 0, 8 do
        local link = k:at(-0.717,3.731-i*0.311,0.208,i%2 == 0 and 0 or 90)
        link:loop(0,0,0, 0.11,0.212,0.035,copper,true,8)
    end
    for i = 0, 5 do
        k:rod(-0.045,2.194+i*0.093,0.184, 0.083,2.245+i*0.093,0.17, 0.021,C.rust)
    end
end

-- Keep the windbreak behind the seat backs. There is no sill or front post to step over.
-- The old rail stops rent their outside wall. Waterside shelters carry the life ring.
local bookings = {WERFTTOR = 4, ["KAI 2"] = 8}

function Harbour.poster(fonts, item)
    local print = bookings[item.title]
    if not print then return end
    local yaw = item.yaw
    Prints.poster(fonts, print, item.x+0.524*math.sin(yaw), item.y+1.516,
                  item.z+0.524*math.cos(yaw), 2.612, yaw)
end

function Harbour.shelter(k, item)
    Terrace.bench(k)
    for s = -1, 1, 2 do
        k:box(s*1.66,1.324,0.28, 0.146,2.861,0.182,iron)
        k:rod(s*1.664,1.919,0.267, s*1.664,2.694,-0.976, 0.047,iron)
    end
    k:box(0,1.321,0.428, 3.45,2.692,0.105,0x355d5e)
    k:box(0,2.748,-0.343, 4.051,0.204,2.339,iron)
    k:box(0,2.881,-0.343, 4.146,0.072,2.392,bronze)
    k:box(0,2.457,-0.135, 3.35,0.436,0.094,C.navy)
    if k.detail > 1 then return end
    k:box(0,2.627,-0.746, 1.652,0.058,0.118,0x18ffdda4)
    for s = -1, 1, 2 do
        k:box(0,2.454+s*0.189,-0.188, 3.317,0.024,0.023,C.ochre)
        k:box(s*1.379,0.631,0.495, 0.487,1.238,0.043,C.wood)
    end
    if bookings[item.title] then k:box(0,1.516,0.484, 2.742,1.873,0.048,iron) end
    if k.detail ~= 0 then return end
    Signs.fahrplanrest(k:at(-1.13,1.301,0.374,180))
    Signs.regattaplakat(k:at(-0.496,1.226,0.374,180))
    Signs.klebezettel(k:at(0.935,1.477,0.374,180))
    k.cream, k.red = C.cream, C.red
    if not bookings[item.title] then Quay.lifeRing(k,0,1.353,0.646) end
end

return Harbour
