local M = require("games.linden.scenery.materials")
local C = require("games.linden.scenery.traces.palette")
local P = require("games.linden.scenery.traces.paint")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Neighbours = {}
local tones = {0x903d34, 0x465954, 0xcf9938, 0x2d6872, 0xa57948}

function Neighbours.chess(k, item)
    for s = -1, 1, 2 do
        local x = s*0.882
        k:post(x,-0.063,0,0.161,0.467,C.stone,0.105,8)
        k:post(x,0.392,0,0.127,0.047,M.iron+C.iron,0.196,8)
        for i=-1,1 do
            k:bevel(x,0.461,i*0.158,0.464,0.055,0.148,0xae7849,0.009)
        end
        if k.detail==0 then
            for t=-1,1,2 do
                k:box(x+t*0.128,0.42,0,0.033,0.03,0.421,C.iron)
                for i=-1,1 do k:post(x+t*0.128,0.486,i*0.158,0.008,0.005,C.zinc) end
            end
        end
    end
    k:post(0,-0.068,0, 0.246,0.795,C.stone,0.145,8)
    k:box(0,0.753,0, 0.845,0.127,0.83,C.stone)
    if k.detail == 0 then
        Coffee.schachbrett(k:at(0,0.817,0,item.seed%2*90))
        Coffee.teeaufguss(k:at(0.28,0.817,-0.237))
    end
end

-- Neighbours exchange books in an old green weatherproof cupboard.
function Neighbours.books(k)
    k:box(0,0.15,0, 1.331,0.569,0.58,C.stone)
    k:box(0,1.279,-0.16, 1.224,1.782,0.162,C.oak)
    for s = -1, 1, 2 do k:box(s*0.611,1.27,0, 0.087,1.81,0.533,0x38625b) end
    k:box(0,2.195,0, 1.372,0.117,0.593,0x274946)
    k:box(0,2.254,0, 1.536,0.071,0.73,C.copper)
    if k.detail > 1 then return end
    for row = 1, 4 do
        local y = 0.066+row*0.383
        k:box(0,y,0, 1.192,0.055,0.514,C.wood)
        if k.detail == 0 then
            for i = 1, 14 do
                local x = (i-7.5)*0.079
                local h = 0.191 + ((i*7+row*3)%11)*0.011
                if row ~= 3 or i < 10 then
                    k:box(x,y+h/2+0.026,0.084, 0.074,h,0.231,tones[(i*3+row)%#tones+1])
                    if i%2 == 1 then P.face(k,x,y+0.185,0.204, 0.049,0.018,C.paper) end
                end
            end
        else
            k:box(0,y+0.156,0.086, 1.088,0.296,0.253,tones[row])
        end
    end
    if k.detail == 0 then Coffee.lesezeichen(k:at(0.384,1.243,0.068,12)) end
end

-- A cast iron pump over a stone trough, with a swept handle and a brass spout.
function Neighbours.pump(k)
    local metal = 0x31534a
    k:box(0,0.091,0, 2.05,0.388,0.931,C.stone)
    k:post(-0.664,0.258,0, 0.253,1.724,metal,0.135,8)
    k:post(-0.664,1.969,0, 0.212,0.161,metal,0.036,8)
    k:box(0.285,0.402,0, 1.393,0.358,0.867,C.stone)
    k:box(0.285,0.582,0, 1.148,0.026,0.708,0x03315c5d)
    k:cord(0.064,C.ochre,{-0.57,1.133,0, -0.417,1.189,0, -0.141,1.189,0, -0.061,1.092,0, -0.061,0.947,0})
    k:cord(0.034,metal,{-0.733,1.846,0, -0.977,1.654,0, -0.915,1.348,0, -1.062,0.777,0})
    if k.detail ~= 0 then return end
    k:post(-0.664,0.282,0, 0.286,0.156,C.copper,0.257,8)
    k:post(-0.664,1.823,0, 0.173,0.077,C.ochre)
    k:rod(-0.666,1.841,-0.172, -0.666,1.841,0.172, 0.065,C.copper,7)
    for s = -1, 1, 2 do
        k:box(0.286,0.604,s*0.398, 1.422,0.094,0.111,C.stone)
        k:box(0.286+s*0.65,0.604,0, 0.111,0.094,0.706,C.stone)
    end
end

return Neighbours
