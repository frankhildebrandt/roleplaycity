local P = require("games.linden.scenery.traces.paint")
local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local M = {}

function M.hoftonne(k)
    for s = -1, 1, 2 do
        k:rod(s*0.199,0.091,-0.149, s*0.25,0.091,-0.149, 0.091,C.coal,9)
    end
    k:box(0,0.463,0, 0.443,0.786,0.432,0x405854)
    k:box(0,0.889,0, 0.514,0.066,0.497,C.teal)
    k:box(0,0.936,0.144, 0.233,0.028,0.038,C.coal)
    k:rod(-0.233,0.875,-0.257, 0.233,0.875,-0.257, 0.027,C.coal)
    P.face(k,0.044,0.573,0.218, 0.193,0.123,C.paper,-7)
    for i = 1, 3 do P.face(k,0.044,0.632-i*0.029,0.22, 0.113,0.011,C.iron,-7) end
end

function M.papierschnur(k)
    for i = 0, 4 do
        k:box(0,i*0.045+0.0225,0, 0.367,0.045,0.261,i%2 == 0 and C.paper or C.cream,i%3*3-3)
    end
    k:box(0,0.114,0, 0.017,0.228,0.281,C.oak)
    k:box(0,0.116,0, 0.387,0.232,0.018,C.oak)
    k:ball(0,0.238,0, 0.017,C.rope)
end

function M.flaschenkorb(k)
    Parts.tray(k,0,0,0, 0.324,0.14,0.229,C.rope,0.015)
    Parts.handle(k,0,0.119,0, 0.291,0.235,0.014,C.oak)
    for s = -1, 1, 2 do
        k:post(s*0.074,0.015,0.054, 0.048,0.203,C.teal,0.043,7)
        k:post(s*0.074,0.218,0.054, 0.021,0.064,C.teal)
    end
    k:post(0,0.015,-0.054, 0.047,0.154,C.mint)
end

function M.kehrblech(k)
    k:box(0,0.009,0, 0.281,0.018,0.216,C.blue)
    for s = -1, 1, 2 do
        k:box(0.134*s,0.044,-0.025, 0.013,0.052,0.162,C.navy)
    end
    k:box(0,0.055,-0.098, 0.259,0.074,0.02,C.blue)
    k:rod(0,0.066,-0.107, 0,0.143,-0.272, 0.023,C.navy)
    P.spot(k,0.041,0.02,0, 0.084,0.069,0x76604a,{1,0.77,1.3,1,1.01,0.7})
end

function M.hofbesen(k)
    k:box(0,0.064,0, 0.471,0.036,0.117,C.wood)
    for i = -4, 4 do k:box(i*0.051,0.023,0, 0.046,0.046,0.107,i%2 == 0 and C.clay or C.rust) end
    k:rod(0,0.082,0, -0.176,1.274,-0.089, 0.022,C.pine,6)
    k:rod(0,0.081,0, -0.017,0.182,-0.008, 0.031,C.zinc,6)
end

function M.wischmopp(k)
    for i = -3, 3 do
        k:rod(i*0.012,0.107,0, i*0.04,0.019,i%2*0.078-0.032, 0.02,i%2 == 0 and C.tin or C.paper)
    end
    k:post(0,0.093,0, 0.068,0.078,C.blue,0.036)
    k:rod(0,0.171,0, 0.126,1.29,-0.12, 0.017,C.zinc,6)
end

function M.wassereimer(k)
    k:post(0,0,0, 0.118,0.248,C.zinc,0.158,10)
    k:post(0,0.248,0, 0.165,0.016,C.tin,0.165,10)
    k:post(0,0.264,0, 0.146,0.002,0x506f76,0.146,10)
    k:cord(0.006,C.iron,{-0.156,0.237,0, -0.098,0.386,0, 0.096,0.386,0, 0.156,0.237,0})
    k:rod(-0.052,0.386,0, 0.052,0.386,0, 0.017,C.wood)
end

function M.putzschwamm(k)
    k:box(0,0.023,0, 0.129,0.046,0.079,C.yellow)
    k:box(0,0.052,0, 0.132,0.012,0.08,C.teal)
    for i = 1, 3 do k:ball(i*0.021-0.006,0.061,-0.011, 0.007+i*0.003,C.cream) end
end

function M.kartonbund(k)
    for i = 0, 3 do
        k:box(0,0.019+i*0.038,0, 0.568+i%2*0.058,0.038,0.438,0xad8151,i*3-4)
    end
    for s = -1, 1, 2 do k:box(s*0.176,0.079,0, 0.031,0.158,0.48,C.mint) end
    P.sheet(k,0,0.154,0.047, 0.128,0.168,C.cream,6)
end

function M.teppichklopfer(k)
    k:loop(0,0.011,-0.158, 0.117,0.122,0.011,C.rope)
    k:rod(0,0.014,-0.261, 0,0.014,0.286, 0.014,C.oak)
    for s = -1, 1, 2 do k:rod(s*0.088,0.013,-0.23, -s*0.088,0.013,-0.08, 0.009,C.rope) end
end

function M.hofschuh(k)
    k:box(0,0.022,0, 0.123,0.044,0.306,C.coal)
    k:box(0,0.073,0.052, 0.126,0.058,0.204,C.moss)
    k:post(0,0.044,-0.086, 0.066,0.232,C.moss,0.078)
    k:post(0,0.276,-0.086, 0.079,0.022,C.ochre)
    k:post(0,0.298,-0.086, 0.063,0.002,C.coal)
end

function M.waescheklammern(k)
    Parts.tray(k,0,0,0, 0.231,0.083,0.164,C.mint,0.009)
    for i = -2, 2 do
        k:box(i*0.037,0.057,i%2*0.041-0.019, 0.024,0.094,0.029,i%2 == 1 and C.coral or C.yellow,i*19)
        k:box(i*0.037,0.074,i%2*0.041-0.019, 0.027,0.008,0.034,C.iron,i*19)
    end
end

function M.waschpulver(k)
    k:box(0,0.169,0, 0.224,0.338,0.114,C.mint)
    k:box(0,0.364,-0.024, 0.114,0.052,0.035,C.teal)
    P.face(k,0,0.173,0.06, 0.186,0.213,C.cream)
    P.face(k,0,0.167,0.062, 0.112,0.117,C.blue,38)
    k:box(0.091,0.349,0, 0.053,0.022,0.111,C.paper,12)
end

return M
