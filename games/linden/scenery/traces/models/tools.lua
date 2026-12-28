local C = require("games.linden.scenery.traces.palette")
local Parts = require("games.linden.scenery.traces.parts")
local P = require("games.linden.scenery.traces.paint")
local M = {}

function M.hammer(k)
    k:box(0,0.023,0.026, 0.041,0.039,0.348,C.wood)
    k:box(-0.027,0.031,-0.133, 0.139,0.062,0.06,C.iron)
    k:rod(0.042,0.031,-0.133, 0.102,0.031,-0.133, 0.031,C.zinc,7)
    k:box(0,0.024,0.148, 0.046,0.048,0.109,C.red)
end

function M.maulschluessel(k)
    k:box(0,0.012,0, 0.039,0.024,0.273,C.zinc)
    for s = -1, 1, 2 do
        k:box(0,0.012,s*0.117, 0.089,0.024,0.042,C.zinc)
        for t = -1, 1, 2 do k:box(0.037*t,0.012,s*0.161, 0.021,0.024,0.058,C.zinc,s*t*12) end
    end
    P.sheet(k,0,0.025,0, 0.021,0.166,C.iron)
end

function M.rohrzange(k)
    for s = -1, 1, 2 do
        k:rod(s*0.059,0.017,0.142, -s*0.031,0.017,-0.098, 0.017,C.red)
        k:box(-s*0.034,0.018,-0.129, 0.032,0.036,0.087,C.iron,-s*14)
    end
    k:post(0,0,-0.017, 0.033,0.044,C.zinc)
end

function M.schraubendreher(k)
    k:tube(-0.146,0.024,0, -0.02,0.024,0, 0.024,0.021,6,C.navy)
    k:rod(-0.037,0.024,0, -0.014,0.024,0, 0.024,C.yellow,6)
    k:rod(-0.014,0.024,0, 0.126,0.009,0, 0.007,C.tin)
    k:box(0.138,0.008,0, 0.024,0.008,0.019,C.zinc)
end

function M.zollstock(k)
    for i = 0, 3 do k:box(0,0.007+i*0.013,0, 0.213,0.013,0.025,i%2 == 0 and C.yellow or C.cream) end
    k:box(0.018,0.059,0.064, 0.214,0.012,0.026,C.yellow,38)
    k:post(0.099,0.065,0, 0.008,0.006,C.iron,0.008,6)
    for i = 1, 6 do P.sheet(k,-0.089+i*0.024,0.055,0, 0.004,0.013,C.coal) end
end

function M.wasserwaage(k)
    k:box(0,0.041,0, 0.762,0.082,0.052,C.ochre)
    for s = -1, 1, 2 do k:box(s*0.396,0.041,0, 0.031,0.082,0.054,C.coal) end
    P.face(k,0,0.044,0.028, 0.142,0.053,C.iron)
    k:rod(-0.052,0.044,0.03, 0.052,0.044,0.03, 0.018,0xaab849,6)
    k:ball(0.012,0.044,0.042,0.011,C.cream)
end

function M.kelle(k)
    k:tri(-0.107,0.006,0.059, 0.107,0.006,0.059, 0,0.006,-0.206,C.zinc)
    k:cord(0.009,C.iron,{0,0.006,0, 0,0.067,0, 0,0.067,0.083})
    k:rod(0,0.067,0.069, 0,0.067,0.219, 0.023,C.wood,6)
end

function M.farbroller(k)
    k:rod(-0.144,0.042,-0.102, 0.094,0.042,-0.102, 0.042,C.mint,8)
    k:cord(0.008,C.zinc,{0.093,0.042,-0.102, 0.149,0.042,-0.102, 0.149,0.042,0.003,
                       0,0.026,0.048, 0,0.026,0.115})
    k:rod(0,0.026,0.111, 0,0.026,0.252, 0.026,C.red,6)
end

function M.pinsel(k)
    k:box(0,0.014,-0.091, 0.09,0.028,0.095,C.rope)
    k:box(0,0.014,-0.142, 0.092,0.024,0.036,C.teal)
    k:box(0,0.016,-0.023, 0.093,0.032,0.042,C.zinc)
    k:rod(0,0.016,0, 0,0.016,0.151, 0.016,C.pine,6)
    for i = -1, 1 do P.sheet(k,i*0.026,0.029,-0.109, 0.009,0.044,C.teal) end
end

function M.lackdose(k)
    k:post(0,0,0, 0.116,0.173,C.cream,0.116,10)
    k:post(0,0.173,0, 0.119,0.019,C.zinc,0.119,10)
    k:post(0,0.192,0, 0.106,0.003,C.teal,0.106,10)
    k:tri(-0.049,0.195,0.119, -0.035,0.046,0.12, -0.014,0.195,0.119,C.teal)
    k:tri(-0.016,0.195,0.119, 0.009,0.108,0.121, 0.03,0.195,0.119,C.teal)
    P.face(k,0.034,0.072,0.116, 0.062,0.038,C.navy)
end

function M.werkzeugkasten(k)
    Parts.tray(k,0,0,0, 0.53,0.164,0.243,C.red)
    Parts.handle(k,0,0.134,0, 0.512,0.174,0.017,C.iron)
    k:rod(-0.148,0.308,0, 0.148,0.308,0, 0.027,C.coal,6)
    k:box(0,0.085,0.127, 0.114,0.064,0.016,C.zinc)
    for i = -1, 1 do k:rod(i*0.098,0.046,0.042, i*0.108+0.052,0.228,0.084, 0.021,
                            i == 0 and C.yellow or C.blue) end
end

function M.schraubenschale(k)
    Parts.tray(k,0,0,0, 0.278,0.039,0.192,C.navy,0.011)
    for i = -2, 2 do
        local x, z = i*0.047,-0.059+i%2*0.048
        k:rod(x,0.026,z, x+0.014,0.026,z+0.064, 0.008,C.zinc,5)
        k:rod(x,0.026,z, x-0.002,0.026,z-0.013, 0.015,C.tin,6)
    end
end

function M.gehrungssaege(k)
    k:box(0,0.014,0, 0.55,0.028,0.194,C.wood)
    for s = -1, 1, 2 do k:box(0,0.078,s*0.083, 0.549,0.1,0.027,C.pine) end
    k:box(0,0.164,0, 0.417,0.133,0.009,C.zinc,21)
    k:box(-0.247,0.205,0.094, 0.138,0.117,0.033,C.ochre,21)
    k:box(-0.25,0.205,0.095, 0.077,0.047,0.035,C.oak,21)
end

return M
