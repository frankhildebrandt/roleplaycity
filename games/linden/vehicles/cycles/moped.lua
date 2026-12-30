local Controls = require("games.linden.vehicles.cycles.controls")
local Forms = require("games.linden.vehicles.cycles.forms")
local Lamps = require("games.linden.vehicles.cycles.lamps")
local Wheels = require("games.linden.vehicles.cycles.wheels")
local shell = require("games.linden.vehicles.surfaces").shell
local black, metal, leather = 0x263138, 0xd3dad4, 0x713f30

local moped = {
    name = "Fährliebe 50", category = "Motorroller",
    halfWidth = 0.48, halfLength = 1.00, height = 1.28,
    axle = 0.655, radius = 0.235, seatY = 0.31, seatZ = 0.14,
    handleY = 0.74, handleZ = -0.655, gripX = 0.305, gripY = 1.055, gripZ = -0.365,
    lightY = 1.026, lightZ = -0.683, lightRadius = 0.084,
    tailY = 0.622, tailZ = 0.954, tailWidth = 0.152, tailHeight = 0.059,
    indicators = {{0.142,0.706,-0.704,0.034,0.073}, {0.112,0.613,0.94,0.043,0.042}},
    paint = 0xd75038, accent = 0xffe6ae, wheel = Wheels.moped,
}

-- The leg shield flares above the tyre, leaving the footwell open all the way to the seat.
local function shield(g, level, paint, accent)
    if level == 2 then
        g:box(0, 0.517, -0.482, 0.446, 0.703, 0.123, paint, 0, -0.364)
        return
    end
    shell(g, {
        {0.193,0.194,-0.394,-0.331,0.025}, {0.292,0.236,-0.395,-0.349,0.019},
        {0.434,0.25,-0.427,-0.372,0.025}, {0.546,0.264,-0.541,-0.411,0.047},
        {0.663,0.26,-0.678,-0.453,0.093}, {0.792,0.24,-0.682,-0.49,0.086},
        {0.844,0.195,-0.643,-0.517,0.056,accent},
    }, paint)
    shell(g, {
        {0.567,0.049,-0.616,-0.524,0.027}, {0.658,0.071,-0.711,-0.601,0.021},
        {0.786,0.077,-0.708,-0.63,0.023}, {0.826,0.053,-0.677,-0.619,0.023},
    }, accent)
    if level == 1 then return end
    for i = 0, 3 do
        g:box(0, 0.677+i*0.024, -0.711+i*0.00055, 0.08+i*0.006, 0.009, 0.007, black)
    end
    for s = -1, 1, 2 do
        g:tube(s*0.233,0.25,-0.353, s*0.262,0.548,-0.454, 0.009,0.009,6,metal)
        g:tube(s*0.262,0.548,-0.454, s*0.24,0.791,-0.569, 0.009,0.009,6,metal)
        g:box(s*0.142, 0.706, -0.685, 0.047, 0.088, 0.021, metal)
        g:box(s*0.142, 0.706, -0.698, 0.034, 0.073, 0.009, 0xf59a30)
    end
end

local function bench(g, level, accent)
    Forms.hull(g, {
        {-0.014,0.082,0.678,0.748}, {0.082,0.147,0.672,0.771}, {0.226,0.173,0.676,0.77},
        {0.377,0.192,0.685,0.803}, {0.612,0.185,0.691,0.812}, {0.711,0.124,0.704,0.786},
    }, leather, accent)
    if level ~= 0 then return end
    for s = -1, 1, 2 do
        g:tube(s*0.18,0.661,0.521, s*0.204,0.754,0.647, 0.015,0.014,8,metal)
        g:tube(s*0.204,0.754,0.647, s*0.138,0.769,0.777, 0.014,0.014,8,metal)
    end
    g:tube(-0.141,0.769,0.777, 0.141,0.769,0.777, 0.014,0.014,8,metal)
    g:box(0, 0.804, 0.412, 0.282, 0.009, 0.03, 0x462e27)
end

local function drivetrain(g)
    g:tube(-0.157,0.231,0.333, -0.157,0.235,0.655, 0.084,0.073,10,black)
    g:tube(-0.215,0.235,0.655, -0.089,0.235,0.655, 0.068,0.079,12,0x59666a)
    g:tube(0.135,0.237,0.204, 0.181,0.187,0.499, 0.023,0.024,8,0x576065)
    g:tube(0.181,0.187,0.457, 0.19,0.267,0.859, 0.055,0.073,12,black)
    g:tube(0.185,0.201,0.519, 0.19,0.26,0.818, 0.062,0.073,12,metal)
    g:tube(0.19,0.26,0.846, 0.19,0.274,0.892, 0.032,0.032,8,0x515e64)
    g:tube(0.19,0.274,0.889, 0.19,0.275,0.895, 0.024,0.024,8,black)
end

-- Continuous elliptical sections keep the chrome lip flush with the two-colour engine cover.
local function cover(g, level, s, paint, accent)
    Forms.ring(g, level == 0 and 20 or 10, {
        {s*0.083,0,paint}, {s*0.083,0.154,paint,s*0.303}, {s*0.15,0.196,paint,s*0.371},
        {s*0.214,0.184,paint,s*0.352}, {s*0.26,0.147,paint,s*0.306},
        {s*0.278,0.102,metal,s*0.26}, {s*0.281,0.094,accent,s*0.25}, {s*0.281,0,accent},
    }, 0.464, 0.521)
end

function moped.build(g, level, paint, accent)
    shield(g, level, paint, accent)
    g:box(0, 0.205, -0.123, 0.445, 0.064, 0.491, paint)
    if level == 2 then
        Forms.hull(g, {
            {-0.029,0.162,0.226,0.686}, {0.396,0.266,0.246,0.722}, {0.93,0.144,0.397,0.653},
        }, paint)
        g:box(0, 0.73, 0.341, 0.32, 0.126, 0.69, leather)
        return
    end
    g:box(0, 0.237, -0.162, 0.411, 0.016, 0.404, black)
    Forms.hull(g, {
        {-0.055,0.132,0.229,0.434}, {0.014,0.156,0.19,0.678}, {0.213,0.202,0.199,0.708},
        {0.401,0.217,0.388,0.719}, {0.591,0.219,0.499,0.721}, {0.768,0.183,0.484,0.702},
        {0.926,0.112,0.459,0.652},
    }, paint, black)
    for s = -1, 1, 2 do
        cover(g, level, s, paint, accent)
        g:tube(s*0.095,0.235,0.655, s*0.126,0.407,0.489, 0.033,0.033,6,black)
        if level == 0 then
            for i = 0, 3 do
                g:box(s*0.282, 0.464, 0.531+i*0.043, 0.009, 0.087, 0.014, black, 0, -0.32)
                g:box(s*(0.067+i*0.04), 0.245, -0.191, 0.009, 0.003, 0.275, metal)
            end
            g:tube(s*0.223,0.217,-0.352, s*0.223,0.217,0.144, 0.01,0.01,6,metal)
            g:box(s*0.112, 0.613, 0.926, 0.043, 0.042, 0.025, 0xf59a30)
        end
    end
    bench(g, level, accent)
    Lamps.rear(g, moped)
    if level == 0 then
        drivetrain(g)
        g:box(0, 0.517, 0.93, 0.158, 0.099, 0.016, black)
        g:box(0, 0.517, 0.94, 0.142, 0.085, 0.008, 0xe9e1c9)
        g:box(-0.059, 0.517, 0.944, 0.022, 0.083, 0.004, 0x2f6477)
    end
end

-- A small inclined dial is visible from the saddle above the round headlamp.
local function dial(g)
    g:tube(0,0.313,0.149, 0,0.353,0.198, 0.071,0.069,16,metal)
    g:tube(0,0.352,0.197, 0,0.356,0.202, 0.061,0.061,16,0xffedcc)
    for i = -4, 4 do
        local a = i*0.54
        local x, r = 0.048*math.sin(a), 0.048*math.cos(a)
        g:tube(x,0.356+0.775*r,0.202-0.633*r, x,0.359+0.775*r,0.206-0.633*r, 0.004,0.004,5,black)
    end
    g:tube(0,0.36,0.207, -0.039,0.345,0.219, 0.005,0.002,6,0xc33725)
end

function moped.handlebar(g, level, paint, accent)
    local n = level == 0 and 10 or 5
    for s = -1, 1, 2 do
        g:tube(s*0.105,-0.51,0, s*0.105,-0.222,0.049, 0.028,0.035,n,paint)
    end
    g:tube(-0.105,-0.222,0.049, 0.105,-0.222,0.049, 0.034,0.034,n,black)
    g:tube(0,-0.224,0.049, 0,0.096,0.056, 0.051,0.053,n,paint)
    g:tube(0,0.082,0.052, 0,0.311,0.154, 0.056,0.07,n,paint)
    Controls.bar(g, moped, level, 0.01, 0.13, metal, accent)
    Lamps.head(g, moped, level, paint)
    if level == 2 then return end
    Forms.guard(g, level, -0.505, 0, 0.268, 0.089, -1.32, 0.855, paint)
    Forms.hull(g, {
        {0.058,0.089,0.201,0.351}, {0.128,0.183,0.211,0.368}, {0.192,0.155,0.237,0.34},
    }, paint, accent)
    Controls.mirrors(g, moped, level, accent, true)
    if level == 0 then dial(g) end
end

return moped
