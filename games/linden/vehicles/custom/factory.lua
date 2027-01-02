local Pressed = require("games.linden.vehicles.custom.pressed")
local arm = require("games.linden.vehicles.custom.spokes").arm

local function lattice(w, a)
    arm(w, a, {0.15,0.024,0,0.232}, {0.28,0.022,0,0.246}, {0.40,0.026,0,0.258}, "cut", w.bright, w.paint, 0.06, 2)
    for s = -1, 1, 2 do
        arm(w, a, {0.37,0.015,s*0.010,0.255}, {0.54,0.014,s*0.075,0.272}, {w.tip,0.019,s*0.19,0.287}, "cut", w.bright, w.paint, 0.05, 2)
    end
end

local function slender(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.15,0.018,s*0.022,0.235}, {0.43,0.017,s*0.036,0.262}, {w.tip,0.024,s*0.074,0.287}, "cut", w.bright, w.paint, 0.06, 3)
    end
end

local function twisted(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.15,0.022,s*0.024,0.23}, {0.43,0.019,0.03+s*0.04,0.262}, {w.tip,0.028,0.15+s*0.072,0.287}, "round", w.paint, w.paint, 0.065)
    end
end

local function vee(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.15,0.032,s*0.022,0.225}, {0.44,0.026,s*0.085,0.258}, {w.tip,0.038,s*0.185,0.287}, "round", w.paint, w.paint)
    end
end

local function chunky(w, a)
    arm(w, a, {0.15,0.07,0,0.21}, {0.36,0.058,0,0.235}, {w.tip,0.10,0,0.245}, "round", w.paint, w.paint)
end

local function petal(w, a)
    arm(w, a, {0.15,0.072,0,0.215}, {0.40,0.084,0.012,0.25}, {w.tip,0.118,0.055,0.278}, "cut", w.bright, w.paint, 0.09, 5)
end

local function split(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.13,0.034,s*0.036,0.20}, {0.40,0.034,s*0.074,0.236}, {w.tip,0.05,s*0.088,0.288}, "cut", w.bright, w.paint, 0.09, 5)
    end
end

-- A curved arm with a thin feather beside it, like the spread wing of a diving bird.
local function feather(w, a)
    arm(w, a, {0.15,0.046,-0.01,0.212}, {0.42,0.03,-0.022,0.25}, {w.tip,0.034,-0.1,0.288}, "cut", w.bright, w.paint, 0.07, 4)
    arm(w, a, {0.33,0.016,0.006,0.24}, {0.53,0.017,0.062,0.264}, {w.tip,0.024,0.17,0.288}, "cut", w.bright, w.paint, 0.05, 3)
end

-- A narrower one that leans the other way, with its feather on the other side.
local function feathered(w, a)
    arm(w, a, {0.14,0.032,0,0.19}, {0.40,0.017,0.012,0.243}, {w.tip,0.022,0.062,0.288}, "cut", w.bright, w.paint, 0.07, 4)
    arm(w, a, {0.33,0.012,0.004,0.226}, {0.53,0.012,-0.052,0.262}, {w.tip,0.018,-0.108,0.288}, "cut", w.bright, w.paint, 0.05, 3)
end

local function sabre(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.14,0.034,s*0.036-0.03,0.205}, {0.42,0.03,s*0.066+0.035,0.245}, {w.tip,0.042,s*0.088+0.17,0.288}, "cut", w.bright, w.paint, 0.085, 5)
    end
end

-- The wheel each model leaves the factory with, in garage order without the cycles. See rims.lua for the fields,
-- "tone" is the colour of the metal and "caliper" that of the brake. "cap" gives depth and size of the maker's sign.
local wheels = {
    [1] = {bore = 0.59, count = 14, cap = {0.218, 0.075}, draw = Pressed.rim({at = 0.475, high = 0.042, wide = 0.048}, Pressed.bolted), tone = 0xb4babb},
    [2] = {bore = 0.71, count = 10, cap = {0.262, 0.085}, draw = lattice, hub = {0.235,0.19,5}, tone = 0x30363b, caliper = 0xb3261e},
    [3] = {bore = 0.70, count = 10, cap = {0.267, 0.085}, draw = slender, hub = {0.24,0.19,5}, tone = 0x596268},
    [4] = {bore = 0.69, count = 7, cap = {0.262, 0.085}, draw = twisted, hub = {0.235,0.19,5}, tone = 0xb3a68a},
    [5] = {bore = 0.68, count = 5, cap = {0.257, 0.085}, draw = vee, hub = {0.23,0.19,5}, tone = 0x2a2f33, caliper = 0xb3261e},
    [6] = {bore = 0.57, count = 6, cap = {0.242, 0.085}, draw = chunky, hub = {0.215,0.21,6}, tone = 0x8b9294},
    [7] = {bore = 0.62, count = 7, cap = {0.218, 0.075}, draw = Pressed.rim({at = 0.47, high = 0.085, wide = 0.062, lean = 0.055}, Pressed.bolted), tone = 0xbfc4c5},
    [8] = {bore = 0.64, count = 10, cap = {0.242, 0.115}, draw = Pressed.rim({at = 0.50, high = 0.042, wide = 0.046}, Pressed.flanged), tone = 0xa9aeae},
    [9] = {bore = 0.64, count = 10, cap = {0.242, 0.115}, draw = Pressed.rim({at = 0.50, high = 0.042, wide = 0.046}, Pressed.flanged), tone = 0xdadedd},
    [10] = {bore = 0.72, count = 5, cap = {0.252, 0.085}, draw = petal, hub = {0.225,0.19,5}, tone = 0x2b3136, caliper = 0xb3261e},
    [11] = {bore = 0.57, count = 10, cap = {0.293, 0.14}, draw = Pressed.rim({at = 0.475, high = 0.018, wide = 0.042}, Pressed.domed), tone = 0xe6dcc4, lip = 0x3de9e8e2},
    [16] = {bore = 0.735, count = 5, cap = {0.254, 0.062}, draw = split, lock = {0.20,0.20}, tone = 0x9aa2a7, caliper = 0xe0a81c},
    [17] = {bore = 0.60, count = 10, cap = {0.218, 0.075}, draw = Pressed.rim({at = 0.475, high = 0.034, wide = 0.05}, Pressed.bolted), tone = 0xb4babb},
    [18] = {bore = 0.74, count = 5, cap = {0.252, 0.085}, draw = sabre, hub = {0.225,0.19,5}, tone = 0x3a4247, caliper = 0xf2b632},
    [19] = {bore = 0.735, count = 7, cap = {0.256, 0.062}, draw = feather, lock = {0.205,0.19}, tone = 0x59636a, caliper = 0xf2b632},
    [20] = {bore = 0.75, count = 9, cap = {0.254, 0.062}, draw = feathered, lock = {0.20,0.20}, tone = 0x3a4147, caliper = 0xf2b632},
}
for kind, rim in pairs(wheels) do rim.kind = kind end

return wheels
