local tau = 2*math.pi
local silver, chrome, steel, carbon = 0xc3cdd0, 0xf6f1db, 0x7d8c93, 0x23323c

local function standard(w, a)
    w:spoke(a, {0.17,0.31}, {w.tip,0.093,0.13}, silver, w.paint)
end

local function star(w, a)
    w:spoke(a, {0.17,0.56,0,0.22}, {w.tip,0.068,0,0.276}, w.paint, chrome)
end

local function twin(w, a)
    for s = -1, 1, 2 do
        w:spoke(a, {0.17,0.12,s*0.32}, {w.tip,0.05,s*0.12}, w.paint, silver)
    end
end

local function fork(w, a)
    w:spoke(a, {0.17,0.24}, {0.387,0.142}, w.paint)
    for s = -1, 1, 2 do
        w:spoke(a, {0.387,0.071,s*0.071}, {w.tip,0.052,s*0.34}, silver, chrome)
    end
end

local function swirl(w, a)
    local elbow = {0.438,0.111,0.35,0.237}
    w:spoke(a, {0.17,0.37}, elbow, w.paint, w.contrast)
    w:spoke(a, elbow, {w.tip,0.055,0.46,0.276}, w.paint, w.contrast)
end

local function wire(w, a)
    w:spoke(a, {0.17,0.053}, {w.tip,0.021,0.54}, chrome)
    w:spoke(a, {0.17,0.053,0,0.187}, {w.tip,0.021,-0.54,0.197}, steel)
end

local function rays(w, a)
    w:spoke(a, {0.17,0.085}, {w.tip,0.06}, chrome, silver)
    w:spoke(a, {0.17,0.082,0.196}, {w.tip,0.025,0.196}, w.paint)
end

local function turbine(w, a)
    w:spoke(a, {0.17,0.235,0,0.184}, {w.tip,0.175,0.36,0.27}, w.paint, carbon)
end

local function dome(w)
    w:turn(24, {{0.21,w.tip}, {0.274,0.52,silver}, {0.276,0.445,w.paint},
                {0.317,0.33,chrome}, {0.327,0.18,silver}, {0.329,0,w.paint}})
end

-- Join neighbouring sectors around a punched opening, folding its edge into the dish.
local function pressed(w, a, _, count)
    local half = tau/(2*count)
    local r, gap, point = w.tip, half*0.54, w.point
    local start, stop = 0.36, r-0.053
    local outer = {
        point(0.255,0.17,a-half), point(0.251,r,a-half), point(0.251,r,a),
        point(0.251,r,a+half), point(0.255,0.17,a+half), point(0.255,0.17,a),
    }
    local hole = {
        point(0.215,start+0.03,a-gap), point(0.215,stop-0.027,a-gap), point(0.215,stop,a),
        point(0.215,stop-0.027,a+gap), point(0.215,start+0.03,a+gap), point(0.215,start,a),
    }
    for i = 1, 6 do
        local j = i%6+1
        w:quad(outer[i], outer[j], hole[j], hole[i], w.enamel or steel)
    end
end

local function rally(w, a)
    w:spoke(a, {0.17,0.35}, {w.tip,0.176}, chrome)
    w:spoke(a+tau/16, {0.17,0.043}, {w.tip,0.043}, w.paint)
end

local function offroad(w, a)
    local elbow = {0.38,0.073,-0.12}
    w:spoke(a, {0.17,0.23}, elbow, carbon, steel)
    w:spoke(a, elbow, {w.tip,0.185}, w.paint, carbon)
end

local function deep(w, a)
    w:spoke(a, {0.17,0.373,0,0.225}, {w.tip,0.136,0,0.149}, w.paint)
end

local function flash(w, a)
    local corner = {0.428,0.173,0.37}
    w:spoke(a, {0.17,0.43}, corner, w.paint, silver)
    w:spoke(a, corner, {w.tip,0.08,-0.2}, w.contrast, w.paint)
end

local function propeller(w, a)
    local shoulder = {0.51,0.396,0.24,0.215}
    w:spoke(a, {0.17,0.76}, shoulder, w.paint, silver)
    w:spoke(a, shoulder, {w.tip,0.252,0.41}, w.paint, chrome)
end

local function crown(w, a)
    for s = -1, 1, 2 do
        w:spoke(a, {0.17,0.072,0.153*s}, {w.tip,0.064,0.321*s}, w.paint, chrome)
    end
end

local function petal(w, a)
    local lobe = {0.493,0.403}
    w:spoke(a, {0.17,0.223}, lobe, w.paint, w.contrast)
    w:spoke(a, lobe, {w.tip,0.093}, w.paint, w.contrast)
end

local spectrum = {0xfa5940, 0xfe9329, 0xfad74c, 0x8ed945, 0x28ce9b, 0x46cde5,
                  0x3780e0, 0x6757ea, 0xac64dc, 0xf1609e}
local function prism(w, a, i)
    w:spoke(a, {0.17,0.236}, {w.tip,0.109,-0.21}, spectrum[i], w.paint)
end

-- The bore measures the clear radius inside the lip, in tyre radii.
return {
    {name = "Serienrad", bore = 0.605, count = 6, draw = standard},
    {name = "Fünfstern", bore = 0.724, count = 5, draw = star},
    {name = "Doppelklinge", bore = 0.705, count = 5, draw = twin},
    {name = "Gabelstern", bore = 0.71, count = 5, draw = fork},
    {name = "Wirbel", bore = 0.718, count = 7, draw = swirl},
    {name = "Drahtkreuz", bore = 0.61, count = 14, draw = wire, lip = steel},
    {name = "Sonnenstrahl", bore = 0.692, count = 8, draw = rays},
    {name = "Turbine", bore = 0.697, count = 12, draw = turbine},
    {name = "Mondkappe", bore = 0.596, count = 1, draw = dome, solid = true},
    {name = "Weißwand", bore = 0.526, count = 8, draw = pressed, whitewall = true, enamel = chrome},
    {name = "Stahlrad", bore = 0.56, count = 10, draw = pressed, enamel = 0x4d5b62},
    {name = "Rallyekranz", bore = 0.678, count = 8, draw = rally, lip = chrome},
    {name = "Schwerlast", bore = 0.587, count = 6, draw = pressed, enamel = silver, heavy = true},
    {name = "Geländering", bore = 0.558, count = 8, draw = offroad, rivets = true},
    {name = "Tiefbett", bore = 0.602, count = 5, draw = deep, wide = true},
    {name = "Blitz", bore = 0.72, count = 5, draw = flash},
    {name = "Dreiflügel", bore = 0.687, count = 3, draw = propeller},
    {name = "Krone", bore = 0.697, count = 8, draw = crown},
    {name = "Vierblatt", bore = 0.641, count = 4, draw = petal},
    {name = "Farbfächer", bore = 0.725, count = 10, draw = prism},
}
