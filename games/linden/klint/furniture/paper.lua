local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Patina = require("games.linden.scenery.traces.models.patina")
local iron, zinc = M.iron+0x353934, M.iron+0x85857b
local ink, stock = 0x383836, 0xddd2b6
local cases = M.palette(M.iron,{0x732f32,0xc08630,0x354752,0x31564f})

-- Folded front pages, with the photo alternating between columns across editions.
local function edition(k,n)
    Paint.face(k,0,0,0,0.42,0.5,stock)
    Paint.face(k,0,0.181,0.004,0.38,0.067,ink)
    Paint.face(k,0,0.108,0.004,0.39,0.025,cases[n])
    local side = n%2==0 and 1 or -1
    Paint.face(k,side*0.082,-0.009,0.004,0.218,0.137,0x706f65)
    if k.detail > 0 then return end
    Paint.face(k,side*0.112,-0.027,0.007,0.082,0.094,ink)
    Paint.face(k,0,-0.115,0.004,0.393,0.017,ink)
    for i = 0,4 do Paint.face(k,-side*0.115,0.045-i*0.031,0.004,0.147,0.012,ink) end
    for i = -1,1 do
        for j = 0,2 do Paint.face(k,i*0.13,-0.154-j*0.029,0.004,0.113,0.012,ink) end
    end
end

local function dispenser(k,n)
    local color = cases[n]
    k:bevel(0,0.062,0,0.62,0.124,0.55,iron,0.016)
    k:bevel(0,0.37,0,0.296,0.6,0.35,color,0.018)
    k:bevel(0,1.04,0,0.697,0.877,0.53,color,0.026,nil,true)
    k:bevel(0,1.5,0,0.726,0.069,0.611,iron,0.014)
    k:box(-0.049,1.08,0.273,0.547,0.686,0.08,M.glass+0x303a39)
    edition(k:at(-0.049,1.12,0.316),n)
    if k.detail > 0 then return end
    k:box(0.285,1.26,0.282,0.092,0.23,0.046,zinc)
    Paint.face(k,0.285,1.311,0.307,0.013,0.088,ink)
    k:box(0.283,1.035,0.323,0.104,0.053,0.116,iron)
    for i = 1,4 do k:box(-0.05,0.757+i*0.021,0.318,0.44,0.015,0.024,stock) end
    Patina.inventarmarke(k:at(-0.04,0.657,0.267))
end

local function news(k,item)
    for i = -1,1 do
        dispenser(k:at(i*0.758,0,0),(item.seed+i)%4+1)
    end
    if k.detail > 0 then return end
    local bundle = k:at(0.58,1.535,0,item.seed%17-8)
    for i = 1,6 do
        bundle:box(0,i*0.023,0,0.53,0.021,0.381,i%2==0 and stock or 0xaeaa9a)
    end
    Paint.sheet(bundle,0,0.15,0,0.041,0.383,0x7d5c3a)
    Paint.sheet(bundle,0,0.15,-0.128,0.48,0.062,ink)
    for s = -1,1,2 do bundle:box(0,0.075,s*0.191,0.041,0.149,0.01,0x7d5c3a) end
end

local function bills(k)
    Paint.face(k,0.03,1.31,0,0.91,1.48,M.wear+0x9b7d59)
    Paint.face(k,-0.08,1.52,0.006,0.85,1.13,M.wear+0x4e3431,-5)
    Paint.face(k,0.015,1.86,0.009,0.56,0.098,stock,-5)
    k:tri(-0.46,0.43,0.012,0.46,0.39,0.012,0.35,1.48,0.012,stock)
    k:tri(-0.46,0.43,0.012,0.35,1.48,0.012,-0.25,1.04,0.012,stock)
    Paint.face(k,-0.018,0.68,0.017,0.54,0.15,0x3f5154,4)
    if k.detail ~= 0 then return end
    for i = -3,3 do
        Paint.face(k,i*0.108,1.23+i*0.075,0.018,0.09,0.19+i%3*0.042,stock,i*9)
    end
    Patina.kleberand(k:at(0.38,0.98,0.018))
    Patina.rostnaht(k:at(-0.527,0.08,0.012))
end

local function phone(k)
    k:bevel(0,0.082,0,1.24,0.164,1,iron,0.029)
    k:box(0,1.26,-0.431,1.18,2.38,0.109,zinc)
    k:bevel(0,2.45,0,1.31,0.29,1.08,M.iron+0x425760,0.033,nil,true)
    k:box(0,2.31,0.404,1.085,0.08,0.179,0xbdb6a4)
    for s = -1,1,2 do
        k:box(s*0.563,1.24,0.019,0.08,2.32,0.879,iron)
        k:box(s*0.558,1.49,0.012,0.103,1.456,0.71,M.glass+0x445354)
    end
    bills(k:at(0,0,-0.489,180))
    k:bevel(0,1.43,-0.211,0.61,0.978,0.37,iron,0.021,nil,true)
    k:box(0.094,1.49,-0.009,0.344,0.69,0.073,zinc)
    k:box(0,0.884,-0.069,1.08,0.079,0.656,zinc)
    if k.detail > 1 then return end
    k:box(0.096,1.739,0.031,0.247,0.077,0.042,ink)
    k:cord(0.039,0x171817,{-0.18,1.68,0.12,-0.23,1.597,0.17,-0.23,1.289,0.17,-0.18,1.197,0.12})
    for _,y in ipairs({1.19,1.69}) do k:rod(-0.179,y,0.019,-0.179,y,0.139,0.085,0x171817,7) end
    k:cord(0.015,ink,{-0.18,1.17,0.134,-0.19,0.973,0.22,-0.37,0.94,0.16,-0.27,1.12,0.004})
    if k.detail > 0 then return end
    for i = -1,1 do
        for j = 0,3 do k:box(0.096+i*0.066,1.551-j*0.065,0.042,0.047,0.034,0.036,ink) end
    end
    Patina.abplatzung(k:at(0.02,0.24,-0.371))
end

return {
    news = {2.28,0.81,1.69,brittle=80,draw=news},
    phone = {1.31,1.08,2.6,brittle=110,draw=phone},
}
