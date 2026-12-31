local Parts = require("games.linden.scenery.traces.parts")
local P = require("games.linden.scenery.traces.paint")
local C = require("games.linden.scenery.traces.palette")
local ring = require("games.linden.scenery.traces.ring")
local Materials = require("games.linden.scenery.materials")
local M = {}

-- A paved work surface stands 12 mm above the turf along the back of a depot.
function M.werftplatte(k)
    k:box(0,0.006,0, 2.3,0.012,2,Materials.flags+0x918e85)
end

-- The flat upper sidewall also supports the loose rim in Klint.
local matte = Materials.plaster
local tyre = {
    {0.269,0,C.coal}, {0.31,0.022,0x353d3c}, {0.32,0.043,matte+0x303738},
    {0.32,0.085,0x222a2a}, {0.311,0.094,0x192323}, {0.32,0.103,matte+0x303738},
    {0.32,0.146,matte+0x353d3c}, {0.305,0.173,matte+0x2d3638}, {0.269,0.188,matte+0x354041},
    {0.189,0.188,C.coal}, {0.18,0.169,0x192526}, {0.18,0},
}

local function tread(i, j)
    if j == 3 and i%2 == 0 or j == 6 and i%2 == 1 then return matte+0x444948 end
end

function M.altreifen(k)
    ring(k,tyre,16,tread)
end

local rim = {
    {0.201,0,C.iron}, {0.204,0.142,C.zinc}, {0.211,0.151,C.zinc},
    {0.211,0.166,C.tin}, {0.181,0.166,C.iron}, {0.17,0.132,C.coal}, {0.18,0},
}
local bore = {1,1,1,1,1,1}

-- Spokes bridge the open barrel and hub. The bottom lip also seats on the tyre in Klint.
function M.felge(k)
    ring(k,rim,12)
    k:post(0,0.116,0, 0.057,0.077,C.zinc,0.065,10)
    k:post(0,0.193,0, 0.028,0.004,C.coal,0.028,8)
    for i = 1, 5 do
        local a = i*math.pi*0.4
        local x, z = math.sin(a), math.cos(a)
        k:tube(0.05*x,0.164,0.05*z, 0.188*x,0.135,0.188*z, 0.025,0.019,6,C.tin)
        P.spot(k,0.046*x,0.195,0.046*z, 0.009,0.009,C.coal,bore)
    end
end

function M.batterie(k)
    k:box(0,0.096,0, 0.313,0.192,0.184,C.iron)
    k:box(0,0.207,0, 0.324,0.03,0.191,C.coal)
    for s = -1, 1, 2 do
        k:post(s*0.114,0.222,0.049, 0.024,0.021,s < 0 and C.red or C.blue)
        k:post(s*0.114,0.243,0.049, 0.017,0.014,C.zinc)
        k:box(s*0.064,0.249,-0.026, 0.016,0.054,0.021,C.zinc)
    end
    k:box(0,0.282,-0.026, 0.144,0.012,0.026,C.coal)
    P.face(k,0,0.109,0.094, 0.213,0.103,C.yellow)
    P.face(k,-0.058,0.106,0.096, 0.056,0.056,C.coal,45)
end

function M.heber(k)
    k:box(0,0.024,0, 0.311,0.048,0.189,C.red)
    for s = -1, 1, 2 do
        k:rod(0,0.047,0.055*s, s*0.167,0.173,0.055*s, 0.028,C.iron,4)
        k:rod(s*0.167,0.173,0.055*s, 0,0.298,0.055*s, 0.028,C.red,4)
    end
    k:rod(-0.219,0.173,0, 0.188,0.173,0, 0.019,C.zinc)
    k:box(0,0.309,0, 0.166,0.035,0.159,C.coal)
end

-- The moulded corners continue up to the shoulder under the cap and grip.
local can = {
    {0.116,0.068}, {0.135,0.049}, {0.135,-0.049}, {0.116,-0.068},
    {-0.116,-0.068}, {-0.135,-0.049}, {-0.135,0.049}, {-0.116,0.068},
}

function M.oelkanister(k)
    for i, p in ipairs(can) do
        local x,z = unpack(p)
        local u,v = unpack(can[i%#can+1])
        k:tri(x,0,z, u,0,v, u,0.289,v,C.ochre)
        k:tri(x,0,z, u,0.289,v, x,0.289,z,C.ochre)
        k:tri(x,0.289,z, u,0.289,v, u*0.93,0.316,v*0.82,C.ochre)
        k:tri(x,0.289,z, u*0.93,0.316,v*0.82, x*0.93,0.316,z*0.82,C.ochre)
        k:tri(0,0.316,0, x*0.93,0.316,z*0.82, u*0.93,0.316,v*0.82,C.ochre)
    end
    for s = -1, 1, 2 do
        k:tube(-0.038+s*0.068,0.311,0, -0.038+s*0.056,0.385,0, 0.021,0.017,5,C.ochre)
    end
    k:rod(-0.111,0.385,0, 0.035,0.385,0, 0.019,C.ochre,6)
    k:post(0.092,0.316,0, 0.033,0.052,C.red)
    P.face(k,0,0.154,0.069, 0.172,0.191,C.cream)
    P.face(k,0,0.126,0.071, 0.093,0.097,C.navy,45)
    P.face(k,0,0.231,0.071, 0.169,0.025,C.coral)
end

function M.trichter(k)
    k:post(0,0,0, 0.121,0.139,C.coral,0.027)
    k:post(0,0.139,0, 0.027,0.11,C.red,0.012)
    k:post(0,0.249,0, 0.009,0.002,C.coal)
    k:box(0.129,0.014,0, 0.066,0.017,0.049,C.red)
end

function M.auffangwanne(k)
    Parts.tray(k,0,0,0, 0.684,0.109,0.424,C.iron)
    k:box(0,0.047,0, 0.64,0.052,0.381,0x423e37)
    P.spot(k,0.073,0.076,-0.043, 0.193,0.107,0x514f47,{1,0.8,1,1.14,0.9,1.2,0.65})
    for s = -1, 1, 2 do k:box(s*0.357,0.094,0, 0.062,0.021,0.207,C.zinc) end
end

function M.schmierpresse(k)
    k:rod(-0.189,0.041,0, 0.086,0.041,0, 0.041,C.red,7)
    k:rod(0.086,0.041,0, 0.124,0.041,0, 0.041,C.iron,7)
    k:cord(0.009,C.zinc,{0.124,0.041,0, 0.237,0.041,0, 0.279,0.022,0.046})
    k:rod(0.109,0.074,0, -0.126,0.139,0, 0.017,C.iron,4)
    k:rod(-0.113,0.136,0, -0.227,0.167,0, 0.021,C.coal)
end

function M.kabeltrommel(k)
    k:rod(-0.094,0.192,0, 0.094,0.192,0, 0.149,C.coal,10)
    for s = -1, 1, 2 do
        k:rod(s*0.094,0.192,0, s*0.117,0.192,0, 0.192,C.red,12)
        k:rod(s*0.117,0.192,0, s*0.13,0.192,0, 0.059,C.iron,8)
    end
    k:cord(0.013,C.coal,{0,0.058,0.064, 0,0.013,0.194, 0.187,0.013,0.231, 0.294,0.013,0.18})
    k:box(0.313,0.026,0.174, 0.069,0.052,0.047,C.ochre,24)
end

function M.bock(k)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do k:rod(s*0.294,0.012,t*0.221, s*0.294,0.642,0, 0.034,C.wood,4) end
        k:box(0,0.25,s*0.142, 0.669,0.066,0.04,C.oak)
    end
    k:box(0,0.678,0, 0.909,0.079,0.104,C.pine)
    k:box(0.265,0.719,0, 0.057,0.005,0.106,C.teal)
end

-- Each turn shares its cross sections instead of capping every piece of wire.
local function wire(i, j)
    local a, b = i*math.pi/4, j*math.pi/2
    local r = 0.078+0.013*math.cos(b)
    return i*0.01-0.16+0.013*math.sin(b), 0.094+r*math.cos(a), r*math.sin(a)
end

local function fracture(k, i, side)
    local x,y,z = wire(i,0)
    local u,v,w = wire(i,side)
    local p,q,r = wire(i,2)
    local a,b,c = wire(i,-side)
    k:tri(x,y,z, u,v,w, p,q,r,C.zinc)
    k:tri(x,y,z, p,q,r, a,b,c,C.zinc)
end

-- The spring seats touch the ground. A break in the last turn exposes the piston.
function M.federbein(k)
    k:rod(-0.219,0.094,0, 0.164,0.094,0, 0.043,C.iron,6)
    k:rod(0.17,0.094,0, 0.334,0.094,0, 0.026,C.tin,6)
    for s = -1, 1, 2 do
        k:rod(s*0.158,0.094,0, s*0.18,0.094,0, 0.094,C.coal,8)
    end
    for i = 1, 32 do
        if i == 26 then
            fracture(k,i-1,-1)
            fracture(k,i,1)
        else
            local x,y,z = wire(i-1,0)
            local u,v,w = wire(i,0)
            for j = 1, 4 do
                local a,b,c = wire(i-1,j)
                local p,q,r = wire(i,j)
                local color = i == 25 and j == 1 and C.rust or C.ochre
                k:tri(x,y,z, u,v,w, p,q,r,color)
                k:tri(x,y,z, p,q,r, a,b,c,color)
                x,y,z,u,v,w = a,b,c,p,q,r
            end
        end
    end
end

function M.schweissschirm(k)
    k:box(0,0.173,0, 0.243,0.346,0.057,matte+C.coal)
    for s = -1, 1, 2 do k:box(s*0.129,0.173,-0.07, 0.03,0.332,0.141,C.iron,-s*16) end
    k:box(0,0.229,0.041, 0.217,0.12,0.026,C.ochre)
    P.face(k,0,0.228,0.056, 0.183,0.083,Materials.glass+0x234644)
    P.face(k,-0.028,0.228,0.058, 0.023,0.076,0x385c59,-23)
    P.face(k,-0.057,0.228,0.058, 0.009,0.078,0x51746c,-23)
    for i = 1, 3 do P.face(k,0,0.049+i*0.024,0.03, 0.126,0.008,C.iron) end
end

-- A practice fillet weld on two offcuts, with heat tint and spatter on the floor.
function M.schweissperlen(k)
    k:box(0,0.005,0, 0.427,0.01,0.139,matte+C.iron)
    k:box(-0.027,0.0375,-0.026, 0.326,0.055,0.009,0x737b7a)
    P.sheet(k,-0.051,0.012,0.003, 0.264,0.042,0x826149)
    P.sheet(k,-0.042,0.014,-0.006, 0.236,0.022,0x504959)
    P.face(k,-0.066,0.027,-0.019, 0.246,0.029,0x465269)
    for i = 0, 10 do
        local x = -0.164+i*0.021
        k:tri(x,0.01,0.007, x+0.021,0.01,0.007, x+0.031,0.027,-0.004,C.zinc)
        k:tri(x,0.01,0.007, x+0.031,0.027,-0.004, x+0.01,0.027,-0.004,C.tin)
        k:tri(x+0.01,0.027,-0.004, x+0.031,0.027,-0.004, x+0.021,0.033,-0.022,C.zinc)
        k:tri(x+0.01,0.027,-0.004, x+0.021,0.033,-0.022, x,0.033,-0.022,C.tin)
    end
    for i = 1, 4 do
        k:post(i*0.081-0.21,0,0.101+math.sin(i*2)*0.022, 0.006+0.001*i,0.009,C.zinc,0.004,3)
    end
end

-- Each fold rises between two grounded hems. The stripe and grease follow the cloth.
local folds = {
    {-0.141,-0.051, -0.128,0.004,0.022, -0.117,0.097,0x87554b},
    {-0.117,-0.055, -0.104,0.018,0.026, -0.095,0.094,0xd3ab82},
    {-0.106,-0.057, -0.093,0.024,0.028, -0.084,0.092,0x9a6255},
    {-0.063,-0.078, -0.045,0.043,0.051, -0.028,0.078,0x563e35},
    {-0.013,-0.067, 0.019,0.009,0.026, 0.036,0.084,0x443832},
    {0.064,-0.085, 0.089,0.048,0.059, 0.112,0.073,0x755047},
    {0.128,-0.088, 0.148,0.004,0.024, 0.17,0.104},
}

function M.fettlappen(k)
    for i = 1, #folds-1 do
        local x,z, u,h,v, a,b, color = unpack(folds[i])
        local r,s, p,y,q, c,d = unpack(folds[i+1])
        k:tri(x,0,z, u,h,v, p,y,q,color)
        k:tri(x,0,z, p,y,q, r,0,s,color)
        k:tri(u,h,v, a,0,b, c,0,d,color)
        k:tri(u,h,v, c,0,d, p,y,q,color)
    end
end

return M
