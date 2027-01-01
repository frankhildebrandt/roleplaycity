local Pressed = require("games.linden.vehicles.custom.pressed")
local arm = require("games.linden.vehicles.custom.spokes").arm

local function blades(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.15,0.042,s*0.04,0.225}, {0.42,0.036,s*0.066,0.255}, {w.tip,0.062,s*0.13,0.287}, "cut", w.bright, w.paint)
    end
end

local function ten(w, a)
    arm(w, a, {0.15,0.042,0,0.235}, {0.43,0.034,0,0.26}, {w.tip,0.052,0,0.285}, "round", w.paint, w.paint)
end

local function branches(w, a)
    arm(w, a, {0.15,0.064,0,0.22}, {0.27,0.05,0,0.238}, {0.40,0.056,0,0.255}, "round", w.paint, w.paint, nil, 3)
    for s = -1, 1, 2 do
        arm(w, a, {0.37,0.029,s*0.024,0.252}, {0.52,0.028,s*0.066,0.268}, {w.tip,0.044,s*0.15,0.285}, "round", w.paint, w.paint, nil, 3)
    end
end

local function broad(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.15,0.044,s*0.042,0.225}, {0.42,0.036,s*0.05,0.255}, {w.tip,0.05,s*0.072,0.28}, "cut", w.bright, w.paint)
    end
end

local function chunky(w, a)
    arm(w, a, {0.15,0.07,0,0.21}, {0.36,0.058,0,0.235}, {w.tip,0.10,0,0.245}, "round", w.paint, w.paint)
end

local function vee(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.15,0.03,s*0.02,0.225}, {0.44,0.026,s*0.085,0.258}, {w.tip,0.036,s*0.19,0.287}, "cut", w.bright, w.paint)
    end
end

local function blade(w, a)
    arm(w, a, {0.13,0.082,0,0.19}, {0.42,0.062,0,0.235}, {w.tip,0.118,0,0.288}, "round", w.paint, w.paint, nil, 5)
end

-- The wheel each model leaves the factory with, in garage order without the cycles. See rims.lua for the fields,
-- "tone" is the colour of the metal and "caliper" that of the brake.
return {
    [1] = {bore = 0.59, count = 14, draw = Pressed.rim({at = 0.475, high = 0.042, wide = 0.048}, Pressed.bolted), tone = 0xb4babb},
    [2] = {bore = 0.71, count = 5, draw = blades, hub = {0.23,0.19,5}, tone = 0x3b4247, caliper = 0xb3261e},
    [3] = {bore = 0.70, count = 10, draw = ten, hub = {0.24,0.19,5}, tone = 0xc9ced0},
    [4] = {bore = 0.69, count = 5, draw = branches, hub = {0.225,0.19,5}, tone = 0xaab1b5},
    [5] = {bore = 0.68, count = 5, draw = broad, hub = {0.23,0.20,5}, tone = 0x343b40},
    [6] = {bore = 0.57, count = 6, draw = chunky, hub = {0.215,0.21,6}, tone = 0x8b9294},
    [7] = {bore = 0.62, count = 7, draw = Pressed.rim({at = 0.47, high = 0.085, wide = 0.062, lean = 0.055}, Pressed.bolted), tone = 0xbfc4c5},
    [8] = {bore = 0.64, count = 10, draw = Pressed.rim({at = 0.50, high = 0.042, wide = 0.046}, Pressed.flanged), tone = 0xa9aeae},
    [9] = {bore = 0.64, count = 10, draw = Pressed.rim({at = 0.50, high = 0.042, wide = 0.046}, Pressed.flanged), tone = 0xdadedd},
    [10] = {bore = 0.72, count = 5, draw = vee, hub = {0.23,0.18,5}, tone = 0x2b3136, caliper = 0xb3261e},
    [11] = {bore = 0.57, count = 10, draw = Pressed.rim({at = 0.475, high = 0.018, wide = 0.042}, Pressed.domed), tone = 0xe6dcc4, lip = 0x3de9e8e2},
    [16] = {bore = 0.735, count = 5, draw = blade, lock = {0.20,0.20}, tone = 0xb9bfc2, caliper = 0xe0a81c},
    [17] = {bore = 0.60, count = 10, draw = Pressed.rim({at = 0.475, high = 0.034, wide = 0.05}, Pressed.bolted), tone = 0xb4babb},
}
