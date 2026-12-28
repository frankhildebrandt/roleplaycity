local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local M = {}

local function bloom(k, x, y, z, h, shade)
    k:rod(x,y,z, x+0.021,y+h,z, 0.008,C.moss,4)
    k:ball(x+0.021,y+h,z, 0.057,shade,0.049)
    k:ball(x+0.018,y+h+0.031,z+0.029, 0.027,C.yellow)
end

function M.stranddistel(k)
    Parts.pot(k,0,0,0, 0.177,0.216,C.clay)
    for i = 1, 5 do
        local x, z = math.sin(i*1.257),math.cos(i*1.257)
        local y = 0.379+0.074*(i%3)
        k:tube(x*0.042,0.219,z*0.042, x*0.233,y,z*0.233, 0.043,0,4,C.moss)
    end
    bloom(k,0,0.224,0,0.458,0x645785)
end

function M.windrad(k)
    k:post(0,0,0, 0.031,0.956,C.wood,0.024,6)
    for i = 1, 4 do
        local a = i*math.pi/2
        local x, y = math.cos(a),math.sin(a)
        local u, v = 0.191*x,0.953+0.191*y
        local w, h = u-0.113*y,v+0.113*x
        local color = ({C.coral,C.yellow,C.mint,C.blue})[i]
        k:tri(0,0.953,0.038, u,v,0.044, w,h,0.09,color)
        k:tri(w,h,0.09, u,v,0.044, 0,0.953,0.038,color)
    end
    k:rod(0,0.953,0, 0,0.953,0.094, 0.033,C.ochre,6)
end

function M.regenfass(k)
    k:post(0,0,0, 0.268,0.716,0x3c6961,0.298,10)
    k:post(0,0.716,0, 0.311,0.045,C.teal,0.311,10)
    k:post(0,0.761,0, 0.279,0.002,0x526862,0.279,10)
    k:cord(0.026,C.zinc,{0,0.161,0.263, 0,0.161,0.358, 0,0.105,0.358})
    k:box(0,0.208,0.316, 0.11,0.019,0.029,C.red)
    k:post(0,0.161,0.316, 0.012,0.047,C.zinc)
end

function M.saatreihe(k)
    Parts.tray(k,0,0,0, 0.721,0.163,0.318,C.wood)
    k:box(0,0.083,0, 0.676,0.124,0.273,C.earth)
    for i = -2, 2 do
        for s = -1, 1, 2 do
            k:tube(i*0.131,0.145,0, i*0.131+s*0.043,0.213+i%2*0.039,0.061*s,
                   0.019,0,4,s == 1 and C.moss or 0x829c55)
        end
    end
    k:box(-0.219,0.241,-0.099, 0.025,0.192,0.015,C.pine)
    k:box(-0.219,0.326,-0.083, 0.148,0.071,0.018,C.cream)
end

function M.nistkasten(k)
    k:box(0,0.553,0, 0.073,1.106,0.073,C.oak)
    k:box(0,1.247,0, 0.28,0.282,0.236,C.wood)
    k:rod(0,1.277,0.118, 0,1.277,0.122, 0.051,C.coal,9)
    k:rod(0,1.171,0.118, 0,1.171,0.201, 0.014,C.pine)
    k:box(0,1.412,0, 0.373,0.048,0.336,C.teal)
end

function M.rosenspalier(k)
    for s = -1, 1, 2 do k:box(s*0.361,0.771,0, 0.046,1.542,0.046,C.wood) end
    for i = 1, 5 do k:box(0,i*0.26+0.082,0.031, 0.761,0.034,0.02,C.pine) end
    k:cord(0.021,C.moss,{-0.173,0.014,0.07, 0.171,0.524,0.07, -0.162,0.897,0.07, 0.213,1.414,0.07})
    for i = 1, 5 do
        local x = math.sin(i*2.9)*0.178
        k:ball(x,i*0.267,0.092,0.124,C.moss,0.091)
        k:ball(x+0.069,i*0.267+0.04,0.156,0.069,i%2 == 0 and C.rose or C.coral)
    end
end

function M.muschelschale(k)
    k:post(0,0,0, 0.102,0.086,C.stone,0.19,9)
    k:post(0,0.086,0, 0.151,0.005,0xa08c70,0.151,9)
    for i = -1, 1 do
        k:ball(i*0.081,0.103,0.026*i,0.052,i == 0 and C.coral or C.cream,0.026)
    end
end

function M.kuestentopf(k)
    k:post(0,0,0, 0.159,0.119,C.blue,0.182)
    k:post(0,0.119,0, 0.182,0.066,C.cream,0.204)
    k:post(0,0.185,0, 0.204,0.081,C.blue,0.211)
    k:post(0,0.266,0, 0.192,0.007,C.earth)
    for i = -1, 1 do bloom(k,i*0.109,0.273,0.052*i,0.214+(i%2)*0.146,C.cream) end
end

function M.rosmarin(k)
    Parts.pot(k,0,0,0, 0.116,0.164,0xc5784f)
    for i = -2, 2 do
        local x, z = i*0.064, (i%2-0.5)*0.116
        k:tube(0,0.168,0, x,0.52-0.057*math.abs(i),z, 0.047,0.011,4,0x516f4a)
        k:tube(x/2,0.264,z/2, x+0.054,0.339,z+0.039, 0.024,0,4,0x77905e)
    end
end

function M.blumentreppe(k)
    for i = 0, 2 do
        local x = (i-1)*0.284
        k:box(x,0.081*(i+1),0, 0.279,0.162*(i+1),0.283,C.wood)
        Parts.pot(k,x,0.162*(i+1),0, 0.099,0.118,C.clay)
        k:ball(x,0.162*(i+1)+0.155,0, 0.106,C.moss,0.064)
        k:ball(x+0.023,0.162*(i+1)+0.219,0,0.052,C.rose)
    end
end

function M.steinlaterne(k)
    k:post(0,0,0, 0.182,0.107,C.stone,0.114,6)
    k:post(0,0.107,0, 0.071,0.344,C.stone,0.055,6)
    k:box(0,0.48,0, 0.281,0.058,0.281,C.stone)
    k:box(0,0.596,0, 0.119,0.176,0.119,C.ochre)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do k:box(s*0.094,0.596,t*0.094, 0.036,0.176,0.036,C.stone) end
    end
    k:post(0,0.684,0, 0.242,0.146,C.iron,0.038,4)
end

function M.vogelbad(k)
    k:post(0,0,0, 0.17,0.094,C.stone,0.131,8)
    k:post(0,0.094,0, 0.111,0.426,C.stone,0.079,8)
    k:post(0,0.52,0, 0.112,0.144,C.stone,0.298,11)
    k:post(0,0.664,0, 0.259,0.003,0x779597,0.259,11)
    k:ball(0.099,0.679,-0.124,0.069,0x817561,0.034)
end

function M.gezeitenbeet(k)
    Parts.tray(k,0,0,0, 0.869,0.17,0.456,C.oak)
    k:box(0,0.082,0, 0.827,0.122,0.414,0xccb58b)
    for i = -1, 1 do
        k:ball(i*0.237,0.17,-0.089,0.111,0x867d6a,0.083)
        for t = -1, 1 do k:tube(i*0.239,0.14,0.063, i*0.239+t*0.084,0.41+t*0.037,0.114,
                              0.031,0,4,0x94a259) end
    end
end

return M
