local P = require("games.linden.scenery.traces.paint")
local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local M = {}

function M.pommeskorb(k)
    Parts.tray(k,0,0,0, 0.178,0.038,0.126,C.cream,0.007)
    for i = 1, 3 do k:box(i*0.036-0.085,0.015,0, 0.016,0.016,0.095,C.yellow,i*17-35) end
    P.spot(k,0.049,0.008,0, 0.024,0.043,C.red,{1,0.8,0.76,1,1.22,0.7},C.cream)
end

function M.brottuete(k)
    k:box(0,0.043,0, 0.179,0.086,0.221,C.paper)
    k:tri(-0.09,0,0.11, 0.09,0,0.11, 0.126,0.018,0.172,C.cream)
    k:tri(-0.09,0.086,0.11, 0.107,0.041,0.167, 0.09,0.086,0.11,C.cream)
    k:tri(-0.09,0.086,0.11, -0.084,0.012,0.196, 0.107,0.041,0.167,C.paper)
    P.sheet(k,0,0.087,-0.032, 0.124,0.047,0xbb7848)
end

function M.faltkarton(k)
    Parts.tray(k,0,0,0, 0.478,0.259,0.336,0xb38a5d,0.009)
    for s = -1, 1, 2 do
        local x, z = 0.239*s, 0.168*s
        k:tri(-x,0.259,z, -x,0.328,z*1.76, x,0.328,z*1.76,C.rope)
        k:tri(-x,0.259,z, x,0.328,z*1.76, x,0.259,z,C.rope)
        k:box(x*1.21,0.258,0, 0.104,0.009,0.328,C.rope)
    end
    P.face(k,0.086,0.13,0.17, 0.152,0.086,C.cream,-4)
end

function M.versandtasche(k)
    k:box(0,0.012,0, 0.344,0.024,0.262,C.rope)
    P.sheet(k,0.084,0.026,0, 0.097,0.132,C.cream,3)
    P.sheet(k,-0.113,0.026,0, 0.029,0.26,C.paper)
    for i = 1, 4 do P.sheet(k,0.046+i*0.012,0.028,-0.013, 0.006,0.081,C.iron,3) end
end

function M.wickelpapier(k)
    k:tri(-0.14,0.006,0, 0,0.013,0.111, 0.015,0.054,-0.083,C.cream)
    k:tri(0,0.013,0.111, 0.141,0.008,0.032, 0.015,0.054,-0.083,C.paper)
    k:tri(-0.14,0.006,0, 0.015,0.054,-0.083, -0.08,0.009,-0.093,C.paper)
    k:tri(0.141,0.008,0.032, 0.166,0.027,-0.055, 0.015,0.054,-0.083,C.cream)
end

function M.bonbonpapier(k)
    k:ball(0,0.024,0,0.031,C.violet,0.024)
    for s = -1, 1, 2 do
        k:tube(s*0.026,0.024,0, s*0.073,0.031,0, 0.007,0.029,4,C.rose)
    end
end

function M.pizzaschachtel(k)
    Parts.tray(k,0,0,0, 0.351,0.042,0.349,C.paper,0.006)
    k:box(0,0.192,-0.171, 0.347,0.302,0.007,C.cream)
    P.spot(k,0.01,0.008,0, 0.144,0.137,0xb6976c,{1,0.9,1,0.78,1,1.04,0.84,1},C.paper)
    k:tri(-0.101,0.009,0.11, 0.061,0.009,0.136, 0.009,0.009,-0.018,0xcca659)
    k:rod(-0.108,0.016,0.111, 0.066,0.016,0.137, 0.012,0xae7747)
end

function M.chipstuete(k)
    k:box(0,0.021,0, 0.154,0.042,0.183,C.ochre)
    for s = -1, 1, 2 do
        k:box(0,0.016,0.119*s, 0.183,0.011,0.056,C.coral)
        for i = -2, 2 do P.sheet(k,0.029*i,0.022,s*0.127, 0.009,0.024,C.yellow) end
    end
    P.sheet(k,0,0.044,0.009, 0.105,0.061,C.cream,-14)
end

function M.eiswaffel(k)
    k:tube(-0.093,0.003,0, 0.069,0.052,0, 0.002,0.05,7,C.rope)
    k:ball(0.075,0.047,0,0.054,C.rose,0.047)
    P.spot(k,0.119,0.006,0, 0.118,0.073,0xd19382,{1,0.5,1.3,1,0.8,1,0.96})
end

function M.pappkern(k)
    k:rod(-0.181,0.043,0, 0.181,0.043,0, 0.043,C.paper,9)
    for s = -1, 1, 2 do k:rod(s*0.181,0.043,0, s*0.183,0.043,0, 0.036,C.oak,9) end
    k:tri(-0.107,0.046,0.043, -0.037,0.011,0.097, -0.012,0.046,0.043,C.cream)
end

function M.schmutzbeutel(k)
    k:post(0,0,0, 0.112,0.112,C.coal,0.179,7)
    k:post(0,0.112,0, 0.179,0.201,0x334142,0.103,7)
    k:tube(0,0.313,0, 0.036,0.356,0.024, 0.103,0.029,7,C.coal)
    k:post(0.036,0.356,0.024, 0.036,0.017,C.ochre)
    k:post(0.036,0.373,0.024, 0.029,0.056,C.iron,0.063,5)
end

function M.folienrest(k)
    for i = 0, 4 do
        local x, y = i*0.034-0.086, i%2*0.018+0.006
        k:tri(x,y,-0.053, x,y,0.078-i*0.008, x+0.034,0.03-y,0.061,C.zinc)
        k:tri(x,y,-0.053, x+0.034,0.03-y,0.061, x+0.034,0.03-y,-0.053,C.tin)
    end
end

function M.tragetasche(k)
    Parts.tray(k,0,0,0, 0.263,0.273,0.132,C.paper,0.005)
    for s = -1, 1, 2 do Parts.handle(k,0,0.273,s*0.064,0.099,0.078,0.007,C.rope) end
    P.face(k,0,0.136,0.068, 0.113,0.11,C.teal,45)
    P.face(k,0,0.136,0.069, 0.036,0.088,C.cream,-12)
end

return M
