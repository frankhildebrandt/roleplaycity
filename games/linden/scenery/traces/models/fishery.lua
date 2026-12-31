local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local P = require("games.linden.scenery.traces.paint")
local Fittings = require("games.linden.scenery.traces.fittings")
local ring = require("games.linden.scenery.traces.ring")
local Materials = require("games.linden.scenery.materials")
local Floats = require("games.linden.scenery.traces.floats")
local M = {fender = Floats.fender, spierboje = Floats.spierboje}

-- A bent cane has a flat inside and a ridge that follows the outside of the basket.
local arch = {
    {0.052,-0.221,0,-0.016}, {0.24,-0.219,0.006,-0.015}, {0.371,-0.091,0.016,-0.006},
    {0.371,0.091,0.016,0.006}, {0.24,0.219,0.006,0.015}, {0.052,0.221,0,0.016},
}

local function rib(k, x)
    local last
    for _, p in ipairs(arch) do
        local y,z,h,d = unpack(p)
        local section = {
            {x-0.014,y-h/2,z-d/2}, {x+0.014,y-h/2,z-d/2}, {x,y+h,z+d},
        }
        if last then Fittings.join(k,last,section,C.rope) end
        last = section
    end
end

function M.hummerkorb(k)
    k:box(0,0.026,0, 0.768,0.052,0.488,C.oak)
    for i = -2, 2 do rib(k,i*0.177) end
    for s = -1, 1, 2 do
        k:box(0,0.371,s*0.091, 0.749,0.019,0.044,C.wood)
        k:box(0,0.183,s*0.221, 0.749,0.044,0.022,C.wood)
        k:box(s*0.354,0.24,0, 0.024,0.032,0.438,C.wood)
    end
    k:tube(-0.355,0.147,0, -0.216,0.147,0, 0.107,0.048,8,C.teal)
end

-- The crown tapers into each palm. Offset the section along the curve's outward normal.
local arm = {
    {0,0.253,0,0.036,0.036}, {0.108,0.241,0.011,0.031,0.032},
    {0.183,0.207,0.021,0.024,0.031}, {0.232,0.153,0.026,0.015,0.025},
    {0.252,0.084,0.015,0.005,0.012},
}
local forged = Materials.plaster+0x435053
local palm = {{0.278,-0.048},{0.181,0.111},{0.229,0.147},{0.328,0.155},{0.317,0.069}}

-- A flat sole takes the load. The polished bevel runs up to the forged central rib.
local function fluke(k, side)
    local sole, edge, top = {}, {}, {}
    for i, p in ipairs(palm) do
        local j = side == 1 and i or #palm-i+1
        local x,z = p[1]*side,p[2]
        sole[j],edge[j] = {x,0,z},{x,0.018,z}
        top[j] = {0.034*side+0.87*x,0.032,0.012+0.86*z}
    end
    Fittings.join(k,sole,edge,Materials.sand+0x755141)
    Fittings.join(k,edge,top,0x94816a)
    for i, a in ipairs(top) do
        local b = top[i%#top+1]
        k:tri(a[1],a[2],a[3], b[1],b[2],b[3], 0.253*side,0.057,0.09,forged)
    end
end

function M.anker(k)
    k:tube(0,0.037,-0.295, 0,0.044,0.268, 0.037,0.044,8,forged)
    k:rod(-0.222,0.039,-0.189, 0.222,0.039,-0.189, 0.03,Materials.sand+0x845341,6)
    Fittings.eye(k,0,0.023,-0.347, 0.086,0.023,C.zinc,true)
    for side = -1, 1, 2 do
        local last
        for _, p in ipairs(arm) do
            local x,z,w,d,h = unpack(p)
            x,d = x*side,d*side
            local section = {{x,0.036+h,z}, {x+w,0.036,z+d}, {x,0.036-h,z}, {x-w,0.036,z-d}}
            if last then Fittings.join(k,last,section,forged) end
            last = section
        end
        fluke(k,side)
    end
end

function M.echolot(k)
    k:box(0,0.036,0, 0.311,0.072,0.171,C.iron)
    k:box(0,0.171,0, 0.258,0.213,0.127,C.navy)
    P.face(k,-0.017,0.181,0.065, 0.164,0.143,C.mint)
    for i = 1, 4 do
        local h = 0.025+i%3*0.034
        P.face(k,i*0.033-0.102,0.113+h/2,0.068, 0.031,h,C.teal)
    end
    k:rod(0.093,0.124,0.063, 0.093,0.124,0.086, 0.018,C.yellow,6)
end

function M.angeltasche(k)
    k:box(0,0.114,0, 0.386,0.228,0.229,C.moss)
    k:box(0,0.259,0, 0.401,0.062,0.243,0x405e4e)
    for s = -1, 1, 2 do
        k:box(s*0.119,0.186,0.126, 0.041,0.106,0.023,C.coal)
        k:box(s*0.119,0.201,0.139, 0.047,0.043,0.007,C.tin)
    end
    Parts.handle(k,0,0.29,0,0.17,0.068,0.014,C.coal)
    k:post(0.182,0.292,0.052, 0.012,0.089,C.ochre,0.003,5)
end

-- The open rims of the glass seat against the foot and hood.
local lantern = {
    {0.113,0,C.red}, {0.089,0.08,C.red}, {0.068,0.08,0xe6be72}, {0.061,0.223,C.red},
    {0.103,0.223,C.red}, {0.061,0.274,C.iron}, {0.059,0.33,C.iron}, {0,0.33},
}

function M.sturmlicht(k)
    ring(k,lantern,8)
    for s = -1, 1, 2 do
        k:rod(s*0.09,0.054,0, s*0.09,0.235,0, 0.012,C.iron)
        k:rod(s*0.051,0.076,0.064, -s*0.055,0.239,0.064, 0.006,C.iron,4)
    end
    k:cord(0.008,C.zinc,{-0.094,0.23,0, -0.077,0.419,0.037, 0.077,0.419,0.037, 0.094,0.23,0})
end

function M.angelpose(k)
    k:rod(-0.151,0.031,0, 0.167,0.031,0, 0.009,C.oak)
    k:tube(-0.064,0.031,0, 0.016,0.031,0, 0.012,0.031,7,C.cream)
    k:tube(0.016,0.031,0, 0.067,0.031,0, 0.031,0.011,7,C.coral)
    k:rod(0.119,0.031,0, 0.168,0.031,0, 0.011,C.yellow)
end

function M.senklot(k)
    ring(k,{{0.087,0,C.iron},{0.048,0.184,C.zinc},{0.013,0.238,C.zinc},{0,0.238}},6)
    Fittings.eye(k,0,0.271,0, 0.037,0.009,C.rust)
    k:cord(0.008,C.rope,{0,0.294,0, 0.095,0.202,0, 0.146,0.008,0, 0.258,0.008,0.042})
end

function M.auslegerlicht(k)
    k:post(0,0,0, 0.094,0.041,C.coal)
    k:post(0,0.041,0, 0.077,0.172,C.teal)
    k:post(0,0.213,0, 0.099,0.035,C.iron,0.079)
    k:box(0,0.113,-0.083, 0.166,0.212,0.029,C.navy)
    for i = 1, 3 do k:post(0,0.044+i*0.038,0, 0.079,0.008,C.mint) end
end

function M.ruderblatt(k)
    k:box(0,0.017,0.417, 0.188,0.034,0.446,C.pine)
    k:rod(0,0.021,-0.836, 0,0.021,0.224, 0.021,C.wood,6)
    k:rod(0,0.023,-0.861, 0,0.023,-0.699, 0.023,C.navy,6)
    P.sheet(k,0,0.036,0.553, 0.188,0.067,C.red)
    P.sheet(k,0,0.036,0.461, 0.188,0.043,C.cream)
end

function M.fischwaage(k)
    k:box(0,0.036,0, 0.343,0.072,0.316,C.teal)
    k:post(0,0.072,0, 0.124,0.24,C.mint,0.09)
    k:rod(0,0.207,0.059, 0,0.207,0.157, 0.138,C.teal,12)
    k:rod(0,0.207,0.157, 0,0.207,0.167, 0.114,C.cream,12)
    P.face(k,-0.021,0.236,0.169, 0.012,0.112,C.red,34)
    k:post(0,0.312,0, 0.091,0.084,C.iron)
    Parts.tray(k,0,0.396,0, 0.459,0.096,0.328,C.zinc)
end

function M.schaelbrett(k)
    k:box(0,0.021,0, 0.518,0.042,0.291,C.pine)
    for i = 1, 4 do P.sheet(k,0.039*i-0.19,0.044,0, 0.009,0.201,C.wood,i*4) end
    k:box(0.093,0.053,-0.064, 0.046,0.022,0.161,C.oak)
    k:tri(0.071,0.052,0.014, 0.091,0.052,0.128, 0.119,0.052,0.014,C.tin)
end

return M
