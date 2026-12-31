local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local P = require("games.linden.scenery.traces.paint")
local Fittings = require("games.linden.scenery.traces.fittings")
local ring = require("games.linden.scenery.traces.ring")
local M = {}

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

function M.anker(k)
    k:rod(0,0.042,-0.296, 0,0.042,0.263, 0.042,C.iron,6)
    k:rod(-0.216,0.044,-0.189, 0.216,0.044,-0.189, 0.028,C.rust,6)
    k:cord(0.033,C.iron,{-0.278,0.04,0.073, -0.177,0.04,0.214, 0,0.04,0.26,
                      0.177,0.04,0.214, 0.278,0.04,0.073})
    k:tri(0.178,0.041,0.118, 0.327,0.041,0.152, 0.278,0.041,-0.042,C.rust)
    k:tri(-0.327,0.041,0.152, -0.178,0.041,0.118, -0.278,0.041,-0.042,C.rust)
    k:loop(0,0.033,-0.347, 0.069,0.069,0.019,C.zinc)
end

function M.fender(k)
    k:rod(-0.212,0.114,0, 0.182,0.114,0, 0.114,C.cream,8)
    for s = -1, 1, 2 do
        local x = s == 1 and 0.182 or -0.212
        k:tube(x,0.114,0, x+s*0.079,0.114,0, 0.114,0.051,8,C.blue)
        k:box(x+s*0.102,0.114,0, 0.056,0.076,0.04,C.navy)
    end
    k:cord(0.014,C.rope,{0.281,0.115,0, 0.347,0.014,0.057, 0.298,0.014,0.179})
end

function M.spierboje(k)
    k:post(0,0,0, 0.121,0.139,C.red,0.191)
    k:post(0,0.139,0, 0.191,0.077,C.cream,0.181)
    k:post(0,0.216,0, 0.181,0.154,C.coral,0.038)
    k:post(0,0.37,0, 0.026,0.432,C.iron,0.018,6)
    k:tri(0,0.801,0, 0.22,0.711,0, 0,0.643,0,C.yellow)
    k:tri(0,0.801,0, 0,0.643,0, 0.22,0.711,0,C.yellow)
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

function M.sturmlicht(k)
    k:post(0,0,0, 0.113,0.08,C.red,0.089)
    k:post(0,0.08,0, 0.068,0.143,0xe6be72,0.061)
    k:post(0,0.223,0, 0.103,0.051,C.red,0.061)
    k:post(0,0.274,0, 0.059,0.056,C.iron)
    for s = -1, 1, 2 do
        k:rod(s*0.09,0.054,0, s*0.09,0.235,0, 0.012,C.iron)
        k:rod(s*0.051,0.076,0.064, -s*0.055,0.239,0.064, 0.006,C.iron,4)
    end
    Parts.handle(k,0,0.23,0,0.188,0.194,0.008,C.zinc)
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
