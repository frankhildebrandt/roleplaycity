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

function M.hafenherz(k)
    k:tri(-0.49,0.648,0.006, 0,0.142,0.006, 0.49,0.648,0.006,pink)
    face(k,0,0.714,0.006, 0.51,0.148,pink)
    for s = -1, 1, 2 do
        disc(k,s*0.234,0.796,0.006,0.295,pink,12)
        face(k,s*0.251,0.732,0.007, 0.313,0.054,0xe75557,s*36)
        face(k,s*0.29,0.384,0.007, 0.016,0.349,pink)
        disc(k,s*0.291,0.197,0.007,0.016,pink,6)
    end
    k:tri(-0.007,0.533,0.008, 0.043,0.992,0.008, -0.126,0.688,0.008,ink)
    k:tri(-0.109,0.717,0.008, 0.038,0.499,0.008, 0.103,0.583,0.008,ink)
    k:tri(0.01,0.588,0.008, -0.054,0.183,0.008, 0.104,0.589,0.008,ink)
    for i = 1, 4 do
        face(k,i < 3 and 0.041 or -0.055,0.297+0.125*i,0.011, 0.194,0.028,gold,i%2 == 1 and -21 or 17)
    end
    face(k,0.133,0.17,0.007, 0.019,0.34,pink)
    for i = 1, 7 do disc(k,0.421+i*0.041,0.601+math.sin(i)*0.111,0.007,0.024-i*0.002,pink,5) end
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
