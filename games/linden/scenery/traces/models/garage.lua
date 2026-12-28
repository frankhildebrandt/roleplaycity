local Parts = require("games.linden.scenery.traces.parts")
local P = require("games.linden.scenery.traces.paint")
local C = require("games.linden.scenery.traces.palette")
local M = {}

function M.altreifen(k)
    for i = 1, 12 do
        local a = i*math.pi/6
        k:box(0.247*math.sin(a),0.094,0.247*math.cos(a), 0.151,0.188,0.133,C.coal,i*30)
        k:box(0.313*math.sin(a),0.094,0.313*math.cos(a), 0.082,0.162,0.02,C.iron,i*30)
    end
end

function M.felge(k)
    k:post(0,0,0, 0.201,0.142,C.iron,0.204,12)
    k:post(0,0.142,0, 0.211,0.024,C.zinc,0.211,12)
    k:post(0,0.166,0, 0.181,0.005,C.coal,0.181,12)
    for i = 1, 5 do
        local a = i*math.pi*0.4
        k:box(0.113*math.sin(a),0.177,0.113*math.cos(a), 0.042,0.012,0.154,C.tin,i*72)
    end
    k:post(0,0.171,0, 0.063,0.037,C.zinc)
    k:post(0,0.208,0, 0.031,0.003,C.iron)
end

function M.batterie(k)
    k:box(0,0.096,0, 0.313,0.192,0.184,C.iron)
    k:box(0,0.207,0, 0.324,0.03,0.191,C.coal)
    for s = -1, 1, 2 do
        k:post(s*0.114,0.222,0.049, 0.024,0.021,s < 0 and C.red or C.blue)
        k:post(s*0.114,0.243,0.049, 0.017,0.014,C.zinc)
    end
    Parts.handle(k,0,0.22,-0.026,0.128,0.059,0.009,C.zinc)
    P.face(k,0,0.109,0.094, 0.213,0.103,C.yellow)
    P.face(k,-0.058,0.106,0.096, 0.056,0.056,C.coal,45)
end

function M.heber(k)
    k:box(0,0.024,0, 0.311,0.048,0.189,C.red)
    for s = -1, 1, 2 do
        k:rod(0,0.047,0.055*s, s*0.167,0.173,0.055*s, 0.028,C.iron,4)
        k:rod(s*0.167,0.173,0.055*s, 0,0.298,0.055*s, 0.028,C.red,4)
    end
    k:rod(-0.219,0.173,0, 0.188,0.173,0, 0.019,C.zinc)
    k:box(0,0.309,0, 0.166,0.035,0.159,C.coal)
end

function M.oelkanister(k)
    k:box(0,0.158,0, 0.271,0.316,0.136,C.ochre)
    Parts.handle(k,-0.038,0.315,0,0.141,0.076,0.018,C.ochre)
    k:post(0.092,0.316,0, 0.033,0.052,C.red)
    P.face(k,0,0.154,0.069, 0.172,0.191,C.cream)
    P.face(k,0,0.126,0.071, 0.093,0.097,C.navy,45)
    P.face(k,0,0.231,0.071, 0.169,0.025,C.coral)
end

function M.trichter(k)
    k:post(0,0,0, 0.121,0.139,C.coral,0.027)
    k:post(0,0.139,0, 0.027,0.11,C.red,0.012)
    k:post(0,0.249,0, 0.009,0.002,C.coal)
    k:box(0.129,0.014,0, 0.066,0.017,0.049,C.red)
end

function M.auffangwanne(k)
    Parts.tray(k,0,0,0, 0.684,0.109,0.424,C.iron)
    k:box(0,0.047,0, 0.64,0.052,0.381,0x423e37)
    P.spot(k,0.073,0.076,-0.043, 0.193,0.107,0x514f47,{1,0.8,1,1.14,0.9,1.2,0.65})
    for s = -1, 1, 2 do k:box(s*0.357,0.094,0, 0.062,0.021,0.207,C.zinc) end
end

function M.schmierpresse(k)
    k:rod(-0.189,0.041,0, 0.086,0.041,0, 0.041,C.red,7)
    k:rod(0.086,0.041,0, 0.124,0.041,0, 0.041,C.iron,7)
    k:cord(0.009,C.zinc,{0.124,0.041,0, 0.237,0.041,0, 0.279,0.022,0.046})
    k:rod(0.109,0.074,0, -0.126,0.139,0, 0.017,C.iron,4)
    k:rod(-0.113,0.136,0, -0.227,0.167,0, 0.021,C.coal)
end

function M.kabeltrommel(k)
    k:rod(-0.094,0.192,0, 0.094,0.192,0, 0.149,C.coal,10)
    for s = -1, 1, 2 do
        k:rod(s*0.094,0.192,0, s*0.117,0.192,0, 0.192,C.red,12)
        k:rod(s*0.117,0.192,0, s*0.13,0.192,0, 0.059,C.iron,8)
    end
    k:cord(0.013,C.coal,{0,0.058,0.064, 0,0.013,0.194, 0.187,0.013,0.231, 0.294,0.013,0.18})
    k:box(0.313,0.026,0.174, 0.069,0.052,0.047,C.ochre,24)
end

function M.bock(k)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do k:rod(s*0.294,0.012,t*0.221, s*0.294,0.642,0, 0.034,C.wood,4) end
        k:box(0,0.25,s*0.142, 0.669,0.066,0.04,C.oak)
    end
    k:box(0,0.678,0, 0.909,0.079,0.104,C.pine)
    k:box(0.265,0.719,0, 0.057,0.005,0.106,C.teal)
end

function M.federbein(k)
    k:rod(-0.219,0.094,0, 0.223,0.094,0, 0.043,C.iron,6)
    for i = -3, 3 do
        k:rod(i*0.048-0.017,0.094,0, i*0.048+0.006,0.094,0, 0.094,C.ochre,8)
    end
    k:rod(0.221,0.094,0, 0.334,0.094,0, 0.026,C.tin,6)
end

function M.schweissschirm(k)
    k:box(0,0.173,0, 0.243,0.346,0.057,C.coal)
    for s = -1, 1, 2 do k:box(s*0.129,0.173,-0.07, 0.03,0.346,0.141,C.iron,-s*16) end
    k:box(0,0.229,0.041, 0.217,0.12,0.026,C.ochre)
    P.face(k,0,0.228,0.056, 0.183,0.083,0x234644)
    for i = 1, 3 do P.face(k,0,0.049+i*0.024,0.03, 0.126,0.008,C.iron) end
end

function M.fettlappen(k)
    k:tri(-0.141,0.003,-0.051, -0.117,0.002,0.097, 0.089,0.048,0.063,0x755047)
    k:tri(-0.141,0.003,-0.051, 0.089,0.048,0.063, 0.128,0.003,-0.088,0x87554b)
    k:tri(0.089,0.048,0.063, 0.17,0.002,0.104, 0.128,0.003,-0.088,0x533d38)
    k:tri(-0.073,0.023,0.049, 0.043,0.049,0.066, 0.013,0.029,-0.013,0x503f36)
end

return M
