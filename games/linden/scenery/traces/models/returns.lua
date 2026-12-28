local C = require("games.linden.scenery.traces.palette")
local Parts = require("games.linden.scenery.traces.parts")
local P = require("games.linden.scenery.traces.paint")
local M = {}
local glass, amber = 0x426248, 0x77482d

function M.pfandkiste(k)
    Parts.tray(k,0,0,0, 0.438,0.154,0.312,C.teal,0.014)
    for s = -1, 1, 2 do
        k:box(0,0.19,s*0.148, 0.438,0.029,0.018,C.mint)
        for t = -1, 1, 2 do k:box(t*0.186,0.173,s*0.148, 0.064,0.04,0.014,C.teal) end
    end
    for _, p in ipairs({{-2,-1},{-1,-1},{0,1},{1,0},{2,1},{2,-1}}) do
        local x, z = p[1]*0.079, p[2]*0.089
        k:post(x,0.014,z, 0.034,0.187,amber,0.029,6)
        k:post(x,0.201,z, 0.018,0.079,amber,0.014,6)
        k:post(x,0.28,z, 0.017,0.008,C.ochre,0.017,6)
    end
    P.face(k,0,0.089,0.158, 0.171,0.046,C.cream)
end

function M.flachtraeger(k)
    Parts.tray(k,0,0,0, 0.346,0.068,0.245,C.ochre,0.013)
    for i = -1, 1 do k:box(i*0.079,0.038,0, 0.008,0.05,0.219,C.red) end
    k:box(0,0.041,0, 0.319,0.056,0.008,C.ochre)
    Parts.handle(k,0,0.067,0,0.14,0.144,0.012,C.red)
end

function M.buegelflasche(k)
    Parts.bottle(k,0,0,0,glass)
    k:post(0,0.275,0, 0.022,0.019,C.cream)
    k:cord(0.004,C.zinc,{-0.025,0.211,0, -0.023,0.288,0, 0.023,0.288,0, 0.025,0.211,0})
    k:post(0,0.271,0, 0.024,0.007,C.red)
end

function M.limonade(k)
    k:rod(-0.104,0.043,0, 0.047,0.043,0, 0.042,C.mint,8)
    k:tube(0.047,0.043,0, 0.101,0.043,0, 0.042,0.017,8,C.mint)
    k:rod(0.101,0.043,0, 0.172,0.043,0, 0.017,C.mint,8)
    k:rod(-0.064,0.043,0, -0.012,0.043,0, 0.043,C.paper,8)
    k:rod(0.164,0.043,0, 0.182,0.043,0, 0.02,C.coral,8)
end

function M.dosenlasche(k)
    k:post(0,0,0, 0.04,0.009,C.zinc)
    k:post(0,0.009,0, 0.039,0.121,C.red)
    k:post(0,0.13,0, 0.039,0.021,C.red,0.034)
    k:post(0,0.151,0, 0.035,0.009,C.tin)
    k:post(0,0.16,0.015, 0.011,0.002,C.coal)
    k:box(0,0.164,-0.009, 0.016,0.005,0.029,C.zinc)
    P.face(k,0,0.069,0.04, 0.032,0.042,C.yellow,29)
end

function M.knickdose(k)
    k:rod(-0.078,0.039,0, -0.068,0.039,0, 0.039,C.tin,8)
    k:tube(-0.068,0.039,0, -0.017,0.03,0, 0.038,0.021,7,C.blue)
    k:tube(-0.017,0.03,0, 0.043,0.051,0, 0.021,0.036,7,C.blue)
    k:rod(0.043,0.051,0, 0.054,0.055,0, 0.037,C.zinc,8)
    k:tri(-0.042,0.059,0.014, 0.024,0.04,0.032, 0.001,0.064,0.019,C.cream)
end

function M.konserve(k)
    k:post(0,0,0, 0.053,0.084,C.zinc)
    k:post(0,0.084,0, 0.056,0.008,C.tin)
    k:post(0,0.092,0, 0.049,0.002,0x574537)
    k:rod(0,0.133,-0.078, 0,0.139,-0.072, 0.052,C.tin,9)
    for i = 1, 3 do k:post(0,i*0.019,0, 0.054,0.005,C.iron) end
end

function M.kronkorken(k)
    k:post(0,0,0, 0.024,0.011,C.coral,0.02,10)
    k:post(0,0.011,0, 0.014,0.003,C.cream)
    for i = 1, 8 do
        local a = i*math.pi/4
        k:box(0.022*math.cos(a),0.004,0.022*math.sin(a), 0.006,0.008,0.009,C.red,-i*45)
    end
end

function M.scherben(k)
    for i = 1, 5 do
        local x, z = math.cos(i)*0.131, math.sin(i)*0.088
        k:tri(x-0.049,0.006,z, x+0.009,0.012,z+0.048, x+i*0.014,0.007,z-0.024,glass)
        k:tri(x-0.049,0.006,z, x+0.002,0.027,z+0.021, x+0.009,0.012,z+0.048,0x759777)
    end
    k:rod(0,0.021,0, 0.087,0.021,0.031, 0.021,glass,7)
end

function M.saftkarton(k)
    k:box(0,0.091,0, 0.085,0.182,0.083,C.cream)
    for s = -1, 1, 2 do
        local z = s*0.042
        k:tri(-s*0.043,0.182,z, s*0.043,0.182,z, s*0.043,0.22,0,C.ochre)
        k:tri(-s*0.043,0.182,z, s*0.043,0.22,0, -s*0.043,0.22,0,C.ochre)
        k:tri(s*0.043,0.182,z, s*0.043,0.182,-z, s*0.043,0.22,0,C.paper)
    end
    k:box(0,0.226,0, 0.086,0.012,0.005,C.coral)
    P.face(k,0,0.082,0.043, 0.045,0.072,C.red,15)
end

function M.altglas(k)
    k:post(0,0,0, 0.064,0.119,0x769082)
    k:post(0,0.119,0, 0.064,0.019,0x769082,0.051)
    k:post(0,0.138,0, 0.054,0.012,0xa0b0a1)
    k:post(0,0.15,0, 0.048,0.002,0x394b42)
    P.face(k,-0.011,0.062,0.065, 0.058,0.043,C.paper,-6)
end

function M.deckelstapel(k)
    for i = 0, 2 do
        k:post(i*0.014,i*0.016,0, 0.059,0.016,i == 1 and C.tin or C.red)
    end
    k:post(0.028,0.048,0, 0.051,0.003,C.cream)
end

function M.flachmann(k)
    k:box(0,0.079,0, 0.124,0.158,0.051,C.zinc)
    k:post(0.028,0.158,0, 0.022,0.031,C.iron)
    k:box(0,0.077,0, 0.126,0.103,0.053,0x79553e)
    k:cord(0.005,C.tin,{-0.033,0.158,0, -0.033,0.197,0, 0.031,0.197,0, 0.031,0.189,0})
end

return M
