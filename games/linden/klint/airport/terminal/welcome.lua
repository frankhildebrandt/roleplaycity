local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local iron, navy = M.iron+0x414442, 0x152e39
local amber, lamp = 0xe7a542, 0x01fff2c9

-- Runoff collects along the exposed front edges of the two concrete feet.
local function runoff(k)
    local damp = M.concrete+0x535550
    Paint.spot(k,-4.49,0.028,0.32,0.46,0.22,damp,{1,0.74,0.94,1.12,0.86,0.73,1,1})
    Paint.spot(k,4.52,0.028,0.33,0.31,0.16,damp,{0.94,1.1,0.76,1,0.94,0.74,1})
end

local function board(k)
    k:bevel(0,3.18,0,11.86,2.46,0.38,iron,0.064)
    k:bevel(0,3.18,0.2,11.64,2.28,0.09,navy,0.028)
    k:box(0,2.12,0.25,11.64,0.13,0.03,amber)
    k:box(-3.71,3.23,0.25,0.041,1.63,0.03,amber)
    Paint.face(k,-4.7,3.23,0.27,1.08,0.21,amber)
    for s=-1,1,2 do
        Paint.face(k,-5.01,3.23+s*0.24,0.27,0.86,0.21,amber,s*45)
        k:bevel(s*4.38,1.12,0,0.23,2.24,0.25,iron,0.026)
        k:bevel(s*4.38,0.29,0,0.68,0.58,0.78,M.concrete+0x858073,0.047)
    end
    if k.detail > 1 then return end
    if k.detail==0 then runoff(k) end
    for i=-1,1 do
        local x = i*4.08
        k:box(x,4.52,0.44,0.11,0.11,1.15,iron)
        k:bevel(x,4.49,0.97,1.61,0.16,0.32,iron,0.028)
        k:box(x,4.4,0.97,1.46,0.04,0.23,lamp)
    end
end

return function(site)
    site.part(board,102,51,0)
    site.sign("Welcome to Klint",103,3.23,51.29,0,1.01,0xffedc4)
    for s=-1,1,2 do site.solid(102+s*4.38,51,0.68,0.78,2.24) end
    site.solid(102,51,11.86,0.49,2.46,1.95)
    for i=-1,1 do site.light(102+i*4.08,4.24,52.07,5.6,0xffe6bc,1.6) end
    for _,x in ipairs({80,88}) do site.light(x,3.72,51.4,8.6,0xffdba8,1.46) end
end
