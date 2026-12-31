local C = require("games.linden.scenery.traces.palette")
local P = require("games.linden.scenery.traces.paint")
local M = {}

function M.milchkanne(k)
    k:post(0,0,0, 0.058,0.109,C.zinc,0.049)
    k:post(0,0.109,0, 0.049,0.009,C.tin,0.056)
    k:post(0,0.118,0, 0.046,0.002,C.cream)
    k:cord(0.008,C.zinc,{-0.05,0.092,0, -0.084,0.092,0, -0.09,0.048,0, -0.051,0.031,0})
    k:tri(0.079,0.129,0, 0.041,0.118,-0.024, 0.041,0.118,0.024,C.tin)
end

function M.pappbecher(k)
    k:post(0,0,0, 0.043,0.061,C.cream,0.05)
    k:post(0,0.061,0, 0.051,0.051,C.rope,0.057)
    k:post(0,0.112,0, 0.056,0.033,C.cream,0.059)
    k:post(0,0.145,0, 0.063,0.016,C.navy,0.057)
    k:box(0,0.164,0.038, 0.028,0.006,0.01,C.coal)
end

function M.zuckerbrief(k)
    k:box(0,0.006,0, 0.114,0.012,0.052,C.cream)
    for s = -1, 1, 2 do P.sheet(k,s*0.047,0.013,0, 0.008,0.05,C.coral) end
    P.sheet(k,0,0.014,0, 0.029,0.025,C.ochre,45)
end

function M.thermoskanne(k)
    k:post(0,0,0, 0.056,0.036,C.iron)
    k:post(0,0.036,0, 0.056,0.194,C.blue,0.052)
    k:post(0,0.23,0, 0.052,0.047,C.zinc,0.037)
    k:post(0,0.277,0, 0.046,0.062,C.navy)
    k:cord(0.012,C.iron,{0.049,0.204,0, 0.087,0.197,0, 0.09,0.081,0, 0.053,0.066,0})
end

function M.lesebrille(k)
    for s = -1, 1, 2 do
        k:rod(s*0.042,0.003,0.025, s*0.042,0.011,0.025, 0.041,C.oak,8)
        k:rod(s*0.042,0.011,0.025, s*0.042,0.013,0.025, 0.034,0x829c99,8)
        k:cord(0.004,C.oak,{s*0.079,0.01,0.031, s*0.078,0.01,-0.072, s*0.069,0.006,-0.091})
    end
    k:box(0,0.008,0.026, 0.023,0.016,0.009,C.ochre)
end

function M.zeitung(k)
    k:box(0,0.009,0, 0.372,0.018,0.254,C.paper)
    k:rod(-0.174,0.012,-0.121, -0.174,0.012,0.121, 0.012,C.cream)
    P.sheet(k,0,0.019,-0.087, 0.313,0.039,C.iron)
    P.sheet(k,-0.079,0.019,0.027, 0.137,0.118,C.blue)
    for i = 1, 7 do P.sheet(k,0.086,0.019,i*0.019-0.064, 0.143,0.008,C.iron) end
end

function M.lesezeichen(k)
    k:box(0,0.029,0, 0.161,0.044,0.219,C.paper)
    for i = 0, 1 do k:box(0,0.0035+i*0.051,0, 0.176,0.007,0.228,C.teal) end
    k:box(-0.086,0.029,0, 0.012,0.046,0.228,C.navy)
    P.sheet(k,0.008,0.059,-0.024, 0.102,0.038,C.ochre)
    k:tri(0.015,0.029,0.11, 0.046,0.008,0.171, 0.049,0.029,0.11,C.coral)
end

function M.schachbrett(k)
    k:box(0,0.013,0, 0.418,0.026,0.418,C.pine)
    for i = 0, 7 do
        for j = i%2, 7, 2 do P.sheet(k,(i-3.5)*0.048,0.027,(j-3.5)*0.048, 0.048,0.048,C.oak) end
    end
    for _, p in ipairs({{-2,2,C.cream},{1,-2,C.coal},{2,2,C.coal}}) do
        local x,z = (p[1]+0.5)*0.048,(p[2]+0.5)*0.048
        k:post(x,0.028,z, 0.019,0.039,p[3],0.009,5)
        k:ball(x,0.073,z,0.013,p[3])
    end
end

function M.butterbrot(k)
    k:box(0,0.007,0, 0.197,0.014,0.15,C.cream,5)
    k:box(0,0.028,0, 0.145,0.028,0.119,C.rope)
    k:box(0,0.049,0, 0.156,0.014,0.126,C.yellow,-7)
    k:box(0,0.067,0, 0.144,0.023,0.117,0xd5a663,4)
    for i = -1, 1 do P.sheet(k,i*0.033,0.08,0, 0.011,0.072,C.rope,-13) end
end

function M.kassenbon(k)
    P.sheet(k,0,0.004,0, 0.083,0.163,C.cream)
    for i = 1, 5 do P.sheet(k,0,0.005,i*0.017-0.086, 0.057,0.006,C.iron) end
    k:tri(-0.042,0.004,0.081, -0.042,0.039,0.115, 0.042,0.039,0.115,C.paper)
    k:tri(-0.042,0.004,0.081, 0.042,0.039,0.115, 0.042,0.004,0.081,C.paper)
end

function M.thermometer(k)
    k:box(0,0.009,0, 0.057,0.018,0.208,C.wood)
    k:rod(0,0.022,-0.088, 0,0.022,0.082, 0.006,C.tin)
    k:rod(0,0.026,-0.011, 0,0.026,0.082, 0.004,C.red)
    k:ball(0,0.025,0.081,0.012,C.red)
    for i = -3, 3 do P.sheet(k,-0.014,0.019,i*0.021, 0.014,0.005,C.iron) end
end

function M.teeaufguss(k)
    k:post(0,0,0, 0.064,0.072,C.cream,0.074)
    k:post(0,0.072,0, 0.063,0.003,0x78442b)
    k:cord(0.004,C.paper,{0,0.077,0, 0.059,0.079,0.048, 0.062,0.027,0.055})
    k:box(0.065,0.025,0.062, 0.039,0.037,0.005,C.yellow,37)
    k:cord(0.009,C.cream,{-0.064,0.065,0, -0.106,0.058,0, -0.098,0.031,0, -0.061,0.027,0})
end

function M.skatblatt(k)
    for i = 1, 3 do
        local x, a = (i-2)*0.052,(i-2)*17
        P.sheet(k,x,0.003*i,0, 0.073,0.112,C.cream,a)
        P.sheet(k,x,0.003*i+0.001,0, 0.027,0.027,i == 2 and C.coal or C.red,a+45)
    end
end

return M
