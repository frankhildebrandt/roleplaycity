local P = require("games.linden.scenery.traces.paint")
local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local M = {}

function M.giesskanne(k)
    k:post(-0.049,0,0, 0.131,0.237,C.teal,0.121,9)
    k:post(-0.049,0.237,0, 0.081,0.003,C.navy)
    k:tube(0.053,0.063,0, 0.274,0.291,0, 0.043,0.022,6,C.teal)
    k:tube(0.274,0.291,0, 0.316,0.332,0, 0.023,0.057,7,C.ochre)
    k:cord(0.017,C.teal,{-0.166,0.079,0, -0.247,0.171,0, -0.212,0.316,0,
                       -0.101,0.369,0, 0.033,0.324,0, 0.044,0.236,0})
end

function M.schlauchwagen(k)
    for s = -1, 1, 2 do
        k:rod(0.167*s,0.084,-0.128, 0.224*s,0.084,-0.128, 0.084,C.coal,8)
        k:rod(0.174*s,0.301,0, 0.196*s,0.301,0, 0.215,C.ochre,9)
        k:cord(0.018,C.zinc,{s*0.153,0.018,0.179, s*0.153,0.084,-0.128, s*0.153,0.301,0,
                          s*0.153,0.751,-0.167})
    end
    k:rod(-0.153,0.751,-0.167, 0.153,0.751,-0.167, 0.026,C.coal)
    for i = -2, 2 do k:rod(i*0.063-0.027,0.301,0, i*0.063+0.027,0.301,0, 0.178,C.teal,8) end
end

function M.blumenkelle(k)
    k:rod(0,0.021,0.016, 0,0.021,0.167, 0.021,C.ochre,6)
    k:rod(0,0.019,-0.076, 0,0.021,0.016, 0.011,C.zinc)
    k:tri(-0.059,0.027,-0.067, 0.059,0.027,-0.067, 0,0.003,-0.191,C.iron)
    k:tri(-0.059,0.027,-0.067, 0,0.002,-0.049, 0.059,0.027,-0.067,C.zinc)
end

function M.rechen(k)
    k:rod(0,0.104,0, -0.14,1.426,-0.062, 0.023,C.pine,6)
    k:box(0,0.116,0, 0.463,0.057,0.042,C.iron)
    for i = -4, 4 do k:rod(i*0.052,0.097,0, i*0.052,0.006,0.045, 0.011,C.rust,4) end
end

function M.gartenschere(k)
    for s = -1, 1, 2 do
        k:rod(s*0.059,0.013,0.117, 0,0.013,0, 0.013,C.red)
        k:tube(0,0.014,0, -s*0.028,0.012,-0.119, 0.014,0.002,4,C.zinc)
    end
    k:post(0,0,0, 0.024,0.033,C.iron,0.019,6)
end

function M.erdsack(k)
    k:box(0,0.083,0, 0.596,0.166,0.382,C.moss)
    for s = -1, 1, 2 do k:box(s*0.312,0.058,0, 0.043,0.022,0.39,C.cream) end
    P.sheet(k,0,0.167,0, 0.409,0.243,C.paper)
    P.sheet(k,0.098,0.168,0, 0.121,0.124,C.moss,45)
    P.sheet(k,-0.107,0.168,-0.051, 0.132,0.038,C.oak)
    k:tri(-0.296,0.169,-0.179, -0.296,0.169,-0.031, -0.221,0.169,-0.101,C.earth)
end

function M.topfturm(k)
    for i = 0, 3 do
        k:post(0,i*0.089,0, 0.113,0.153,C.clay,0.148,8)
        k:post(0,i*0.089+0.153,0, 0.154,0.039,0xc17b51)
    end
    k:post(0,0.459,0, 0.136,0.004,0x714132)
end

function M.pflanzholz(k)
    k:tube(0,0.031,-0.211, 0,0.031,0.093, 0.001,0.031,6,C.wood)
    k:rod(-0.093,0.031,0.094, 0.093,0.031,0.094, 0.031,C.pine,6)
    for i = 1, 3 do k:rod(0,0.031,i*0.041-0.086, 0,0.031,i*0.041-0.079, 0.018+i*0.004,C.oak) end
end

function M.pflanzschild(k)
    k:box(0,0.207,0, 0.027,0.414,0.027,C.pine)
    k:box(0,0.363,0.025, 0.207,0.104,0.027,C.wood)
    P.face(k,0,0.365,0.04, 0.134,0.051,C.cream)
    P.face(k,-0.006,0.367,0.041, 0.081,0.013,C.moss,-6)
end

function M.mistgabel(k)
    k:rod(0,0.286,0, 0.074,1.263,-0.084, 0.022,C.wood,6)
    k:box(0,0.294,0, 0.268,0.047,0.042,C.iron)
    for i = -1, 1 do
        k:tube(i*0.113,0.274,0, i*0.113,0,0.067, 0.017,0,5,C.zinc)
    end
    k:rod(0.01,1.262,-0.084, 0.138,1.262,-0.084, 0.018,C.red)
    Parts.handle(k,0.074,1.262,-0.084,0.128,0.117,0.018,C.red)
end

function M.holzstoss(k)
    for row = 0, 2 do
        for i = 0, 2-row do
            local x, y = (i-1+row/2)*0.188, 0.094+row*0.162
            k:rod(x,y,-0.204, x,y,0.183, 0.094,C.oak,7)
            k:rod(x,y,0.183, x,y,0.197+i*0.009, 0.079,C.pine,7)
        end
    end
end

function M.kraeutertrockner(k)
    for s = -1, 1, 2 do
        k:box(s*0.361,0.039,0, 0.068,0.078,0.28,C.oak)
        k:post(s*0.361,0.078,0, 0.023,0.837,C.pine,0.023,5)
    end
    k:rod(-0.391,0.886,0, 0.391,0.886,0, 0.022,C.wood)
    for i = -1, 1 do
        k:post(i*0.209,0.496+i*0.052,0, 0.091,0.291-i*0.052,C.moss,0.025,6)
        k:post(i*0.209,0.771,0, 0.035,0.039,C.rope)
        k:rod(i*0.209,0.81,0, i*0.209,0.884,0, 0.009,C.oak,4)
    end
end

function M.kompostsieb(k)
    Parts.tray(k,0,0,0, 0.544,0.096,0.418,C.wood)
    for i = -2, 2 do k:box(i*0.089,0.026,0, 0.012,0.01,0.366,C.iron) end
    for i = -2, 2 do k:box(0,0.034,i*0.067, 0.49,0.008,0.014,C.zinc) end
    k:ball(0.144,0.045,-0.093,0.089,C.earth,0.041)
end

return M
