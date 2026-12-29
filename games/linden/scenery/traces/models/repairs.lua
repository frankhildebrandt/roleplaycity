local P = require("games.linden.scenery.traces.paint")
local Materials = require("games.linden.scenery.materials")
local M = {}
local seam, clay = 0x645e54, 0xa6644b
local filler, fresh = Materials.concrete + 0x8c877c, Materials.concrete + 0xb9ae9d

function M.teerflicken(k)
    local edge = {1,1.08,1.16,0.91,0.83,1.06,1.03,1.11,0.99,0.75,1,1.17,0.97,1.22,0.86,0.91}
    P.spot(k,0,0.005,0, 0.537,0.343,Materials.asphalt+0x242323,edge)
    P.spot(k,0,0.007,0, 0.503,0.321,Materials.road+0x303030,edge)
    for i = 1, 7 do
        P.sheet(k,math.sin(i*2)*0.396,0.009,math.sin(i*1.19)*0.171, 0.027+i%3*0.011,0.019,0x55514a,i*11)
    end
end

function M.ziegelersatz(k)
    P.sheet(k,0,0.005,0, 0.51,0.257,seam)
    for i = -1, 1, 2 do
        P.sheet(k,i*0.121,0.007,-0.059, 0.232,0.104,clay)
        P.sheet(k,i*0.181,0.007,0.059, 0.11,0.106,0x93604c)
    end
    P.sheet(k,0,0.007,0.059, 0.232,0.106,0xc58263)
end

function M.plattentausch(k)
    P.sheet(k,0,0.005,0, 1,0.625,filler)
    P.sheet(k,-0.244,0.007,0, 0.474,0.598,Materials.concrete+0xbdb6a9)
    P.sheet(k,0.244,0.007,0, 0.474,0.598,Materials.concrete+0xd1c7b5)
    k:tri(0.481,0.009,0.299, 0.481,0.009,0.191, 0.39,0.009,0.299,seam)
end

function M.kabelschlitz(k)
    P.sheet(k,0,0.005,0, 1.65,0.23,seam)
    P.sheet(k,0,0.007,0, 1.628,0.174,filler)
    for i = -1, 1, 2 do
        P.sheet(k,i*0.66,0.008,0, 0.056,0.186,0xbfb5a1)
        P.sheet(k,i*0.66,0.009,0, 0.13,0.051,0x887869)
    end
end

function M.nahtverguss(k)
    P.stroke(k,0.006,0.054,seam, {-0.77,-0.21, -0.5,-0.17, -0.28,0.13, 0.28,0.13, 0.46,-0.06, 0.83,0.01})
    for i = -1, 1 do P.sheet(k,i*0.127,0.008,0.13, 0.03,0.217,filler) end
end

function M.setzsteinbogen(k)
    for i = -3, 3 do
        local a = i*0.238
        P.sheet(k,math.sin(a)*0.63,0.007,math.cos(a)*0.63-0.52, 0.125,0.153,i%2 == 0 and clay or 0x845d4c,math.deg(a))
    end
    P.sheet(k,0,0.006,-0.078, 0.21,0.197,0xaa876d)
end

function M.stopfbeton(k)
    P.spot(k,0.13,0.006,0.046, 0.369,0.24,filler,{1,1.2,0.79,1.08,1.4,1.0,0.9,1.1})
    P.sheet(k,-0.26,0.006,0.105, 0.471,0.296,filler)
    for i = 0, 3 do P.sheet(k,-0.36,0.008,i*0.056, 0.176,0.013,fresh,-16) end
end

function M.eisenklammer(k)
    P.stroke(k,0.005,0.028,seam, {-0.43,0, -0.19,0.04, 0.07,-0.03, 0.38,0.07})
    for s = -1, 1, 2 do
        k:box(s*0.16,0.006,0.01, 0.052,0.012,0.263,0x645749,s*12)
        for t = -1, 1, 2 do k:post(s*(0.16+t*0.021),0.012,0.01+t*0.099, 0.017,0.008,0x8b8170) end
    end
end

function M.abdeckblech(k)
    k:box(0,0.005,0, 0.81,0.01,0.52,0x686f6b)
    for i = -3, 3 do P.sheet(k,i*0.089,0.012,0, 0.023,0.39,0x7d8179) end
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do k:post(s*0.363,0.01,t*0.213, 0.022,0.009,0x444b48,0.017,6) end
    end
end

function M.schieberdeckel(k)
    k:post(0,0,0, 0.189,0.012,0x4c4943,0.186,12)
    k:post(0,0.012,0, 0.158,0.006,0x737973,0.158,12)
    P.sheet(k,0,0.019,0, 0.065,0.064,0x383c39)
    for s = -1, 1, 2 do P.sheet(k,s*0.09,0.019,0, 0.029,0.117,0x555853) end
end

function M.falschesformat(k)
    P.sheet(k,0,0.006,0, 0.693,0.249,seam)
    for i = -2, 1 do P.sheet(k,i*0.142+0.011,0.008,0, 0.132,0.229,fresh) end
    P.sheet(k,0.276,0.008,-0.064, 0.101,0.101,clay)
    P.sheet(k,0.276,0.008,0.061, 0.101,0.102,0x95513d)
end

function M.messnagel(k)
    P.sheet(k,0,0.006,0, 0.381,0.024,0xc9954f,38)
    P.sheet(k,0,0.006,0, 0.271,0.026,0xc9954f,-52)
    k:post(0,0,0, 0.048,0.015,0x937046,0.034,6)
    k:post(0,0.015,0, 0.015,0.007,0xdaad5a)
end

function M.alterpfosten(k)
    P.sheet(k,0,0.005,0, 0.283,0.281,0x8a6c58)
    k:box(0,0.008,0, 0.235,0.016,0.231,0x855338)
    P.sheet(k,0,0.019,0, 0.117,0.125,0x544238)
    P.sheet(k,0,0.021,0, 0.09,0.101,0xa18e78)
    for s = -1, 1, 2 do k:post(s*0.082,0.016,s*0.078, 0.02,0.021,0x68422b,0.017,6) end
end

return M
