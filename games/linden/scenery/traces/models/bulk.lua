local bevel = require("games.linden.scenery.city.bevel")
local P = require("games.linden.scenery.traces.paint")
local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local M = {}

function M.sessel(k)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do k:box(s*0.321,0.061,t*0.237, 0.091,0.122,0.09,C.oak) end
        bevel(k,s*0.361,0.363,0.017,0.156,0.483,0.623,C.violet,0.048,0.061,true)
    end
    k:box(0,0.213,0, 0.568,0.182,0.596,C.violet)
    bevel(k,0,0.37,0.07,0.559,0.132,0.481,0x985e75,0.038,0.026,true)
    bevel(k,0,0.694,-0.241,0.727,0.544,0.14,0x894864,0.043,0.068,true)
    P.face(k,0.133,0.737,-0.168, 0.189,0.132,0xb47c7b,-11)
    for i = 0, 3 do P.face(k,0.051+i*0.043,0.82-i*0.008,-0.166, 0.014,0.044,C.paper,-8) end
end

function M.roehrenfernseher(k)
    k:box(0,0.193,-0.064, 0.462,0.386,0.274,0x514b44)
    k:box(0,0.227,0.154, 0.687,0.454,0.162,C.oak)
    k:box(-0.049,0.237,0.241, 0.532,0.358,0.014,C.coal)
    P.face(k,-0.049,0.237,0.25, 0.502,0.323,0x61716c)
    for i = 1, 2 do k:rod(0.274,0.447-i*0.084,0.235, 0.274,0.447-i*0.084,0.267, 0.031,C.zinc,7) end
    for i = 1, 5 do P.face(k,0.274,i*0.027+0.026,0.237, 0.078,0.013,C.coal) end
    for s = -1, 1, 2 do k:rod(0,0.454,0.11, s*0.263,0.687,0.136, 0.008,C.zinc) end
end

function M.matratze(k)
    k:box(0,0.897,0, 0.887,1.794,0.172,0xa7a695)
    k:box(0,0.901,0.086, 0.836,1.732,0.03,0xc0ba9e)
    for i = 1, 4 do
        for s = -1, 1, 2 do P.face(k,s*0.186,i*0.365,0.103, 0.043,0.043,0x8e856d,45) end
    end
    P.face(k,-0.209,0.231,0.104, 0.295,0.215,0x958870,12)
    P.face(k,-0.148,0.293,0.105, 0.259,0.163,0xa69879,-8)
    for s = -1, 1, 2 do k:box(0,0.902+s*0.59,0, 0.894,0.037,0.214,C.rope) end
end

function M.waschmaschine(k)
    k:box(0,0.408,0, 0.584,0.816,0.552,0xd1ceba)
    k:box(0,0.842,0, 0.597,0.052,0.572,C.tin)
    k:rod(0,0.383,0.276, 0,0.383,0.31, 0.217,C.zinc,14)
    k:rod(0,0.383,0.31, 0,0.383,0.316, 0.169,C.coal,14)
    k:rod(0,0.383,0.316, 0,0.383,0.32, 0.122,C.iron,12)
    k:rod(0.199,0.731,0.276, 0.199,0.731,0.31, 0.048,C.iron,8)
    k:box(-0.161,0.723,0.293, 0.201,0.109,0.034,C.tin)
    k:tri(-0.285,0.004,0.279, -0.121,0.004,0.279, -0.266,0.157,0.279,C.rust)
end

function M.schranktuer(k)
    k:box(0,0.844,0, 0.579,1.688,0.048,C.wood)
    for s = -1, 1, 2 do
        k:box(s*0.251,0.842,0.036, 0.061,1.681,0.024,C.pine)
        k:box(0,0.842+s*0.759,0.036, 0.441,0.096,0.024,C.pine)
    end
    k:box(0,0.662,0.039, 0.441,0.075,0.03,C.pine)
    k:rod(0.24,0.879,0.048, 0.24,0.879,0.113, 0.033,C.ochre,8)
    k:box(-0.293,1.419,0, 0.039,0.104,0.064,C.iron)
end

function M.schublade(k)
    Parts.tray(k,0,0,0, 0.613,0.136,0.41,C.pine)
    k:box(0,0.089,0.223, 0.65,0.178,0.036,C.teal)
    for s = -1, 1, 2 do k:rod(s*0.177,0.079,0.241, s*0.177,0.079,0.286, 0.024,C.tin,6) end
    P.sheet(k,-0.102,0.022,-0.013, 0.206,0.273,C.cream,13)
end

function M.stuhlbruch(k)
    bevel(k,0,0.453,0,0.448,0.062,0.409,0x996235,0.013)
    for s = -1, 1, 2 do
        k:box(s*0.19,0.211,0.174,0.051,0.422,0.051,C.oak)
        k:box(s*0.19,0.386,0,0.031,0.078,0.334,C.oak)
        k:rod(s*0.19,0.149,-0.166,s*0.19,0.149,0.176,0.014,0x936441,8)
        k:box(s*0.19,0.424,-0.168, 0.051,0.848,0.051,C.oak)
    end
    k:box(0,0.796,-0.168, 0.334,0.098,0.042,C.wood)
    k:tube(-0.084,0.484,-0.165, -0.093,0.631,-0.171, 0.025,0.005,4,C.pine)
    k:box(0.081,0.616,-0.169, 0.052,0.264,0.037,C.wood)
    k:box(-0.068,0.502,0.035, 0.219,0.036,0.051,C.pine,49)
end

function M.rollrost(k)
    for s = -1, 1, 2 do k:box(s*0.331,0.856,0, 0.061,1.712,0.04,C.oak) end
    for i = 0, 12 do
        if i ~= 4 and i ~= 8 then
            k:box(0,i*0.135+0.046,0.033, 0.759,0.083,0.029,C.pine)
        end
    end
    k:box(-0.225,0.581,0.033, 0.31,0.083,0.029,C.wood)
    k:box(0,0.964,0, 0.778,0.029,0.118,C.teal)
end

function M.lampenschirm(k)
    k:post(0,0,0, 0.273,0.283,0xdaa971,0.13,10)
    k:post(0,0.283,0, 0.131,0.011,C.oak,0.131,10)
    k:post(0,0.294,0, 0.119,0.002,0x654b36,0.119,10)
    k:box(0,0.299,0, 0.243,0.01,0.012,C.iron)
    k:post(0,0.296,0, 0.029,0.056,C.zinc)
end

function M.teppichrolle(k)
    k:rod(-0.642,0.152,0, 0.642,0.152,0, 0.149,C.violet,10)
    for s = -1, 1, 2 do
        k:rod(s*0.391,0.152,0, s*0.439,0.152,0, 0.152,C.rope,10)
        k:rod(s*0.642,0.152,0, s*0.651,0.152,0, 0.092,C.rose,9)
        k:rod(s*0.651,0.152,0, s*0.657,0.152,0, 0.049,C.oak,8)
    end
end

function M.bildschirmbruch(k)
    k:box(0,0.024,0, 0.325,0.048,0.246,C.iron)
    k:box(0,0.191,0, 0.069,0.297,0.066,C.coal)
    k:box(0,0.321,0.062, 0.497,0.319,0.071,C.coal)
    P.face(k,0,0.33,0.099, 0.448,0.259,0x425153)
    P.face(k,0.084,0.362,0.101, 0.253,0.006,C.zinc,36)
    P.face(k,0.057,0.288,0.102, 0.141,0.005,C.zinc,-56)
    P.face(k,0.101,0.322,0.102, 0.211,0.004,C.zinc,-6)
end

function M.korbbruch(k)
    k:box(0,0.019,0, 0.592,0.038,0.399,C.blue)
    for s = -1, 1, 2 do
        for i = -4, 4 do
            local h = s == 1 and i >= 2 and 0.09 or 0.266
            k:box(0.068*i,0.038+h/2,s*0.182, 0.032,h,0.026,C.blue)
        end
        k:box(0,0.312,s*0.182, 0.606,0.03,0.041,C.mint)
        k:box(s*0.281,0.166,0, 0.029,0.267,0.329,C.blue)
    end
end

function M.bilderrahmen(k)
    for s = -1, 1, 2 do
        k:box(s*0.332,0.236,0, 0.061,0.472,0.043,C.oak)
        k:box(0,0.236+s*0.205,0, 0.603,0.062,0.043,C.oak)
    end
    k:cord(0.005,C.rope,{-0.332,0.276,0, 0,0.372,0, 0.332,0.276,0})
    k:tri(0.111,0.06,0.006, 0.301,0.06,0.006, 0.301,0.187,0.006,C.paper)
end

return M
