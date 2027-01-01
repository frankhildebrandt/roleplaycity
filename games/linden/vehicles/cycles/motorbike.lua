local Controls = require("games.linden.vehicles.cycles.controls")
local Forms = require("games.linden.vehicles.cycles.forms")
local Lamps = require("games.linden.vehicles.cycles.lamps")
local Wheels = require("games.linden.vehicles.cycles.wheels")
local engine = require("games.linden.vehicles.cycles.engine")
local quad = require("games.linden.vehicles.surfaces").quad
local black, frame, metal = 0x20292f, 0x404c53, 0xc3ccca

local motorbike = {
    name = "Wattfalke 72", category = "Motorrad",
    halfWidth = 0.48, halfLength = 1.08, height = 1.25,
    axle = 0.725, radius = 0.32, seatY = 0.36, seatZ = 0.17,
    handleY = 0.78, handleZ = -0.725, gripX = 0.315, gripY = 1.01, gripZ = -0.445,
    lightY = 0.848, lightZ = -0.89, lightRadius = 0.093,
    tailY = 0.842, tailZ = 0.862, tailWidth = 0.191, tailHeight = 0.033,
    indicators = {{0.18,0.69,0.97,0.059,0.031}}, barIndicator = {0.202,0.027,-0.019,0.065,0.03},
    paint = 0x174d75, accent = 0xf69a31, wheel = Wheels.motorbike,
}

-- Tie the steering head and the swingarm pivot together under the scalloped fuel tank.
local function chassis(g, level, accent)
    local n = level == 0 and 8 or 4
    for s = -1, 1, 2 do
        local x = s*0.15
        g:tube(s*0.045,0.782,-0.688, x,0.569,0.135, 0.036,0.032,n,accent)
        g:tube(x,0.578,0.139, x,0.324,0.192, 0.036,0.044,n,frame)
        g:tube(x,0.33,0.184, s*0.124,0.32,0.725, 0.056,0.032,n,frame)
        g:tube(x,0.525,0.138, s*0.091,0.77,0.679, 0.027,0.018,n,frame)
        if level == 0 then
            g:tube(s*0.132,0.669,-0.258, x,0.434,0.131, 0.021,0.022,n,accent)
            g:tube(x,0.433,0.13, x,0.62,-0.008, 0.02,0.02,n,accent)
            g:tube(x,0.471,0.169, s*0.124,0.337,0.623, 0.023,0.019,n,black)
            g:tube(x,0.409,0.161, s*0.209,0.329,0.155, 0.029,0.019,n,metal)
            g:tube(s*0.187,0.329,0.155, s*0.292,0.329,0.155, 0.016,0.016,n,black)
            g:tube(s*0.115,0.32,0.725, s*0.168,0.32,0.725, 0.022,0.022,6,metal)
        end
    end
    g:tube(0,0.71,-0.725, 0,0.84,-0.725, 0.06,0.052,n,frame)
    if level ~= 0 then return end
    g:tube(0.096,0.346,0.188, 0.125,0.346,0.188, 0.071,0.071,16,metal)
    g:tube(0.108,0.417,0.188, 0.108,0.426,0.725, 0.011,0.011,4,black)
    g:tube(0.108,0.275,0.188, 0.108,0.216,0.725, 0.011,0.011,4,black)
    g:tube(-0.14,0.34,0.351, 0.14,0.34,0.351, 0.032,0.032,8,frame)
    g:tube(0,0.682,0.185, 0,0.343,0.351, 0.037,0.037,8,metal)
    for i = 1, 8 do
        local y, z = 0.67-i*0.029, 0.191+i*0.0142
        g:tube(0,y,z, 0,y-0.014,z+0.007, 0.053,0.053,8,accent)
    end
end

-- Follow the change in tank width at the shoulder without cutting into the facet below it.
local function chevron(g, s, accent)
    local function band(a, b, color)
        local u, v = {s*a[1],a[2],a[4]}, {s*b[1],b[2],b[4]}
        local x, y = {s*b[1],b[3],b[4]}, {s*a[1],a[3],a[4]}
        if s > 0 then quad(g, u,v,x,y,color) else quad(g, y,x,v,u,color) end
    end
    local bend = {0.231,0.834,0.778,-0.299}
    band({0.165,0.783,0.767,-0.446}, bend, accent)
    band(bend, {0.219,0.755,0.728,-0.177}, accent)
    band({0.231,0.762,0.745,-0.299}, {0.219,0.715,0.707,-0.177}, metal)
end

local function tank(g, level, paint, accent)
    Forms.hull(g, {
        {-0.591,0.063,0.726,0.815}, {-0.446,0.163,0.625,0.918}, {-0.299,0.229,0.587,0.973},
        {-0.177,0.217,0.573,0.956}, {-0.018,0.126,0.64,0.847}, {0.064,0.101,0.693,0.804},
    }, paint, black)
    Forms.hull(g, {
        {-0.308,0.078,0.208,0.273}, {-0.127,0.159,0.134,0.229}, {0.186,0.129,0.15,0.243},
    }, paint, accent)
    if level ~= 0 then return end
    g:tube(0,0.956,-0.249, 0,0.977,-0.249, 0.063,0.058,16,metal)
    g:tube(0,0.976,-0.249, 0,0.98,-0.249, 0.041,0.041,12,frame)
    for s = -1, 1, 2 do
        chevron(g, s, accent)
        g:box(s*0.165, 0.558, -0.315, 0.036, 0.213, 0.072, black, 0, -0.27)
        for i = 1, 4 do
            g:box(s*0.185, 0.472+i*0.032, -0.301-i*0.009, 0.01, 0.011, 0.064, frame, 0, -0.27)
        end
    end
end

local function seat(g, level, paint, accent)
    Forms.hull(g, {
        {-0.009,0.11,0.631,0.755}, {0.236,0.159,0.59,0.777}, {0.453,0.186,0.685,0.866},
        {0.709,0.134,0.774,0.897}, {0.849,0.097,0.815,0.874,accent},
    }, paint, black)
    Forms.hull(g, {
        {0.032,0.095,0.748,0.835}, {0.162,0.136,0.728,0.82}, {0.288,0.16,0.758,0.83},
        {0.444,0.163,0.825,0.925}, {0.656,0.127,0.842,0.938}, {0.736,0.083,0.869,0.912},
    }, black, frame)
    Lamps.rear(g, motorbike)
    if level ~= 0 then return end
    Forms.guard(g, level, 0.32, 0.725, 0.357, 0.101, -1.02, 0.146, black)
    for s = -1, 1, 2 do
        g:tube(s*0.123,0.369,0.471, s*0.094,0.573,0.477, 0.016,0.013,6,black)
        g:tube(s*0.112,0.785,0.626, s*0.119,0.697,0.959, 0.018,0.014,6,black)
        g:tube(0,0.69,0.945, s*0.179,0.69,0.945, 0.013,0.013,6,black)
        g:box(s*0.18, 0.69, 0.949, 0.059, 0.031, 0.038, 0xed8429)
    end
    g:box(0, 0.645, 0.952, 0.212, 0.137, 0.016, black, 0, -0.36)
    g:box(0, 0.642, 0.962, 0.182, 0.11, 0.009, 0xe9e1c9, 0, -0.36)
    g:box(-0.078, 0.644, 0.967, 0.022, 0.108, 0.004, 0x2f6477, 0, -0.36)
end

function motorbike.build(g, level, paint, accent)
    engine(g, level, accent)
    chassis(g, level, accent)
    if level == 2 then
        Forms.hull(g, {
            {-0.637,0.082,0.695,0.802}, {-0.261,0.216,0.604,0.956},
            {0.196,0.138,0.554,0.82}, {0.851,0.129,0.79,0.916},
        }, paint)
        g:box(0, 0.847, 0.403, 0.308, 0.085, 0.654, black, 0, -0.153)
        return
    end
    tank(g, level, paint, accent)
    seat(g, level, paint, accent)
end

-- A workshop can show the machine taken apart, see klint/motors/highside/machine.lua.
motorbike.parts = {engine = engine, chassis = chassis, tank = tank, seat = seat}

-- Both inverted fork legs and their calipers turn about the same vertical line as the tyre.
function motorbike.handlebar(g, level, paint, accent)
    local n = level == 0 and 10 or 5
    for s = -1, 1, 2 do
        local x = s*0.106
        g:tube(x,-0.465,0, x,0.124,0.155, 0.028,0.026,n,metal)
        g:tube(x,-0.194,0.071, x,0.133,0.157, 0.036,0.036,n,0xca8b3c)
        if level == 0 then
            g:tube(x,-0.463,0, x,-0.316,0.039, 0.039,0.035,n,frame)
            g:box(s*0.08, -0.371, 0.113, 0.059, 0.123, 0.063, accent, 0, 0.78)
            g:tube(x,-0.357,0.08, x,-0.393,0.019, 0.018,0.02,6,black)
            g:tube(x,0.043,0.05, s*0.199,0.028,0.014, 0.014,0.012,6,black)
            g:box(s*0.202, 0.027, 0.003, 0.065, 0.03, 0.04, 0xf68b29)
        end
    end
    g:box(0, 0.061, 0.067, 0.256, 0.06, 0.179, frame)
    g:tube(-0.137,-0.46,0, 0.137,-0.46,0, 0.02,0.02,6,metal)
    g:tube(0,0.048,0.074, 0,0.192,0.19, 0.046,0.034,n,frame)
    Controls.bar(g, motorbike, level, 0.04, 0.09, black, accent)
    Lamps.head(g, motorbike, level, black)
    if level == 2 then return end
    Forms.guard(g, level, -0.46, 0, 0.358, 0.086, -0.87, 0.89, paint)
    Forms.hull(g, {
        {-0.139,0.088,0.136,0.193}, {-0.062,0.138,0.082,0.26}, {0.074,0.103,0.071,0.271},
    }, paint, accent)
    Controls.mirrors(g, motorbike, level, paint, false)
    if level ~= 0 then return end
    g:box(0, 0.28, 0.028, 0.215, 0.128, 0.019, 0x334a54, 0, 0.51)
    g:box(0, 0.239, 0.104, 0.173, 0.081, 0.041, black, 0, -0.49)
    g:box(0, 0.252, 0.125, 0.145, 0.056, 0.009, 0x33515a, 0, -0.49)
    for i = 1, 8 do
        g:box((i-4.5)*0.016, 0.267, 0.124, 0.012, 0.008, 0.005, i > 6 and 0xe94e2f or accent, 0, -0.49)
    end
    g:box(-0.035, 0.247, 0.136, 0.053, 0.009, 0.005, 0x8edfd6, 0, -0.49)
end

return motorbike
