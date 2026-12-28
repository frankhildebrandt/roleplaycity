local P = require("games.linden.scenery.traces.paint")
local C = require("games.linden.scenery.traces.palette")
local M = {}

function M.tauraute(k)
    for i = -2, 2 do
        local x, z = i*0.153, i*0.119
        local u, v = 0.459-math.abs(x), 0.357-math.abs(z)
        P.stroke(k,0.009,0.014,C.teal, {x-u,z+v, x+u,z-v})
        P.stroke(k,0.011,0.014,C.teal, {x-u,-z-v, x+u,-z+v})
    end
    for s = -1, 1, 2 do
        k:rod(-0.459,0.017,s*0.357, 0.459,0.017,s*0.357, 0.017,C.rope,4)
        k:rod(0.459*s,0.017,-0.357, 0.459*s,0.017,0.357, 0.017,C.rope,4)
    end
end

function M.tauschnecke(k)
    local x, z = 0.062, 0
    for i = 1, 27 do
        local a, r = i*math.pi/5, 0.062+i*0.009
        local u, v = r*math.cos(a),r*math.sin(a)
        k:rod(x,0.033,z, u,0.033,v, 0.033,C.rope,4)
        x, z = u, v
    end
    k:rod(x,0.033,z, 0.41,0.033,-0.313, 0.033,C.rope,4)
end

function M.achterleine(k)
    local x, z = 0, 0
    for i = 1, 16 do
        local a = i*math.pi/8
        local u, v = 0.39*math.sin(a),0.168*math.sin(2*a)
        local y = i == 8 and 0.078 or 0.026
        k:rod(x,i == 9 and 0.078 or 0.026,z, u,y,v, 0.026,C.teal,4)
        x, z = u, v
    end
    k:cord(0.024,C.teal,{0,0.026,0, -0.251,0.026,-0.204, -0.518,0.026,-0.162})
end

function M.korkleine(k)
    local x, z = -0.613, 0
    for i = 1, 7 do
        local u, v = x+0.176,math.sin(i*1.3)*0.119
        k:rod(x,0.042,z, u,0.042,v, 0.012,C.oak,4)
        if i ~= 4 then k:rod(x,0.042,z, (x+u)/2,0.042,(z+v)/2, 0.042,i%3 == 0 and C.red or C.rope,6) end
        x, z = u, v
    end
end

function M.netzrolle(k)
    k:rod(-0.463,0.126,0, 0.463,0.126,0, 0.124,C.teal,8)
    for i = -4, 4 do
        local x = i*0.097
        for s = -1, 1, 2 do
            k:rod(x-0.044*s,0.126,0.128, x,0.217,0.091, 0.008,C.mint,3)
            k:rod(x,0.217,0.091, x+0.044*s,0.255,0, 0.008,C.mint,3)
        end
    end
    for s = -1, 1, 2 do k:rod(s*0.286,0.126,0, s*0.332,0.126,0, 0.126,C.rope,8) end
end

function M.spleiss(k)
    k:rod(-0.471,0.042,0, 0.14,0.042,0, 0.042,C.rope,6)
    k:rod(0.072,0.043,0, 0.159,0.043,0, 0.043,C.red,6)
    for i = -1, 1 do
        k:cord(0.015,i == 0 and C.paper or C.rope,
               {0.157,0.042,0, 0.261,0.016,i*0.047, 0.346,0.016,i*0.042, 0.451-i*0.037,0.015,i*0.129})
    end
end

function M.takelblock(k)
    k:post(0,0,0, 0.132,0.036,C.wood,0.132,8)
    k:post(0,0.036,0, 0.111,0.067,C.coal)
    k:post(0,0.103,0, 0.132,0.036,C.wood)
    k:box(0,0.144,-0.031, 0.041,0.022,0.31,C.iron)
    k:post(0,0.155,0, 0.026,0.019,C.zinc,0.026,6)
    k:loop(0,0.108,-0.213, 0.051,0.074,0.018,C.zinc)
    k:box(0,0.084,-0.154, 0.041,0.14,0.041,C.iron)
end

function M.schaekel(k)
    k:cord(0.022,C.zinc,{-0.071,0.026,0.078, -0.086,0.026,-0.04, -0.048,0.026,-0.093,
                      0.042,0.026,-0.093, 0.081,0.026,-0.043, 0.071,0.026,0.078})
    k:rod(-0.108,0.026,0.078, 0.117,0.026,0.078, 0.025,C.rust,6)
    k:box(0.124,0.029,0.078, 0.021,0.058,0.091,C.red)
end

function M.klampe(k)
    k:box(0,0.023,0, 0.367,0.046,0.179,C.iron)
    for s = -1, 1, 2 do
        k:rod(0.097*s,0.034,0, 0.084*s,0.141,0, 0.044,C.zinc,6)
        k:tube(0,0.141,0, s*0.291,0.164,0, 0.044,0.023,7,C.zinc)
    end
    k:loop(0,0.084,0, 0.159,0.078,0.023,C.rope)
end

function M.leinenhaspel(k)
    for s = -1, 1, 2 do
        k:box(s*0.142,0.031,0, 0.047,0.062,0.31,C.wood)
        k:box(0,0.031,s*0.089, 0.243,0.046,0.033,C.pine)
    end
    for i = -3, 3 do k:rod(-0.191,0.077,i*0.024, 0.191,0.077,i*0.024, 0.013,C.rope,4) end
    k:box(0,0.096,0, 0.039,0.014,0.199,C.navy)
end

function M.netznadel(k)
    k:box(0,0.009,0.034, 0.041,0.018,0.259,C.yellow)
    k:tri(-0.021,0.018,-0.094, 0.021,0.018,-0.094, 0,0.013,-0.18,C.ochre)
    for s = -1, 1, 2 do k:box(s*0.023,0.011,0.165, 0.015,0.022,0.058,C.ochre) end
    for i = 1, 4 do k:box(0,0.014,-0.041+i*0.019, 0.059,0.028,0.017,C.teal) end
end

function M.knotenprobe(k)
    k:cord(0.023,C.cream,{-0.32,0.023,0.128, -0.077,0.023,0.084, 0.114,0.067,0.026,
                       0.108,0.023,-0.077, -0.182,0.023,-0.127, -0.363,0.023,-0.037})
    k:cord(0.02,C.coral,{0.391,0.022,-0.074, 0.169,0.024,-0.115, -0.061,0.069,-0.075,
                      -0.042,0.024,0.136, 0.087,0.024,0.159, 0.262,0.022,0.089})
end

function M.netzflicken(k)
    for i = -2, 2 do
        P.sheet(k,0.104*i,0.007,0, 0.013,0.461,C.navy)
        P.sheet(k,0,0.008,0.105*i, 0.457,0.012,C.teal)
    end
    P.stroke(k,0.009,0.017,C.ochre, {-0.21,0.105, -0.106,0, 0,0.105, 0.104,0, 0.204,0.108})
    for i = -1, 1 do k:ball(i*0.105,0.021,0.105, 0.021,C.rope) end
end

return M
