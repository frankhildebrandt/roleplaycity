local face = require("games.linden.scenery.traces.paint").face
local C = require("games.linden.scenery.traces.palette")
local M = {}

function M.rostfahne(k)
    k:tri(-0.109,0.64,0.005, -0.084,0.078,0.005, 0.027,0.669,0.005,C.rust)
    k:tri(-0.014,0.623,0.006, 0.048,0,0.006, 0.099,0.604,0.006,0xa05d39)
    k:rod(0,0.603,0.007, 0,0.603,0.039, 0.078,0x793f2c,6)
    k:rod(0,0.603,0.039, 0,0.603,0.062, 0.037,C.iron,6)
end

function M.abplatzung(k)
    k:tri(-0.374,0.107,0.005, 0.293,0.031,0.005, -0.11,0.385,0.005,0x856856)
    k:tri(-0.148,0.328,0.005, 0.293,0.031,0.005, 0.352,0.221,0.005,0x856856)
    face(k,-0.142,0.151,0.007, 0.208,0.074,C.clay)
    face(k,0.084,0.151,0.007, 0.217,0.074,0xb36a52)
    face(k,-0.034,0.241,0.007, 0.216,0.072,C.rust)
    k:tri(-0.344,0,0.005, -0.227,0.052,0.005, -0.388,0.067,0.005,0x897766)
end

function M.rissanker(k)
    for i = 1, 5 do
        face(k,i%2*0.058-0.032,0.116+(i-1)*0.197,0.005, 0.029,0.231,C.iron,i%2 == 0 and 24 or -16)
    end
    for s = -1, 1, 2 do
        face(k,0,0.538+s*0.207,0.008, 0.41,0.06,0x675a4b,s*8)
        k:rod(0.135*s,0.558+s*0.207,0.008, 0.135*s,0.558+s*0.207,0.033, 0.024,C.rust,6)
    end
end

function M.rostnaht(k)
    face(k,0,0.408,0.005, 0.043,0.816,0x754130)
    for i = 0, 3 do
        local y = 0.185+i*0.19
        k:tri(0.009,y-0.172,0.006, 0.042+i*0.028,y,0.006, -0.074,y,0.006,C.rust)
        face(k,0,y,0.008, 0.041,0.036,0x6a4832,45)
    end
end

function M.grauschleier(k)
    local x, y = -0.544, 0.019
    for i, h in ipairs({0.037,0.079,0.068,0.131,0.115,0.083,0.086,0.048,0.027,0.011}) do
        local u = x + 0.11
        k:tri(x,0,0.005, u,0,0.005, u,h,0.005,0x998365)
        k:tri(x,0,0.005, u,h,0.005, x,y,0.005,0x998365)
        if i%3 ~= 0 then face(k,x+0.013,y+0.019,0.006, 0.052,0.013,0xaa9574,i*9-38) end
        x, y = u, h
    end
    face(k,-0.08,0.013,0.008, 0.81,0.026,0x776b52)
end

function M.wellensticker(k)
    k:rod(0,0.116,0.003, 0,0.116,0.006, 0.115,C.cream,12)
    k:rod(0,0.116,0.006, 0,0.116,0.009, 0.096,C.teal,12)
    for i = -1, 1 do face(k,i*0.047,0.118,0.011, 0.059,0.022,C.mint,i == 0 and -23 or 23) end
end

function M.papierboot(k)
    k:tri(-0.153,0.086,0.005, 0.044,0,0.005, 0.159,0.086,0.005,C.cream)
    k:tri(-0.071,0.086,0.005, 0.092,0.086,0.005, 0,0.172,0.005,C.coral)
    k:tri(-0.071,0.086,0.007, 0,0.086,0.007, 0,0.172,0.007,C.ochre)
end

function M.kleberand(k)
    face(k,0,0.192,0.005, 0.321,0.024,0xc3ac84)
    face(k,-0.148,0.114,0.005, 0.025,0.133,0xc3ac84)
    face(k,0.146,0.082,0.005, 0.029,0.151,0xb29b7a)
    k:tri(-0.145,0.18,0.007, 0.128,0.033,0.007, 0.145,0.179,0.007,C.paper)
    face(k,0.066,0.145,0.009, 0.104,0.025,C.violet)
end

function M.inventarmarke(k)
    face(k,0,0.076,0.005, 0.26,0.152,C.tin)
    for i = 1, 8 do face(k,-0.107+i*0.018,0.08,0.008, i%3 == 0 and 0.013 or 0.006,0.073,C.coal) end
    face(k,0.085,0.075,0.008, 0.046,0.095,C.red)
end

function M.sternaufkleber(k)
    for i = 0, 5 do
        local a = i*math.pi/3
        local x, y = math.cos(a), math.sin(a)
        k:tri(-y*0.035,0.132+x*0.035,0.006, y*0.035,0.132-x*0.035,0.006,
              0.136*x,0.132+0.136*y,0.006,C.ochre)
    end
    k:rod(0,0.132,0.007, 0,0.132,0.011, 0.049,C.red,8)
end

function M.farbprobe(k)
    for i = 1, 3 do
        face(k,i*0.112-0.228,0.155,0.005, 0.102,0.301,C.cream)
        face(k,i*0.112-0.228,0.184,0.007, 0.093,0.193,({C.mint,C.teal,C.navy})[i])
    end
    face(k,0,0.032,0.009, 0.278,0.037,C.paper,-4)
end

function M.blechflicken(k)
    k:box(0,0.219,0.014, 0.592,0.438,0.028,0x767f77)
    k:box(-0.107,0.511,0.014, 0.378,0.146,0.028,0x767f77)
    for _, p in ipairs({{-0.24,0.524},{0.035,0.524},{0.248,0.38},{0.248,0.057},{-0.24,0.057}}) do
        k:rod(p[1],p[2],0.028, p[1],p[2],0.042, 0.022,C.rust,6)
    end
    face(k,0.123,0.242,0.03, 0.23,0.036,C.zinc,27)
end

function M.ausgeblichen(k)
    face(k,0,0.17,0.005, 0.518,0.34,0xbc9472)
    face(k,-0.099,0.19,0.008, 0.247,0.211,0xcba986)
    for i = 1, 3 do face(k,0.126,0.32-i*0.062,0.007, 0.159,0.017,C.paper) end
    k:tri(-0.259,0,0.011, 0.148,0,0.011, -0.259,0.183,0.011,0xd3c09d)
end

return M
