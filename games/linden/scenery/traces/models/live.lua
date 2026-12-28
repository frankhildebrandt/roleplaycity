local P = require("games.linden.scenery.traces.paint")
local Parts = require("games.linden.scenery.traces.parts")
local C = require("games.linden.scenery.traces.palette")
local M = {}

-- A hard case with a waisted shell, brass latches and a piece of tape across a split.
function M.gitarrenkoffer(k)
    local x, y = 0.157, 0
    k:box(0,0.008,0, 0.314,0.016,0.167,C.iron)
    for _, section in ipairs({{0.216,0.088},{0.216,0.251},{0.143,0.347},{0.167,0.448},
                              {0.071,0.567},{0.071,1.116},{0.051,1.148}}) do
        local u, v = unpack(section)
        for s = -1, 1, 2 do
            local z = s*0.082
            k:tri(-x*s,y,z, x*s,y,z, u*s,v,z,C.coal)
            k:tri(-x*s,y,z, u*s,v,z, -u*s,v,z,C.coal)
            k:tri(x*s,y,z, x*s,y,-z, u*s,v,-z,C.iron)
            k:tri(x*s,y,z, u*s,v,-z, u*s,v,z,C.iron)
        end
        x, y = u, v
    end
    k:box(0,1.147,0, 0.105,0.008,0.166,C.iron)
    k:cord(0.015,C.oak,{0.071,0.606,0, 0.141,0.606,0, 0.141,0.788,0, 0.071,0.788,0})
    for _, v in ipairs({0.167,0.631,0.973}) do
        k:box(v < 0.3 and -0.216 or -0.071,v,0, 0.018,0.043,0.098,C.ochre)
    end
    P.face(k,-0.073,0.154,0.084, 0.194,0.041,C.tin,-19)
    P.face(k,0.047,0.322,0.085, 0.103,0.103,C.red,45)
    P.face(k,0.041,0.313,0.086, 0.043,0.067,C.coal,32)
end

function M.verstaerker(k)
    k:box(0,0.263,0, 0.599,0.51,0.273,C.coal)
    k:box(0,0.231,0.142, 0.549,0.387,0.019,0x151f26)
    k:rod(0,0.223,0.152, 0,0.223,0.155, 0.174,0x32353a,12)
    k:rod(0,0.223,0.155, 0,0.223,0.158, 0.059,0x181b24,8)
    for i = -4, 4 do P.face(k,0,0.231+i*0.042,0.159, 0.545,0.009,C.iron) end
    for s = -1, 1, 2 do
        k:box(s*0.245,0.01,0, 0.077,0.02,0.23,C.iron)
        k:box(s*0.279,0.49,0.11, 0.044,0.061,0.059,C.zinc)
    end
    P.face(k,-0.039,0.472,0.138, 0.386,0.046,C.ochre)
    for i = -2, 2 do k:rod(i*0.059-0.049,0.475,0.14, i*0.059-0.049,0.475,0.166, 0.018,C.coal,6) end
    Parts.handle(k,0,0.518,0,0.202,0.042,0.018,C.iron)
end

function M.plattenkiste(k)
    Parts.tray(k,0,0,0, 0.384,0.177,0.311,0x643742)
    local sleeves = {C.cream,C.blue,C.red,C.iron,C.yellow,C.mint,C.violet}
    for i, color in ipairs(sleeves) do
        k:box(0,0.179,i*0.035-0.14, 0.321,0.317,0.019,color)
    end
    k:rod(0,0.211,0.114, 0,0.211,0.119, 0.118,0x191c29,11)
    k:rod(0,0.211,0.119, 0,0.211,0.123, 0.038,C.coral)
    for s = -1, 1, 2 do P.face(k,s*0.137,0.087,0.157, 0.021,0.167,C.oak) end
    P.face(k,0,0.089,0.158, 0.144,0.049,C.cream,-4)
end

function M.klinkenkabel(k)
    k:loop(0,0.009,0, 0.166,0.123,0.009,C.coal)
    k:loop(0.027,0.027,0, 0.151,0.128,0.009,C.iron)
    k:cord(0.009,C.coal,{0.161,0.009,0, 0.193,0.009,-0.117, 0.291,0.012,-0.091})
    k:rod(0.285,0.012,-0.093, 0.346,0.012,-0.081, 0.012,C.red)
    k:rod(0.346,0.012,-0.081, 0.382,0.012,-0.073, 0.005,C.zinc)
    k:box(-0.141,0.019,0, 0.078,0.038,0.039,C.ochre)
end

function M.setliste(k)
    P.sheet(k,0,0.004,0, 0.216,0.306,C.paper)
    for i = 1, 8 do
        P.sheet(k,-0.02,0.005,i*0.027-0.122, 0.073+i%3*0.027,0.009,C.coal,3-i%4*2)
        if i < 6 then P.sheet(k,0.063,0.006,i*0.027-0.122, 0.032,0.008,C.red,39) end
    end
    P.sheet(k,-0.046,0.007,-0.141, 0.103,0.021,C.iron,-7)
    k:tri(-0.108,0.004,0.151, -0.047,0.022,0.107, -0.108,0.004,0.064,C.cream)
end

function M.trommelstock(k)
    k:tube(-0.206,0.009,-0.012, 0.164,0.009,0.073, 0.009,0.005,6,C.pine)
    k:ball(0.166,0.009,0.073,0.009,C.wood)
    k:rod(-0.175,0.009,0.085, -0.039,0.022,0.013, 0.009,C.wood)
    k:tube(-0.048,0.022,0.018, -0.014,0.027,-0.007, 0.006,0,4,C.pine)
    k:tube(-0.009,0.009,-0.051, 0.179,0.009,-0.116, 0.009,0.005,6,C.wood)
    k:ball(0.181,0.009,-0.116,0.009,C.pine)
end

function M.konzertband(k)
    k:loop(-0.034,0.012,0, 0.047,0.034,0.012,C.violet)
    k:box(0.061,0.004,0.015, 0.126,0.008,0.021,C.violet,-19)
    k:box(0.014,0.014,0, 0.024,0.028,0.033,C.tin)
    for i = 1, 3 do P.sheet(k,0.041+i*0.021,0.009,0.009+i*0.007, 0.006,0.019,C.mint,-19) end
end

return M
