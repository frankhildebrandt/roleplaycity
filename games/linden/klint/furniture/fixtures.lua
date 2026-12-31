local M = require("games.linden.scenery.materials")
local Planting = require("games.linden.klint.planting")
local Paint = require("games.linden.scenery.traces.paint")
local Rust = require("games.linden.scenery.traces.models.patina")
local Trash = require("games.linden.scenery.traces.models.wrappers")
local Bulk = require("games.linden.scenery.traces.models.bulk")
local Garage = require("games.linden.scenery.traces.models.garage")
local Yard = require("games.linden.scenery.traces.models.yard")
local iron, red = M.iron+0x353837, M.iron+0x9c3928
local green, brass = M.iron+0x36554c, 0x9f7d42
local slate = M.iron+0x394857

local function hydrant(k)
    k:post(0,0,0, 0.205,0.12,iron)
    k:post(0,0.11,0, 0.144,0.69,red)
    k:post(0,0.77,0, 0.185,0.16,red,0.085)
    k:rod(-0.291,0.54,0, 0.291,0.54,0, 0.087,red,7)
    if k.detail > 0 then return end
    k:post(0,0.925,0, 0.048,0.072,brass,0.048,5)
    k:post(0,0.73,0, 0.179,0.037,iron)
    k:rod(0,0.46,0, 0,0.46,0.21, 0.111,iron,9)
    for s = -1, 1, 2 do
        k:rod(s*0.26,0.54,0, s*0.31,0.54,0, 0.101,brass,6)
        k:cord(0.01,iron,{s*0.275,0.51,0, s*0.185,0.26,0.15, 0,0.43,0.2})
    end
end

local function mailbox(k)
    for side = -1, 1, 2 do k:box(side*0.28,0.24,0,0.088,0.48,0.44,iron) end
    k:bevel(0,0.795,0, 0.69,0.83,0.54,slate,0.029,nil,true)
    k:rod(-0.343,1.19,0, 0.343,1.19,0, 0.269,slate,12)
    k:box(0,1.16,0.275, 0.56,0.089,0.045,0x151f28)
    if k.detail ~= 0 then return end
    k:bevel(0,1.235,0.304, 0.584,0.046,0.103,iron,0.011)
    Paint.face(k,0,0.862,0.272, 0.356,0.178,0xc0b89f)
    for i = 1, 3 do Paint.face(k,0,0.93-0.034*i,0.274,0.26,0.012,iron) end
    Rust.rostnaht(k:at(-0.269,0.38,0.27))
end

local function dumpster(k, item)
    local color = item.seed%3 == 0 and M.iron+0x754130 or green
    k:bevel(0,0.68,0, 2.26,1.09,1.12,color,0.043,nil,true)
    k:bevel(0,1.24,0, 2.38,0.12,1.21,iron,0.025)
    for side = -1, 1, 2 do
        k:bevel(side*0.58,1.34,0, 1.12,0.094,1.17,0x2d302e,0.021)
        for t = -1, 1, 2 do
            k:rod(side*0.94,0.108,t*0.42, side*1.03,0.108,t*0.42,0.106,iron,6)
        end
    end
    if k.detail == 2 then return end
    for i = -2, 2 do k:box(i*0.506,0.71,0.56, 0.084,0.94,0.062,color) end
    if k.detail ~= 0 then return end
    Rust.rostfahne(k:at(-0.68,0.514,0.56))
    Rust.kleberand(k:at(0.69,0.686,0.56))
    for i = -5, 5 do k:box(i*0.203,1.394,0,0.07,0.022,1.06,iron) end
    Trash.schmutzbeutel(k:at(0.37,1.406,-0.23))
    Trash.faltkarton(k:at(-0.61,1.406,0.12,12))
end

local function scrap(k, item)
    if k.detail > 0 then
        k:box(-0.7,0.82,-0.29,1.29,1.64,0.26,0x877967)
        k:box(0.25,0.49,-0.13,0.88,0.98,0.61,green)
        k:box(-0.53,0.38,0.28,0.7,0.76,0.57,0xafa591)
        return
    end
    Bulk.matratze(k:at(-0.99,0,-0.43,4))
    Bulk.schranktuer(k:at(-0.194,0,-0.53,-3))
    Yard.hoftonne(k:at(0.52,0,-0.23,11))
    Bulk.waschmaschine(k:at(-0.71,0,0.11,item.seed%25))
    Garage.altreifen(k:at(1.23,0,0.22))
    Garage.felge(k:at(1.2,0.188,0.21))
    Bulk.roehrenfernseher(k:at(-0.03,0,0.44,-17))
    Trash.schmutzbeutel(k:at(0.62,0,0.42))
    Trash.folienrest(k:at(-1.27,0.01,0.46))
end

local function fence(k)
    local rust = M.iron+0x6a4834
    k:bevel(0,0.136,0, 4.3,0.27,0.29,M.concrete+0x686460,0.026)
    for i = -1, 1 do k:box(i*2.08,0.88,0,0.128,1.76,0.136,rust) end
    for i = 0, 1 do k:box(0,0.39+i*1.12,0,4.24,0.081,0.112,iron) end
    if k.detail == 2 then return end
    for i = -11, 11 do
        if i ~= -4 and i ~= -5 then
            k:box(i*0.177,0.95,0,0.042,1.38,0.042,i%4==0 and rust or iron)
        end
    end
end

return {
    trough = {2.46,0.78,0.94,brittle=160,draw=Planting.trough},
    hydrant = {0.62,0.45,0.99,brittle=120,draw=hydrant},
    mailbox = {0.69,0.66,1.46,brittle=90,draw=mailbox},
    dumpster = {2.38,1.21,1.4,draw=dumpster},
    scrap = {3.23,1.59,1.8,draw=scrap},
    fence = {4.3,0.29,1.76,brittle=50,draw=fence},
}
