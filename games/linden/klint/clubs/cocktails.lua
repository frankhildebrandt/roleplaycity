local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local rim,crystal = M.lacquer+0xe2c993,M.lacquer+0xbfcfcb
local nickel,trim = M.lacquer+0x9a9f9e,M.iron+0xb7955c

-- A flared foot and a stem carry a shallow coupe. The rolled edge catches the light above the drink.
local function coupe(k,drink)
    k:post(0,0,0,0.043,0.006,crystal,0.049,16)
    k:post(0,0.006,0,0.049,0.009,crystal,0.008,16)
    k:post(0,0.015,0,0.008,0.089,crystal,0.006,10)
    k:post(0,0.104,0,0.006,0.013,crystal,0.024,14)
    k:post(0,0.117,0,0.024,0.022,crystal,0.058,16)
    k:post(0,0.139,0,0.058,0.024,crystal,0.069,16)
    k:post(0,0.163,0,0.069,0.009,rim,0.068,16)
    k:post(0,0.172,0,0.064,0.001,M.lacquer+drink,nil,16)
    k:rod(-0.034,0.17,-0.061,0.069,0.188,0.06,0.0016,trim,6)
    k:oval(0.041,0.182,0.029,0.014,0.013,0.014,10,M.lacquer+0x8d1d2b)
end

-- The cap fits over the strainer. A ring from the previous round is still drying on the counter.
return function(k)
    for i=-1,1 do
        coupe(k:at(i*1.38,0,0.18,i*29),i==0 and 0xcd6441 or 0xcf903c)
    end
    local x,z = 0.69,-0.14
    k:post(x,0,z,0.043,0.008,trim,0.048,16)
    k:post(x,0.008,z,0.048,0.182,nickel,0.067,16)
    k:post(x,0.19,z,0.069,0.013,trim,nil,16)
    k:post(x,0.203,z,0.069,0.024,nickel,0.061,16)
    k:post(x,0.227,z,0.061,0.024,nickel,0.031,16)
    k:post(x,0.251,z,0.035,0.032,trim,nil,14)
    k:post(x,0.283,z,0.035,0.007,nickel,0.029,14)
    for i=0,10 do
        local a = i*math.pi/7
        Paint.sheet(k,-0.98+0.048*math.cos(a),0.002,0.19+0.048*math.sin(a),
            0.022,0.003,M.lacquer+0x584638,90-math.deg(a))
    end
end
