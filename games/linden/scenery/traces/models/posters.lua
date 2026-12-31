local bevel = require("games.linden.scenery.city.bevel")
local face = require("games.linden.scenery.traces.paint").face
local C = require("games.linden.scenery.traces.palette")
local M = {}

local function printLines(k, x, y, w, n, color)
    for i = 1, n do face(k,x,y-i*0.033,0.012, w*(i == n and 0.62 or 1),0.013,color) end
end

-- Join a pasted seam to a ragged free edge. A loose flap bends out from the same seam.
local function hem(k, y, z, color, edge)
    local x, v, w = edge[1], edge[2], edge[3]
    for i = 4, #edge, 3 do
        local u, a, b = edge[i], edge[i+1], edge[i+2]
        k:tri(x,v,w, u,a,b, u,y,z, color)
        k:tri(x,v,w, u,y,z, x,y,z, color)
        x, v, w = u, a, b
    end
end

-- Only the printed side of a disc is visible on the paper.
local function disc(k, x,y,z, r,color,sides)
    local u, v = x+r,y
    for i = 1, sides do
        local a = i*math.pi*2/sides
        local tx, ty = x+r*math.cos(a),y+r*math.sin(a)
        k:tri(x,y,z, u,v,z, tx,ty,z,color)
        u, v = tx, ty
    end
end

-- A rabbit made by hand in the projector beam. The tear uncovers last week's red print.
function M.schattenspiel(k)
    k:tri(-0.253,0,0.004, 0.198,0.08,0.004, -0.247,0.27,0.004,C.clay)
    face(k,-0.156,0.078,0.005, 0.134,0.021,C.paper,10)
    face(k,0,0.469,0.006, 0.534,0.614,C.navy)
    hem(k,0.162,0.006,C.navy,{
        -0.267,0.121,0.006, -0.18,0.083,0.006, -0.166,0.117,0.006, -0.135,0.101,0.006,
        -0.069,0.143,0.006, 0.034,0.089,0.006, 0.048,0.113,0.006, 0.129,0.068,0.006,
        0.181,0.072,0.006, 0.267,0.147,0.006,
    })
    k:tri(0.181,0.072,0.006, 0.267,0.147,0.006, 0.186,0.132,0.052,C.paper)
    disc(k,0,0.479,0.008,0.216,C.cream,18)
    local shadow = 0x221f2a
    local left, right, bottom = -0.232, -0.078, 0.167
    for _, row in ipairs({{-0.128,0.019,0.327},{-0.13,0.061,0.364},{-0.104,0.054,0.398},
                          {-0.103,0.159,0.429},{-0.083,0.174,0.458},{-0.059,0.091,0.538},
                          {-0.021,0.038,0.551}}) do
        local l, r, h = unpack(row)
        k:tri(left,bottom,0.01, right,bottom,0.01, r,h,0.01,shadow)
        k:tri(left,bottom,0.01, r,h,0.01, l,h,0.01,shadow)
        left, right, bottom = l, r, h
    end
    k:tri(-0.124,0.454,0.011, -0.03,0.498,0.011, -0.161,0.627,0.011,shadow)
    k:tri(-0.124,0.454,0.011, -0.161,0.627,0.011, -0.182,0.598,0.011,shadow)
    k:tri(-0.031,0.52,0.011, 0.018,0.531,0.011, -0.041,0.675,0.011,shadow)
    k:tri(-0.031,0.52,0.011, -0.041,0.675,0.011, -0.069,0.651,0.011,shadow)
    face(k,0.071,0.482,0.012, 0.022,0.024,C.cream,28)
    face(k,-0.111,0.239,0.012, 0.15,0.023,C.coral,-31)
    face(k,-0.191,0.728,0.009, 0.142,0.042,C.paper,31)
end

function M.regattaplakat(k)
    face(k,0,0.38,0.005, 0.54,0.76,C.paper)
    face(k,0,0.41,0.007, 0.475,0.52,C.navy)
    k:tri(-0.2,0.31,0.009, -0.02,0.31,0.009, -0.02,0.64,0.009,C.cream)
    k:tri(0.01,0.31,0.009, 0.18,0.31,0.009, 0.01,0.53,0.009,C.coral)
    k:tri(-0.21,0.277,0.009, 0.12,0.202,0.009, 0.21,0.277,0.009,C.mint)
    printLines(k,0,0.132,0.39,2,C.navy)
end

-- The remaining phone strips bend out in the rain. Only stubs are left in two gaps.
function M.abrisszettel(k)
    face(k,0,0.293,0.004, 0.361,0.376,C.cream)
    face(k,0,0.418,0.007, 0.273,0.051,C.teal)
    printLines(k,0,0.366,0.289,5,C.iron)
    for _, tab in ipairs({{-4,0.006,0.009},{-3,0,0.012},{-1,0.025,0.046},
                          {0,0.004,0.017},{3,0.012,0.023},{4,0.003,0.007}}) do
        local x, y, z = tab[1]*0.04, tab[2], tab[3]
        hem(k,0.105,0.004,C.paper,{x-0.017,y,z, x+0.017,y,z})
        hem(k,0.105,0.006,C.iron,{x-0.004,y,z+0.002, x+0.004,y,z+0.002})
    end
    k:tri(-0.097,0.105,0.004, -0.086,0.08,0.013, -0.063,0.105,0.004,C.paper)
    k:tri(0.023,0.105,0.004, 0.079,0.09,0.009, 0.097,0.105,0.004,C.paper)
end

-- A used record peeks out of an open carton.
function M.flohmarkt(k)
    face(k,0,0.28,0.004, 0.41,0.56,C.ochre)
    face(k,0,0.464,0.005, 0.31,0.066,C.rust,-5)
    disc(k,-0.028,0.335,0.006,0.118,C.coal,12)
    disc(k,-0.028,0.335,0.007,0.044,C.coral,8)
    face(k,-0.028,0.335,0.008, 0.019,0.019,C.cream,28)
    face(k,0,0.237,0.009, 0.291,0.119,C.cream)
    for s = -1, 1, 2 do
        face(k,s*0.106,0.334,0.01, 0.14,0.037,C.cream,s*33)
        face(k,s*0.085,0.237,0.011, 0.016,0.119,C.wood)
    end
    printLines(k,0,0.15,0.272,3,C.rust)
end

-- A lighthouse projects its own beam back into the film strip.
function M.kinobogen(k)
    face(k,0,0.483,0.004, 0.58,0.858,C.violet)
    hem(k,0.054,0.004,C.violet,{
        -0.29,0.008,0.029, -0.207,0,0.006, -0.133,0.028,0.004,
        -0.091,0.004,0.004, 0.225,0.007,0.004, 0.29,0.036,0.004,
    })
    face(k,-0.139,0.51,0.008, 0.113,0.648,C.coal,9)
    for i = 1, 7 do face(k,-0.081-i*0.014,0.149+i*0.089,0.011, 0.07,0.047,C.cream,9) end
    k:tri(-0.031,0.29,0.009, 0.246,0.19,0.009, 0.246,0.71,0.009,C.rose)
    k:tri(-0.072,0.537,0.01, 0.154,0.451,0.01, -0.079,0.668,0.01,C.cream)
    k:tri(0.035,0.254,0.01, 0.246,0.19,0.01, 0.182,0.329,0.01,C.coal)
    face(k,0.155,0.351,0.011, 0.051,0.19,C.coal)
    face(k,0.155,0.454,0.012, 0.064,0.04,C.cream)
    k:tri(0.092,0.474,0.012, 0.219,0.474,0.012, 0.146,0.527,0.012,C.coal)
    printLines(k,0.035,0.174,0.373,4,C.cream)
end

function M.fischwoche(k)
    face(k,0,0.261,0.005, 0.601,0.522,C.mint)
    for i = -1, 1 do
        face(k,0,0.212+i*0.094,0.008, 0.47,0.019,C.teal,5)
        k:tri(0.029*i,0.221+i*0.094,0.011, 0.164,0.241+i*0.094,0.011, 0.11,0.299+i*0.094,0.011,C.cream)
    end
    face(k,-0.047,0.44,0.009, 0.405,0.061,C.navy)
    face(k,0.195,0.065,0.009, 0.129,0.052,C.coral,-11)
end

function M.sonnenangebot(k)
    face(k,0,0.313,0.005, 0.455,0.626,C.cream)
    face(k,0,0.374,0.007, 0.409,0.44,C.coral)
    k:rod(0,0.37,0.008, 0,0.37,0.012, 0.096,C.yellow,10)
    for i = 1, 9 do
        local a = i*math.pi/4.5
        face(k,0.145*math.cos(a),0.37+0.145*math.sin(a),0.011, 0.046,0.016,C.paper,i*40)
    end
    printLines(k,0,0.135,0.373,3,C.rust)
end

function M.notizzettel(k)
    face(k,0,0.12,0.005, 0.192,0.22,0xe6cc72,6)
    face(k,0.015,0.148,0.008, 0.101,0.019,C.iron,-18)
    face(k,-0.009,0.091,0.008, 0.132,0.014,C.iron,8)
    face(k,-0.041,0.213,0.011, 0.097,0.039,C.paper,-9)
end

-- Old ochre and teal inks show through where the bottom sheet has been torn away.
function M.druckreste(k)
    k:tri(-0.326,0.03,0.004, -0.12,0.08,0.004, -0.326,0.638,0.004,C.clay)
    face(k,-0.254,0.259,0.006, 0.053,0.25,C.ochre,8)
    hem(k,0.638,0.007,C.paper,{
        -0.327,0.472,0.007, -0.271,0.489,0.007, -0.224,0.353,0.021, -0.196,0.403,0.031,
        -0.162,0.383,0.007, -0.133,0.445,0.007, -0.049,0.483,0.007, -0.036,0.521,0.007,
        0.037,0.51,0.007, 0.091,0.579,0.007, 0.24,0.627,0.007,
    })
    k:tri(-0.152,0.584,0.009, -0.127,0.478,0.009, 0.093,0.584,0.009,C.teal)
    face(k,-0.02,0.602,0.009, 0.248,0.015,C.teal)
    k:tri(0.126,0,0.005, 0.296,0,0.005, 0.296,0.251,0.005,C.cream)
    k:tri(0.194,0.029,0.008, 0.272,0.029,0.008, 0.272,0.143,0.008,C.teal)
end

function M.fahrplanrest(k)
    face(k,0,0.346,0.005, 0.416,0.592,C.paper)
    face(k,0,0.576,0.007, 0.369,0.076,C.blue)
    for i = -1, 1 do printLines(k,i*0.116,0.51,0.088,10,C.iron) end
    k:tri(-0.208,0.05,0.006, 0.045,0,0.085, 0.208,0.05,0.006,C.cream)
end

function M.klebezettel(k)
    face(k,0,0.145,0.005, 0.392,0.29,C.cream)
    printLines(k,-0.014,0.256,0.26,4,C.navy)
    face(k,-0.17,0.238,0.009, 0.154,0.05,C.paper,43)
    face(k,0.174,0.064,0.009, 0.133,0.046,C.paper,45)
    k:tri(-0.196,0.002,0.007, -0.078,0.002,0.007, -0.151,0.081,0.046,C.paper)
end

-- The roaster redraws the cup by hand. Yesterday's last price still shows through.
function M.wochenkarte(k)
    local slate = 0x35463d
    bevel(k,0,0.343,0.007, 0.342,0.686,0.014,C.oak,0.004)
    face(k,0,0.352,0.016, 0.303,0.612,slate)
    k:tri(0.083,0.682,0.016, 0.159,0.673,0.016, 0.167,0.682,0.016,C.pine)
    k:tri(-0.167,0.059,0.016, -0.158,0.092,0.016, -0.167,0.178,0.016,C.wood)
    face(k,0.066,0.516,0.018, 0.061,0.052,C.cream,13)
    face(k,0.071,0.517,0.02, 0.031,0.026,slate,17)
    k:tri(-0.094,0.556,0.021, -0.059,0.464,0.021, 0.026,0.464,0.021,C.cream)
    k:tri(-0.094,0.556,0.021, 0.026,0.464,0.021, 0.057,0.551,0.021,C.cream)
    face(k,-0.018,0.54,0.023, 0.12,0.012,0x714832,-2)
    face(k,-0.008,0.45,0.02, 0.203,0.011,C.yellow,1)
    for _, x in ipairs({-0.045,0.009}) do
        k:tri(x,0.567,0.018, x+0.013,0.598,0.018, x-0.015,0.635,0.018,C.paper)
    end
    face(k,0.072,0.127,0.017, 0.132,0.044,0x526054,-9)
    for i, w in ipairs({0.152,0.098,0.179,0.127}) do
        local y = 0.456-i*0.081
        face(k,-0.122+w/2,y,0.019, w,0.017,C.cream,3-i)
        face(k,0.101,y+0.003,0.019, 0.046,0.014,C.yellow,2*i-5)
        face(k,0.094,y-0.017,0.019, 0.063,0.005,C.paper,1)
    end
    bevel(k,0,0.032,0.04, 0.308,0.018,0.054,C.wood,0.004,0.003)
    k:rod(-0.098,0.048,0.045, -0.017,0.048,0.051, 0.007,C.cream,8)
    k:tri(-0.006,0.041,0.046, -0.002,0.041,0.056, 0,0.046,0.051,C.cream)
    k:tri(-0.002,0.041,0.056, 0.006,0.041,0.052, 0,0.046,0.051,C.paper)
    k:tri(0.006,0.041,0.052, -0.006,0.041,0.046, 0,0.046,0.051,C.cream)
end

-- The torn proof exposes an older teal print and two misaligned registration marks.
function M.tapetenwechsel(k)
    face(k,-0.143,0.384,0.004, 0.392,0.724,C.rust,-3)
    face(k,-0.172,0.345,0.005, 0.271,0.389,C.teal,-6)
    for s = 0, 1 do
        local x,y,z = -0.178+s*0.019,0.303+s*0.012,0.006+s*0.002
        local color = s == 0 and C.ochre or C.cream
        face(k,x,y,z, 0.151,0.016,color,-6)
        face(k,x,y,z+0.001, 0.016,0.151,color,-6)
    end
    hem(k,0.741,0.01,C.paper,{
        -0.158,0.504,0.01, -0.106,0.535,0.01, -0.074,0.443,0.01, 0.004,0.368,0.022,
        0.033,0.244,0.044, 0.061,0.297,0.01, 0.097,0.139,0.01, 0.195,0.107,0.01,
        0.263,0.002,0.01, 0.381,0.023,0.01,
    })
    face(k,0.194,0.628,0.012, 0.252,0.078,C.clay,4)
    printLines(k,0.194,0.549,0.252,6,C.clay)
    face(k,0.27,0.205,0.012, 0.098,0.098,C.teal,37)
    face(k,0.258,0.223,0.013, 0.062,0.062,C.ochre,37)
end

function M.losnummer(k)
    face(k,0,0.088,0.004, 0.381,0.176,C.paper)
    for i = 0, 3 do face(k,-0.05+i*0.058,0.087,0.008, 0.021,0.102,C.iron,i%2*11) end
    face(k,-0.124,0.089,0.011, 0.074,0.139,C.red)
    k:tri(-0.176,0,0.007, -0.074,0,0.016, -0.136,0.059,0.025,C.cream)
end

return M
