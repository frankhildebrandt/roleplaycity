local M = require("games.linden.scenery.materials")
local Fixtures = require("games.linden.places.cape.fixtures")
local Props = require("games.linden.scenery.corners.props")
local black, grey, ochre, ivory = 0x1e2c31, 0x65736c, 0xc88d42, 0xf1dfb8

local function receiver(k, x)
    k:box(x,1.274,-1.778, 1.37,0.86,0.53,black)
    k:box(x,1.274,-1.505, 1.26,0.77,0.047,grey)
    k:box(x,1.435,-1.467, 1.09,0.256,0.041,0x18ffb961)
    if k.detail > 0 then return end
    k:box(x,1.439,-1.44, 1.05,0.011,0.012,black)
    k:box(x-0.09,1.429,-1.428, 0.021,0.241,0.014,0x922c23)
    for i = -8, 8 do
        k:box(x+i*0.061,1.483,-1.438, 0.008,i%4 == 0 and 0.084 or 0.049,0.014,black)
    end
    for i = -2, 2 do
        local u, r = x+i*0.228, i == 0 and 0.136 or 0.062
        k:tube(u,1.113,-1.511, u,1.113,-1.359, r,r,8,black)
        k:box(u+0.013,1.113+r/2,-1.349, 0.012,r*0.78,0.012,ivory,-0.32)
    end
end

local function scope(k)
    k:box(0,1.364,-1.78, 1.22,1.03,0.64,black)
    k:tube(0,1.37,-1.468, 0,1.37,-1.401, 0.465,0.449,16,grey)
    k:tube(0,1.37,-1.418, 0,1.37,-1.386, 0.37,0.38,16,0x18326854)
    if k.detail > 0 then return end
    for i = 1, 3 do
        Fixtures.ring(k,0,1.37,-1.376, i*0.12-0.007,i*0.12,16,0x188cc191,true)
    end
    k:box(0,1.37,-1.37, 0.714,0.009,0.008,0x188cc191)
    k:box(0,1.37,-1.37, 0.009,0.714,0.008,0x188cc191)
    k:tri(0,1.37,-1.356, 0.31,1.51,-1.356, 0.21,1.645,-1.356,0x185fba89)
    for _, x in ipairs({-0.19,0.12,0.23}) do k:box(x,1.28+x,-1.347, 0.023,0.023,0.009,0x18faffbd) end
end

local function operator(k, x)
    k:tube(x,0,0.14, x,0.092,0.14, 0.276,0.152,8,black)
    k:tube(x,0.09,0.14, x,0.403,0.14, 0.072,0.046,6,grey)
    k:tube(x,0.397,0.14,x,0.419,0.14,0.153,0.245,8,ochre)
    k:tube(x,0.419,0.14,x,0.474,0.14,0.245,0.252,10,0x804d33)
    k:tube(x,0.474,0.14,x,0.494,0.14,0.252,0.224,10,0x915a37)
end

-- Brass key, pencil log and a desk microphone between the two listening posts.
local function instruments(k)
    k:box(-1.39,0.892,-1.142, 0.44,0.071,0.33,black)
    k:box(-1.39,0.964,-1.144, 0.073,0.057,0.346,ochre)
    k:tube(-1.39,0.974,-1.011, -1.39,1.032,-1.011, 0.079,0.079,8,black)
    k:box(0.94,0.869,-1.149, 0.51,0.019,0.366,ivory)
    for i = 0, 4 do k:box(0.924,0.883,-1.247+0.054*i, 0.346-0.036*(i%3),0.008,0.011,grey) end
    k:box(0,0.902,-1.096, 0.32,0.101,0.3,black)
    k:tube(0,0.94,-1.1, 0,1.21,-0.838, 0.033,0.033,6,grey)
    k:box(0,1.26,-0.826, 0.189,0.225,0.134,black)
    for i = -2, 2 do k:box(0,1.26+i*0.034,-0.752, 0.158,0.013,0.019,grey) end
    Props.cup(k,2.02,0.86,-1.231,ivory)
end

return function(k)
    k:box(0,0.793,-1.54, 4.66,0.132,1.276,M.planks+0x956445)
    for s = -1, 1, 2 do
        local x = s*1.436
        k:box(s*1.918,0.39,-1.58, 0.712,0.78,1.166,grey)
        receiver(k,x)
        operator(k,x)
    end
    scope(k)
    if k.detail == 0 then instruments(k) end
end
