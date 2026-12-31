local P = require("games.linden.scenery.traces.paint")
local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local ring = require("games.linden.scenery.traces.ring")
local M = {}

function M.sandburg(k)
    k:box(0,0.081,0, 0.507,0.162,0.314,0xcba365)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do k:post(s*0.22,0,t*0.133, 0.093,0.257,0xd4ae71,0.072,6) end
    end
    k:post(0,0.162,0, 0.081,0.194,0xe1bb7e,0.062,6)
    k:post(0,0.356,0, 0.006,0.132,C.oak,0.006,4)
    k:tri(0,0.41,0, 0.11,0.446,0, 0,0.488,0,C.red)
    k:tri(0,0.488,0, 0.11,0.446,0, 0,0.41,0,C.red)
    P.face(k,0,0.056,0.159, 0.087,0.112,0xa27e49)
end

function M.sandfoermchen(k)
    k:post(0,0,0, 0.104,0.054,C.red,0.081,5)
    for i = 1, 5 do
        local x,z = math.cos(i*math.pi*0.4),math.sin(i*math.pi*0.4)
        k:tube(x*0.057,0.027,z*0.057, x*0.162,0.013,z*0.162, 0.027,0.013,4,C.coral)
    end
end

-- The packed sand keeps the five points of the mould except for one crumbled tip.
function M.sandstern(k)
    local x,z,h = 0.152,0,0.023
    for i = 1, 10 do
        local a = i*math.pi/5
        local r,y = 0.067,0.042
        if i%2 == 0 then r,y = 0.152,0.023 end
        if i == 6 then r,y = 0.105,0.011 end
        local u,v = math.cos(a)*r,math.sin(a)*r
        k:tri(x,0,z, x*0.82,h,z*0.82, u,0,v,0xb79059)
        k:tri(u,0,v, x*0.82,h,z*0.82, u*0.82,y,v*0.82,0xb79059)
        k:tri(0,0.051,0, u*0.82,y,v*0.82, x*0.82,h,z*0.82,0xd1ad71)
        x,z,h = u,v,y
    end
    k:post(-0.109,0,-0.079, 0.023,0.021,0xc39c63,0.011,5)
    k:post(-0.144,0,-0.068, 0.014,0.013,0xb79059,0,4)
end

function M.badetuch(k)
    k:box(0,0.009,0, 0.729,0.018,1.446,C.mint)
    for s = -1, 1, 2 do
        P.sheet(k,0,0.02,s*0.569, 0.728,0.084,C.cream)
        P.sheet(k,0,0.02,s*0.648, 0.728,0.031,C.teal)
        for i = -4, 4 do
            local x,z = i*0.073,s*0.722
            local u,v = x+i*0.004+s*0.006,s*(0.772+0.009*math.sin(2*i+s))
            k:tri(x-s*0.019,0.012,z, u-s*0.016,0.002,v, u+s*0.016,0.003,v,C.cream)
            k:tri(x-s*0.019,0.012,z, u+s*0.016,0.003,v, x+s*0.019,0.012,z,C.cream)
        end
    end
end

local sole = {
    {0.037,-0.119}, {0.055,-0.082}, {0.052,0.008}, {0.044,0.092}, {0.022,0.123},
    {-0.022,0.123}, {-0.044,0.092}, {-0.052,0.008}, {-0.055,-0.082}, {-0.037,-0.119},
}

-- Flare the toes apart and leave the underside flush with the seat cushion.
local function footbed(k, x, side)
    for i, p in ipairs(sole) do
        local q = sole[i%#sole+1]
        local z,v = p[2],q[2]
        local a,b = x+p[1]-side*z*0.09,x+q[1]-side*v*0.09
        k:tri(x,0.026,0, b,0.026,v, a,0.026,z,C.blue)
        k:tri(a,0,z, a,0.026,z, b,0,v,C.navy)
        k:tri(b,0,v, a,0.026,z, b,0.026,v,C.navy)
    end
end

function M.badelatschen(k)
    for s = -1, 1, 2 do
        local x = s*0.083
        footbed(k,x,s)
        k:cord(0.012,C.coral,{x-0.048,0.024,0, x,0.081,-0.063, x+0.048,0.024,0})
        k:rod(x,0.081,-0.063, x,0.022,-0.094, 0.008,C.coral)
    end
end

function M.sonnenmilch(k)
    k:box(0,0.011,0, 0.091,0.022,0.046,C.blue)
    k:box(0,0.107,0, 0.105,0.17,0.054,C.ochre)
    k:box(0,0.197,0, 0.109,0.01,0.016,C.yellow)
    k:rod(0,0.114,0.027, 0,0.114,0.032, 0.037,C.cream,8)
    P.face(k,0,0.057,0.028, 0.068,0.017,C.navy)
end

function M.schnorchel(k)
    k:cord(0.017,C.teal,{-0.132,0.019,-0.134, 0.128,0.019,-0.127, 0.164,0.019,-0.074, 0.143,0.019,0.068})
    k:rod(-0.2,0.021,-0.139, -0.132,0.021,-0.134, 0.021,C.ochre)
    k:box(0.143,0.022,0.079, 0.093,0.044,0.044,C.navy)
    k:box(-0.031,0.036,0.058, 0.191,0.072,0.096,C.teal)
    for s = -1, 1, 2 do P.sheet(k,-0.031+s*0.044,0.073,0.058, 0.073,0.066,C.mint,s*7) end
end

-- The flattened underside follows the beach slope. The valve sits on the crown.
local inflatable = {
    {0.302,0}, {0.345,0.066}, {0.33,0.126}, {0.283,0.161},
    {0.245,0.161}, {0.198,0.126}, {0.183,0.066}, {0.226,0},
}

local function stripes(i)
    return i%4 == 0 and C.cream or C.yellow
end

function M.schwimmring(k)
    ring(k,inflatable,16,stripes)
    k:post(0.264,0.161,0, 0.014,0.024,C.red,0.014,5)
end

function M.strandtasche(k)
    Parts.tray(k,0,0,0, 0.443,0.229,0.198,C.rope)
    for s = -1, 1, 2 do
        Parts.handle(k,0,0.218,s*0.091,0.233,0.163,0.014,C.cream)
        k:box(0,0.121,s*0.101, 0.441,0.051,0.006,C.coral)
    end
    k:box(0.043,0.176,0, 0.174,0.287,0.097,C.rose,14)
    k:post(-0.139,0.021,0, 0.044,0.25,C.blue)
end

function M.flugdrache(k)
    for s = -1, 1, 2 do
        k:tri(0,0.044,-0.326, -s*0.308,0.004,-0.059, 0,0.024,0.361,C.coral)
        k:tri(0,0.024,0.361, -s*0.308,0.004,-0.059, 0,0.044,-0.326,s == 1 and C.coral or C.yellow)
    end
    k:rod(0,0.051,-0.327, 0,0.031,0.361, 0.009,C.pine,4)
    k:cord(0.009,C.cream,{0,0.024,0.361, 0.18,0.009,0.527, 0.464,0.009,0.47})
    P.sheet(k,0.176,0.017,0.518, 0.059,0.126,C.blue,-17)
end

function M.strandkorbdecke(k)
    k:box(0,0.048,0, 0.494,0.096,0.255,C.cream)
    k:box(0,0.136,0, 0.478,0.08,0.249,C.blue,3)
    k:rod(-0.223,0.249,0, 0.223,0.249,0, 0.073,C.paper,8)
    for s = -1, 1, 2 do k:rod(s*0.131,0.249,0, s*0.162,0.249,0, 0.074,C.blue,8) end
end

function M.treibholz(k)
    k:tube(-0.417,0.057,-0.021, 0.349,0.041,0.037, 0.057,0.037,6,0xb79a73)
    k:tube(-0.017,0.048,0.007, 0.199,0.096,-0.172, 0.039,0.009,5,0xa28b6b)
    k:tube(0.14,0.029,0.016, 0.29,0.022,0.143, 0.026,0.003,5,0xb19976)
end

-- Fold each fork of the wrack along its midrib. The paired air bladders sit on the folds.
local function frond(k,x,z,u,v,h)
    local a,b = (x+u)/2,(z+v)/2
    local w,d = (v-z)*0.154,(x-u)*0.154
    k:tri(x,0,z, a-w,0.004,b-d, a,h,b,0x697039)
    k:tri(a-w,0.004,b-d, u,0,v, a,h,b,0x697039)
    k:tri(x,0,z, a,h,b, a+w,0.004,b+d,0x595632)
    k:tri(a,h,b, u,0,v, a+w,0.004,b+d,0x595632)
end

function M.blasentang(k)
    frond(k,0,-0.251, 0.032,-0.056,0.019)
    frond(k,0.032,-0.056, -0.034,0.069,0.028)
    frond(k,-0.034,0.069, -0.148,0.179,0.012)
    frond(k,-0.034,0.069, 0.019,0.222,0.024)
    frond(k,0.032,-0.056, 0.151,0.042,0.017)
    frond(k,0.151,0.042, 0.184,0.171,0.029)
    frond(k,0.151,0.042, 0.27,0.009,0.013)
    for s = -1, 1, 2 do
        k:ball(0.016+s*0.019,0.016,-0.154, 0.021,0x958141,0.016)
        k:ball(0.092+s*0.011,0.013,-0.007-s*0.014, 0.018,0x847337,0.013)
    end
end

function M.netzschwimmer(k)
    k:tube(-0.137,0.069,0, -0.056,0.069,0, 0.032,0.069,8,0xcc6c43)
    k:rod(-0.056,0.069,0, 0.056,0.069,0, 0.069,C.paper,8)
    k:tube(0.056,0.069,0, 0.137,0.069,0, 0.069,0.032,8,0xcc6c43)
    k:cord(0.011,C.teal,{-0.137,0.069,0, -0.195,0.011,0.039, -0.308,0.011,0.021})
    k:cord(0.011,C.teal,{0.137,0.069,0, 0.188,0.011,-0.014, 0.217,0.011,-0.092})
    for i = -1, 1 do
        k:tube(0.217,0.011,-0.092, 0.226+i*0.038,0.003,-0.158-i*0.016, 0.005,0,3,C.mint)
    end
end

-- A small gull crossed the sand towards the sea (+X), alternating its webbed feet.
function M.moewentritte(k)
    for i = -2, 2 do
        local x,z = i*0.183,0.039*(i%2*2-1)+i*i*0.013
        local v = z+i*0.006
        k:tri(x,0.005,z, x+0.053,0.005,v+0.041, x+0.043,0.005,v+0.013,0xab8859)
        k:tri(x,0.005,z, x+0.043,0.005,v+0.013, x+0.078,0.005,v,0xb99864)
        k:tri(x,0.005,z, x+0.078,0.005,v, x+0.043,0.005,v-0.013,0xb99864)
        k:tri(x,0.005,z, x+0.043,0.005,v-0.013, x+0.055,0.005,v-0.037,0xab8859)
        k:tri(x,0.005,z, x+0.045,0.009,v+0.046, x+0.053,0.005,v+0.041,0xe0c18c)
    end
end

function M.muschelfund(k)
    for i = -2, 2 do
        local a = i*0.31
        k:tube(0,0.01,0.059, math.sin(a)*0.119,0.021,0.059-math.cos(a)*0.132,
               0.006,0.02,5,i%2 == 0 and C.paper or C.cream)
    end
    k:box(0,0.008,0.069, 0.059,0.016,0.032,C.rose)
end

function M.sandeimer(k)
    k:post(0,0,0, 0.093,0.146,C.yellow,0.132)
    k:post(0,0.146,0, 0.138,0.018,C.coral)
    k:post(0,0.164,0, 0.119,0.004,0xbb9564)
    k:rod(0,0.164,0, 0.091,0.369,0, 0.018,C.blue)
    k:box(0.091,0.367,0, 0.106,0.031,0.029,C.blue)
    k:cord(0.011,C.coral,{-0.125,0.121,0, -0.093,0.091,0.118, 0,0.084,0.162, 0.093,0.091,0.118, 0.125,0.121,0})
end

return M
