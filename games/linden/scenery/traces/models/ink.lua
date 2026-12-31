local face = require("games.linden.scenery.traces.paint").face
local C = require("games.linden.scenery.traces.palette")
local M = {}
local ink, pink, gold = 0x221f2a, 0xcb334c, 0xf3b24e

-- Flat print discs use a front fan only.
local function disc(k, x,y,z, r,color, sides)
    local u, v = x+r,y
    for i = 1, sides do
        local a = i*math.pi*2/sides
        local tx, ty = x+r*math.cos(a),y+r*math.sin(a)
        k:tri(x,y,z, u,v,z, tx,ty,z,color)
        u, v = tx, ty
    end
end

-- Join successive lower and upper edges of a stencil without overlapping paint.
local function stencil(k, z, color, edges)
    local x, low, high = edges[1], edges[2], edges[3]
    for i = 4, #edges, 3 do
        local u, a, b = edges[i], edges[i+1], edges[i+2]
        if a < b then k:tri(x,low,z, u,a,z, u,b,z, color) end
        if low < high then k:tri(x,low,z, u,b,z, x,high,z, color) end
        x, low, high = u, a, b
    end
end

-- Start each run underneath the silhouette so the paint never breaks at the edge.
local function drip(k, x, top, bottom, r, color)
    local y = bottom+r
    k:tri(x-r,top,0.003, x-r*0.32,y,0.003, x+r*0.38,y,0.003,color)
    k:tri(x-r,top,0.003, x+r*0.38,y,0.003, x+r*0.44,top,0.003,color)
    disc(k,x,y,0.004,r,color,5)
end

-- A gull makes off with a slice above the discarded pizza box.
function M.pizzadieb(k)
    stencil(k,0.005,ink,{
        -0.56,0.565,0.565, -0.43,0.453,0.553, -0.29,0.459,0.571, -0.14,0.377,0.646,
        0.035,0.364,0.613, 0.142,0.398,0.689, 0.219,0.451,0.711, 0.309,0.464,0.679,
        0.362,0.501,0.591, 0.482,0.455,0.522, 0.497,0.416,0.416,
    })
    stencil(k,0.006,C.cream,{
        -0.47,0.535,0.535, -0.32,0.491,0.541, -0.117,0.411,0.616, 0.044,0.389,0.582,
        0.171,0.448,0.666, 0.227,0.496,0.683, 0.292,0.493,0.657, 0.344,0.548,0.577,
    })
    stencil(k,0.007,ink,{
        -0.606,0.979,0.979, -0.436,0.831,0.95, -0.259,0.698,0.9,
        -0.185,0.536,0.842, -0.023,0.479,0.649, 0.116,0.516,0.516,
    })
    k:tri(-0.515,0.807,0.007, -0.259,0.698,0.007, -0.436,0.831,0.007,ink)
    stencil(k,0.008,0x93afaf,{
        -0.417,0.885,0.885, -0.243,0.73,0.859, -0.158,0.549,0.788, 0.046,0.513,0.513,
    })
    k:tri(-0.267,0.853,0.009, -0.025,0.59,0.009, -0.204,0.835,0.009,C.cream)
    k:tri(0.323,0.53,0.008, 0.474,0.467,0.008, 0.333,0.584,0.008,gold)
    disc(k,0.259,0.593,0.008,0.032,ink,8)
    disc(k,0.27,0.606,0.009,0.009,C.cream,5)
    k:tri(0.258,0.153,0.006, 0.608,0.087,0.006, 0.452,0.483,0.006,ink)
    k:tri(0.291,0.177,0.007, 0.567,0.124,0.007, 0.451,0.451,0.007,gold)
    face(k,0.433,0.136,0.008, 0.342,0.055,C.clay,-11)
    disc(k,0.419,0.32,0.009,0.031,pink,6)
    disc(k,0.489,0.215,0.009,0.038,pink,7)
    k:tri(0.38,0,0.009, 0.398,0.201,0.009, 0.369,0.184,0.009,gold)
    k:tri(-0.635,0.363,0.006, -0.288,0.385,0.006, -0.363,0.409,0.006,C.teal)
    k:tri(-0.433,0.282,0.006, -0.193,0.329,0.006, -0.41,0.318,0.006,C.teal)
    disc(k,-0.502,0.274,0.006,0.021,C.teal,5)
    drip(k,-0.335,0.813,0.657,0.009,ink)
    drip(k,-0.107,0.434,0.174,0.015,ink)
    drip(k,-0.082,0.391,0.294,0.006,ink)
    disc(k,-0.59,0.765,0.006,0.02,ink,5)
    disc(k,-0.545,0.723,0.006,0.009,ink,4)
    disc(k,0.318,0.066,0.006,0.008,gold,5)
end

-- A crooked split in two coats of paint has been stitched back up in gold.
function M.hafenherz(k)
    stencil(k,0.005,ink,{
        -0.528,0.762,0.847, -0.477,0.581,0.994, -0.378,0.495,1.067, -0.247,0.332,1.091,
        -0.124,0.236,1.05, 0.001,0.122,0.912, 0.135,0.254,1.011, 0.282,0.369,1.04,
        0.423,0.505,0.983, 0.527,0.714,0.867, 0.549,0.805,0.805,
    })
    stencil(k,0.006,pink,{
        -0.489,0.755,0.844, -0.426,0.613,0.982, -0.288,0.463,1.043, -0.179,0.362,1.026,
        -0.012,0.189,0.866, 0.172,0.352,0.982, 0.288,0.445,0.998, 0.418,0.562,0.928,
        0.498,0.727,0.806,
    })
    k:tri(-0.422,0.79,0.007, -0.262,0.995,0.007, -0.392,0.929,0.007,C.rose)
    k:tri(0.083,0.332,0.007, 0.437,0.678,0.007, 0.308,0.627,0.007,0x97263e)
    k:tri(-0.146,0.696,0.008, -0.023,0.685,0.008, 0.021,0.918,0.008,ink)
    k:tri(-0.146,0.696,0.008, 0.108,0.545,0.008, -0.023,0.685,0.008,ink)
    k:tri(-0.146,0.696,0.008, -0.011,0.55,0.008, 0.108,0.545,0.008,ink)
    k:tri(-0.009,0.172,0.008, 0.108,0.545,0.008, -0.011,0.55,0.008,ink)
    for _, stitch in ipairs({{-0.052,0.794,-16},{-0.045,0.661,28},{0.041,0.545,-23},{0.021,0.399,11}}) do
        local x,y,a = unpack(stitch)
        local angle = math.rad(a)
        for s = -1, 1, 2 do
            disc(k,x+s*0.096*math.cos(angle),y+s*0.096*math.sin(angle),0.009,0.022,ink,5)
        end
        face(k,x,y,0.011, 0.205,0.024,gold,a)
    end
    drip(k,-0.378,0.622,0.307,0.015,pink)
    drip(k,-0.304,0.525,0.351,0.008,pink)
    drip(k,0.104,0.404,0,0.019,pink)
    drip(k,0.463,0.703,0.463,0.009,ink)
    for _, dot in ipairs({{0.572,0.792,0.019},{0.59,0.757,0.009},{0.64,0.811,0.027},
                          {0.678,0.727,0.009},{0.703,0.836,0.011},{0.603,0.624,0.017}}) do
        disc(k,dot[1],dot[2],0.006,dot[3],pink,5)
    end
end

function M.nachtkonzert(k)
    face(k,0,0.563,0.004, 0.756,1.126,ink)
    for i = -3, 3 do
        k:tri(-0.334,0.38,0.005, -0.297,0.317,0.005, 0.342,0.716+i*0.108,0.005,pink)
    end
    disc(k,-0.069,0.739,0.007,0.193,C.cream,13)
    for i = -2, 2 do face(k,-0.069,0.739+0.053*i,0.008, 0.273,0.014,ink,18) end
    face(k,-0.156,0.426,0.008, 0.098,0.348,C.cream,-15)
    face(k,-0.106,0.561,0.009, 0.134,0.06,gold,-15)
    for i = 1, 4 do face(k,0.154,0.166+0.063*i,0.009, 0.293-i*0.01,0.03,C.cream) end
    face(k,0,0.113,0.01, 0.637,0.076,gold,-3)
    face(k,-0.307,1.074,0.011, 0.199,0.062,C.paper,34)
    k:tri(0.187,0,0.012, 0.346,0.065,0.074, 0.378,0.163,0.012,C.paper)
end

function M.nadelrose(k)
    face(k,0,0.419,0.005, 0.491,0.838,C.cream)
    face(k,-0.047,0.37,0.007, 0.021,0.517,ink,-14)
    k:tri(-0.207,0.385,0.008, -0.063,0.218,0.008, -0.094,0.326,0.008,0x24604a)
    k:tri(-0.046,0.314,0.008, 0.103,0.375,0.008, 0.156,0.466,0.008,0x24604a)
    for i = 1, 7 do
        local a = i*2.39
        local x,y = 0.082*math.cos(a),0.593+0.082*math.sin(a)
        disc(k,x,y,0.009,0.109,ink,7)
        disc(k,x,y,0.01,0.093,pink,7)
    end
    disc(k,0,0.593,0.011,0.093,ink,9)
    disc(k,0.02,0.61,0.012,0.068,0xc34054,7)
    face(k,0.016,0.628,0.013, 0.097,0.017,C.rose,32)
    face(k,0,0.069,0.008, 0.354,0.029,ink)
end

function M.mondsichel(k)
    local x, y = 0,0.885
    for i = 1, 12 do
        local a = i*math.pi/12
        local u, v = -0.386*math.sin(a),0.499+0.386*math.cos(a)
        if i > 1 then k:tri(x,y,0.006, u,v,0.006, x*0.31,y,0.006,gold) end
        if i < 12 then k:tri(x*0.31,y,0.006, u,v,0.006, u*0.31,v,0.006,gold) end
        x, y = u,v
    end
    for i = 1, 5 do
        local h = 0.227+i%3*0.068
        face(k,-0.15-i*0.029,0.102+h/2-i%2*0.102,0.007, 0.012,h,gold)
    end
    face(k,0.085,0.362,0.007, 0.131,0.018,C.cream,37)
    face(k,0.085,0.362,0.007, 0.018,0.172,C.cream,37)
end

function M.scherbenspiegel(k)
    k:box(0,0.315,0.016, 0.46,0.63,0.032,C.oak)
    face(k,0,0.315,0.034, 0.404,0.569,0x9ab5bb)
    k:tri(-0.202,0.079,0.036, 0.188,0.598,0.036, 0.061,0.598,0.036,0xcad4c9)
    k:tri(-0.203,0.029,0.038, -0.063,0.029,0.038, -0.203,0.274,0.038,0x54473a)
    for i = 0, 4 do
        local a = i*math.pi/3.3
        face(k,0.092+math.cos(a)*0.066,0.261+math.sin(a)*0.066,0.039, 0.134,0.009,ink,math.deg(a))
    end
end

function M.kettenhalter(k)
    k:box(0,0.573,0.021, 0.204,0.163,0.042,C.rust)
    k:rod(0,0.573,0.042, 0,0.573,0.151, 0.031,C.iron,6)
    for i = 0, 4 do
        k:loop(0,0.553-i*0.1,0.087+0.017*(i%2),0.037-i%2*0.019,0.058,0.012,i%2 == 1 and C.rust or C.iron,true,6)
    end
    k:box(0,0.061,0.089, 0.159,0.122,0.074,C.ochre)
    face(k,0,0.051,0.128, 0.021,0.043,ink)
    disc(k,0,0.079,0.128,0.021,ink,7)
end

return M
