local Pressed = require("games.linden.vehicles.custom.pressed")
local Spokes = require("games.linden.vehicles.custom.spokes")
local arm = Spokes.arm
local lacquer = 0x3d000000
local silver, chrome, steel, carbon = lacquer+0xc3cdd0, lacquer+0xe9e8e2, lacquer+0x7d8c93, lacquer+0x23323c

local function star(w, a)
    arm(w, a, {0.15,0.082,0,0.20}, {0.42,0.062,0,0.235}, {w.tip,0.098,0,0.285}, "round", w.paint, w.paint)
end

local function twin(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.15,0.026,s*0.05,0.235}, {0.43,0.027,s*0.068,0.262}, {w.tip,0.037,s*0.098,0.285}, "cut", w.bright, w.paint)
    end
end

local function fork(w, a)
    arm(w, a, {0.15,0.066,0,0.215}, {0.29,0.05,0,0.235}, {0.44,0.062,0,0.255}, "round", w.paint, w.paint, nil, 3)
    for s = -1, 1, 2 do
        arm(w, a, {0.40,0.03,s*0.026,0.251}, {0.55,0.029,s*0.08,0.27}, {w.tip,0.04,s*0.19,0.285}, "round", w.paint, w.paint, nil, 3)
    end
end

local function swirl(w, a)
    arm(w, a, {0.15,0.07,-0.02,0.215}, {0.43,0.052,0.05,0.25}, {w.tip,0.066,0.27,0.285}, "cut", w.bright, w.paint)
end

local function wire(w, a, i)
    local lean = i%2 == 0 and 0.2 or -0.2
    arm(w, a, {0.12,0.010,-lean*0.45,0.29}, {0.35,0.010,lean*0.2,0.27}, {w.tip,0.010,lean,0.20}, "wire", chrome, chrome, 0.02, 1)
    arm(w, a, {0.13,0.010,lean*0.45,0.17}, {0.35,0.010,-lean*0.2,0.15}, {w.tip,0.010,-lean,0.12}, "wire", steel, steel, 0.02, 1)
end

local function rays(w, a)
    arm(w, a, {0.15,0.03,0,0.235}, {0.43,0.024,0,0.262}, {w.tip,0.036,0,0.285}, "round", w.paint, w.paint)
end

local function turbine(w, a)
    arm(w, a, {0.22,0.030,0,0.225}, {0.47,0.044,0.05,0.262}, {w.tip,0.062,0.15,0.28}, "round", w.paint, w.paint, 0.05)
end

local function rally(w, a)
    arm(w, a, {0.15,0.056,0,0.215}, {0.42,0.046,0,0.232}, {w.tip,0.086,0,0.24}, "round", w.paint, w.paint)
end

local function offroad(w, a)
    arm(w, a, {0.15,0.05,0,0.20}, {0.38,0.042,0,0.226}, {w.tip,0.084,0,0.22}, "cut", w.paint, carbon)
end

local function deep(w, a)
    arm(w, a, {0.15,0.095,0,0.16}, {0.36,0.078,0,0.175}, {w.tip,0.115,0,0.165}, "round", w.paint, w.paint, 0.06)
end

local function flash(w, a)
    local elbow = {0.45,0.06,0.105,0.25}
    arm(w, a, {0.15,0.085,0,0.215}, {0.31,0.066,0.065,0.235}, elbow, "cut", w.bright, w.paint, nil, 2)
    arm(w, a, elbow, {0.59,0.05,0.045,0.268}, {w.tip,0.058,-0.03,0.285}, "cut", w.bright, w.paint, nil, 2)
end

local function propeller(w, a)
    arm(w, a, {0.14,0.12,0,0.20}, {0.44,0.13,0.05,0.25}, {w.tip,0.25,0.15,0.262}, "round", w.paint, w.paint, nil, 5)
end

local function crown(w, a)
    for s = -1, 1, 2 do
        arm(w, a, {0.15,0.02,s*0.022,0.235}, {0.45,0.021,s*0.075,0.262}, {w.tip,0.028,s*0.175,0.285}, "round", w.paint, w.paint)
    end
end

local function petal(w, a)
    arm(w, a, {0.14,0.08,0,0.21}, {0.43,0.185,0,0.252}, {w.tip,0.15,0,0.272}, "round", w.paint, w.paint, nil, 6)
end

local spectrum = {0xfa5940, 0xfe9329, 0xfad74c, 0x8ed945, 0x28ce9b, 0x46cde5,
                  0x3780e0, 0x6757ea, 0xac64dc, 0xf1609e}
local function prism(w, a, i)
    local colour = lacquer + spectrum[i]
    arm(w, a, {0.15,0.04,0,0.235}, {0.44,0.033,-0.02,0.262}, {w.tip,0.05,-0.11,0.285}, "round", colour, colour)
end

-- A closed aerodynamic disc with a ring of narrow slots.
local function moon(w, a, i, count)
    local depth = function(r) return 0.315 - 0.16*(r-0.2)^2 end
    Spokes.sector(w, a, count, {inner = 0.38, at = 0.5, high = 0.05, wide = 0.018, lean = 0.02}, depth, w.paint, carbon)
    if i == 1 then
        w:turn(24, {{depth(0.38),0.381}, {depth(0.26),0.26,w.paint}, {0.317,0.15,w.paint}, {0.322,0.14,silver}, {0.326,0,silver}})
    end
end

-- "bore" is the clear radius inside the lip in tyre radii, "hub" gives depth, radius and bolts of the middle.
return {
    {name = "Serienrad"},
    {name = "Fünfstern", bore = 0.715, count = 5, draw = star, hub = {0.205,0.20,5}},
    {name = "Doppelklinge", bore = 0.715, count = 5, draw = twin, hub = {0.24,0.19,5}},
    {name = "Gabelstern", bore = 0.71, count = 5, draw = fork, hub = {0.22,0.19,5}},
    {name = "Wirbel", bore = 0.71, count = 7, draw = swirl, hub = {0.22,0.20,5}},
    {name = "Drahtkreuz", bore = 0.62, count = 24, draw = wire, lip = chrome, lock = {0.25,0.13}},
    {name = "Sonnenstrahl", bore = 0.70, count = 15, draw = rays, hub = {0.24,0.20,5}},
    {name = "Turbine", bore = 0.69, count = 18, draw = turbine, hub = {0.23,0.25,5}},
    {name = "Mondkappe", bore = 0.61, count = 20, draw = moon, solid = true},
    {name = "Weißwand", bore = 0.53, count = 8, draw = Pressed.rim({at = 0.455, high = 0.022, wide = 0.045}, Pressed.domed), whitewall = true, lip = chrome},
    {name = "Stahlrad", bore = 0.60, count = 10, draw = Pressed.rim({at = 0.47, high = 0.045, wide = 0.055}, Pressed.bolted), tone = 0x59656c},
    {name = "Rallyekranz", bore = 0.655, count = 8, draw = rally, lip = chrome, hub = {0.22,0.21,4}},
    {name = "Schwerlast", bore = 0.62, count = 8, draw = Pressed.rim({at = 0.49, high = 0.055, wide = 0.075}, Pressed.flanged)},
    {name = "Geländering", bore = 0.56, count = 8, draw = offroad, ring = true, hub = {0.205,0.20,6}},
    {name = "Tiefbett", bore = 0.68, count = 5, draw = deep, lip = chrome, deep = true, hub = {0.165,0.21,5}},
    {name = "Blitz", bore = 0.715, count = 5, draw = flash, hub = {0.22,0.20,5}},
    {name = "Dreiflügel", bore = 0.69, count = 3, draw = propeller, hub = {0.205,0.20,6}},
    {name = "Krone", bore = 0.70, count = 9, draw = crown, hub = {0.24,0.19,5}},
    {name = "Vierblatt", bore = 0.66, count = 4, draw = petal, hub = {0.215,0.19,4}},
    {name = "Farbfächer", bore = 0.715, count = 10, draw = prism, hub = {0.24,0.19,5}},
}
