local P = require("games.linden.scenery.traces.paint")
local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local ring = require("games.linden.scenery.traces.ring")
local Fittings = require("games.linden.scenery.traces.fittings")
local M = {}

function M.holzpalette(k)
    for i = -1, 1 do k:box(i*0.484,0.071,0, 0.116,0.094,0.64,C.oak) end
    for i = -2, 2 do
        k:box(0,0.135,i*0.131, 1.152,0.034,0.114,i == 1 and C.pine or C.wood)
    end
    for i = -1, 1 do k:box(0,0.012,i*0.253, 1.152,0.024,0.128,C.wood) end
    P.sheet(k,-0.461,0.153,0.13, 0.104,0.051,C.teal)
end

function M.bruchkiste(k)
    k:box(0,0.023,0, 0.832,0.046,0.521,C.oak)
    for s = -1, 1, 2 do
        k:box(s*0.392,0.221,0, 0.048,0.35,0.521,C.wood)
        for t = -1, 1, 2 do k:box(s*0.331,0.229,t*0.182, 0.072,0.366,0.064,C.oak) end
    end
    for i = 1, 3 do
        k:box(0,0.118*i,-0.237, 0.736,0.094,0.042,C.wood)
        if i ~= 2 then k:box(0,0.118*i,0.237, 0.736,0.094,0.042,C.pine) end
    end
    k:box(-0.219,0.236,0.237, 0.298,0.094,0.042,C.pine)
    k:tri(-0.07,0.189,0.258, 0.063,0.213,0.258, -0.07,0.283,0.258,C.pine)
    k:box(0.281,0.236,0.237, 0.174,0.094,0.042,C.wood)
    k:box(0.037,0.071,0.017, 0.319,0.05,0.082,C.pine,36)
end

function M.frachtplombe(k)
    k:box(0,0.261,0, 0.916,0.522,0.594,C.wood)
    for s = -1, 1, 2 do
        k:box(0.318*s,0.265,0, 0.058,0.53,0.606,C.iron)
        k:box(0.318*s,0.296,0.311, 0.089,0.108,0.016,C.zinc)
    end
    k:box(0,0.545,0, 0.946,0.046,0.61,C.pine)
    P.face(k,-0.077,0.33,0.299, 0.265,0.178,C.paper,-5)
    for i = 1, 3 do P.face(k,-0.072,0.391-i*0.034,0.301, 0.185,0.012,C.oak,-5) end
    k:rod(0.32,0.321,0.319, 0.32,0.321,0.351, 0.029,C.red,7)
end

function M.eiskiste(k)
    Parts.tray(k,0,0,0, 0.682,0.221,0.428,0xe3dbc6,0.041)
    k:box(0,0.113,0, 0.599,0.144,0.345,0xa0bab8)
    for i = -2, 2 do
        k:box(i*0.096,0.205,i%2*0.137-0.058, 0.108,0.044,0.093,C.tin,i*17)
    end
    for s = -1, 1, 2 do k:box(0,0.147,s*0.218, 0.623,0.047,0.01,C.blue) end
end

-- The unfastened webbing curls up along the middle, both edges resting on the quay.
function M.spannband(k)
    local x,z = 1,0
    for i = 1, 12 do
        local a = i*math.pi/6
        local u,v = math.cos(a),math.sin(a)
        for side = -1, 1, 2 do
            local w,d = 0.256+side*0.012,0.138+side*0.012
            local p,q,r,s = x,z,u,v
            if side < 0 then p,q,r,s = u,v,x,z end
            k:tri(p*w-0.081,0,q*d, p*0.256-0.081,0.011,q*0.138, r*0.256-0.081,0.011,s*0.138,C.ochre)
            k:tri(p*w-0.081,0,q*d, r*0.256-0.081,0.011,s*0.138, r*w-0.081,0,s*d,C.ochre)
        end
        x,z = u,v
    end
    k:box(0.178,0.024,0, 0.119,0.048,0.071,C.iron)
    k:box(0.218,0.055,0, 0.14,0.018,0.054,C.zinc)
    k:box(0.349,0.007,0.035, 0.251,0.012,0.034,C.yellow,-16)
end

function M.packstroh(k)
    k:box(0,0.147,0, 0.546,0.294,0.371,0xc79954)
    for s = -1, 1, 2 do
        k:box(s*0.143,0.151,0, 0.025,0.302,0.39,C.rope)
        for i = 0, 3 do
            k:rod(s*0.267,0.13+i*0.029,0.116, s*(0.317+i*0.014),0.153+i*0.022,0.14,
                  0.008,i%2 == 0 and C.yellow or C.pine,3)
        end
    end
end

function M.segelsack(k)
    k:post(0,0,0, 0.174,0.167,C.navy,0.192,8)
    k:post(0,0.167,0, 0.192,0.321,C.paper,0.171,8)
    k:post(0,0.488,0, 0.171,0.111,C.paper,0.091)
    k:post(0,0.599,0, 0.097,0.03,C.rope)
    k:post(0,0.629,0, 0.086,0.074,C.cream,0.132,7)
    k:cord(0.013,C.navy,{0,0.608,0.089, 0.062,0.575,0.181, 0.049,0.377,0.211, -0.013,0.314,0.226})
end

local staves = {
    {0.238,0,C.wood}, {0.294,0.361,C.wood}, {0.238,0.723,C.wood},
    {0.183,0.723,C.pine}, {0.183,0.732,C.pine}, {0,0.732},
}

function M.fassdaube(k)
    ring(k,staves,11)
    k:post(0,0.1,0, 0.266,0.046,C.iron,0.269,11)
    k:post(0,0.541,0, 0.274,0.047,C.iron,0.268,11)
    k:post(0.122,0.732,0, 0.039,0.022,C.oak)
end

function M.sackkarre(k)
    k:box(0,0.019,0.061, 0.428,0.038,0.321,C.red)
    for s = -1, 1, 2 do
        k:rod(s*0.158,0.111,-0.132, s*0.228,0.111,-0.132, 0.111,C.coal,9)
        k:rod(s*0.228,0.111,-0.132, s*0.236,0.111,-0.132, 0.056,C.zinc,7)
        k:rod(s*0.137,0.031,-0.084, s*0.137,1.13,-0.166, 0.023,C.red)
        k:rod(s*0.137,1.13,-0.166, s*0.137,1.133,-0.319, 0.026,C.iron)
    end
    for i = 1, 3 do k:box(0,i*0.26,-0.083-i*0.02, 0.272,0.06,0.027,C.red) end
end

function M.wellblech(k)
    for i = -4, 4 do
        k:box(i*0.096,0.569,i%2*0.043-0.021, 0.096,1.138,0.048,i%2 == 1 and C.zinc or 0x7d8988)
    end
    for i = 0, 2 do
        local x = -0.288+0.192*i
        k:tri(x-0.034,1.14,0.048, x-0.012,0.875+i*0.064,0.048, x+0.031,1.14,0.048,C.rust)
    end
end

function M.faltplane(k)
    for i = 0, 2 do k:box(0,i*0.069+0.0345,0, 0.814-i*0.063,0.069,0.503,C.teal,2*i) end
    k:tri(-0.219,0.211,0.252, 0.258,0.023,0.296, 0.323,0.207,0.226,C.mint)
    for s = -1, 1, 2 do k:box(s*0.286,0.108,0, 0.034,0.216,0.56,C.ochre) end
end

function M.paketrolle(k)
    k:rod(-0.484,0.087,0, 0.484,0.087,0, 0.084,C.rope,9)
    for s = -1, 1, 2 do k:rod(s*0.484,0.087,0, s*0.514,0.087,0, 0.087,C.red,9) end
    k:rod(-0.18,0.087,0, -0.046,0.087,0, 0.086,C.cream,9)
end

function M.umreifung(k)
    for i = 0, 2 do k:box(0,0.061+i*0.122,0, 0.827,0.122,0.436,C.pine) end
    for i = 0, 2 do P.face(k,0,i*0.122+0.014,0.22, 0.823,0.014,C.oak) end
    k:box(-0.28,0.189,0, 0.041,0.378,0.459,C.teal)
    k:box(0.159,0.375,0, 0.026,0.018,0.459,C.teal)
    k:cord(0.012,C.teal,{0.159,0.375,0.229, 0.241,0.242,0.275, 0.387,0.077,0.31, 0.426,0.012,0.307})
end

return M
