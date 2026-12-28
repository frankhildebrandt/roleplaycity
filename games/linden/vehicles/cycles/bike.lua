local Controls = require("games.linden.vehicles.cycles.controls")
local Forms = require("games.linden.vehicles.cycles.forms")
local Lamps = require("games.linden.vehicles.cycles.lamps")
local Wheels = require("games.linden.vehicles.cycles.wheels")
local black, metal, steel = 0x202c31, 0xc3cecb, 0x53626a

local bike = {
    name = "Sielwind Sprint", category = "Fahrrad",
    halfWidth = 0.36, halfLength = 0.90, height = 1.10,
    axle = 0.54, radius = 0.35, seatY = 0.45, seatZ = 0.18,
    handleY = 0.78, handleZ = -0.54, gripX = 0.28, gripY = 1.045, gripZ = -0.425,
    crankY = 0.31, crankZ = 0.085, crankRadius = 0.17, pedalX = 0.145,
    lightY = 0.902, lightZ = -0.636, lightRadius = 0.033,
    tailY = 0.851, tailZ = 0.313, tailWidth = 0.069, tailHeight = 0.022,
    paint = 0x078d94, accent = 0xffc64f, wheel = Wheels.bicycle,
}

-- A dropped seat stay leaves room for the narrow saddle and its suspended rails.
local function frame(g, level, paint, accent)
    local n = level == 0 and 8 or 4
    g:tube(0,0.31,0.085, 0,0.796,0.166, 0.027,0.021,n,paint)
    g:tube(0,0.77,-0.54, 0,0.924,-0.54, 0.033,0.029,n,paint)
    g:tube(0,0.31,0.085, 0,0.807,-0.441, 0.037,0.029,n,paint)
    g:tube(0,0.803,-0.435, 0,0.819,-0.54, 0.03,0.033,n,paint)
    g:tube(0,0.723,0.153, 0,0.895,-0.54, 0.019,0.025,n,paint)
    g:tube(0,0.789,0.164, 0,0.864,0.18, 0.016,0.016,n,black)
    for s = -1, 1, 2 do
        local x = s*0.049
        g:tube(x,0.35,0.54, s*0.039,0.317,0.162, 0.012,0.011,n,paint)
        g:tube(s*0.039,0.317,0.164, s*0.016,0.31,0.085, 0.011,0.017,n,paint)
        g:tube(x,0.35,0.54, s*0.04,0.585,0.24, 0.012,0.012,n,paint)
        g:tube(s*0.04,0.583,0.242, s*0.014,0.661,0.143, 0.012,0.013,n,paint)
    end
    if level ~= 0 then return end
    g:oval(0,0.805,-0.439, 0.03,0.03,0.03,8,paint)
    g:tube(0,0.784,0.164, 0,0.8,0.167, 0.024,0.024,8,accent)
    g:tube(0,0.657,-0.282, 0,0.716,-0.345, 0.034,0.033,8,accent)
    g:tube(0,0.728,-0.357, 0,0.742,-0.372, 0.033,0.032,8,black)
    g:tube(0,0.764,-0.54, 0,0.791,-0.54, 0.034,0.034,8,accent)
    g:tube(0,0.373,0.011, 0,0.58,0.044, 0.012,0.012,6,black)
    g:tube(0,0.412,0.049, 0,0.579,0.075, 0.034,0.033,10,accent)
    g:tube(0,0.578,0.075, 0,0.598,0.08, 0.034,0.018,10,black)
    g:tube(0,0.595,0.08, 0,0.613,0.082, 0.014,0.014,8,metal)
    g:tube(0,0.448,0.054, 0,0.48,0.059, 0.036,0.036,10,black)
    g:box(-0.049, 0.425, 0.496, 0.027, 0.052, 0.04, steel, 0, -0.55)
end

local function saddle(g, level)
    if level == 2 then
        g:box(0, 0.883, 0.18, 0.157, 0.054, 0.256, black)
        return
    end
    Forms.hull(g, {
        {0.016,0.02,0.881,0.904}, {0.106,0.031,0.869,0.902}, {0.198,0.079,0.863,0.913},
        {0.269,0.087,0.866,0.922}, {0.3,0.058,0.882,0.919},
    }, black, steel)
    g:tube(0,0.861,0.176, 0,0.856,0.29, 0.012,0.013,5,black)
    if level == 0 then
        for s = -1, 1, 2 do
            g:tube(s*0.014,0.881,0.065, s*0.013,0.856,0.18, 0.005,0.005,5,metal)
            g:tube(s*0.013,0.856,0.18, s*0.045,0.875,0.266, 0.005,0.005,5,metal)
        end
    end
    Lamps.rear(g, bike)
end

function bike.build(g, level, paint, accent)
    frame(g, level, paint, accent)
    saddle(g, level)
    if level == 2 then return end
    g:tube(-0.071,0.31,0.085, 0.071,0.31,0.085, 0.034,0.034,8,steel)
    g:tube(0.06,0.404,0.085, 0.06,0.394,0.54, 0.006,0.006,4,black)
    if level == 1 then
        g:tube(0.06,0.217,0.085, 0.06,0.31,0.551, 0.006,0.006,4,black)
        return
    end
    g:tube(0.06,0.217,0.085, 0.06,0.198,0.494, 0.005,0.005,4,black)
    g:tube(0.06,0.199,0.494, 0.06,0.307,0.572, 0.005,0.005,4,black)
    g:tube(0.072,0.35,0.54, 0.072,0.292,0.562, 0.013,0.016,6,steel)
    g:tube(0.072,0.292,0.562, 0.072,0.22,0.492, 0.012,0.011,6,steel)
    g:tube(0.052,0.22,0.492, 0.075,0.22,0.492, 0.023,0.023,10,black)
    g:tube(0.069,0.347,0.54, 0.079,0.347,0.54, 0.013,0.011,6,metal)
end

-- The crown, both fork blades, brake and lamp turn with the handlebar.
function bike.handlebar(g, level, paint, accent)
    local n = level == 0 and 8 or 4
    for s = -1, 1, 2 do
        g:tube(s*0.052,-0.43,0, s*0.052,-0.051,0.033, 0.012,0.02,n,paint)
        g:tube(s*0.052,-0.053,0.033, 0,-0.022,0, 0.021,0.028,n,paint)
        if level == 0 then g:oval(s*0.052,-0.053,0.033, 0.021,0.021,0.021,8,paint) end
    end
    g:tube(0,-0.036,0, 0,0.199,0, 0.025,0.017,n,black)
    g:tube(0,0.189,0, 0,0.22,0.046, 0.018,0.018,n,black)
    Controls.bar(g, bike, level, 0.045, 0.069, black, accent)
    if level == 2 then return end
    g:tube(0,0.163,0, 0,0.122,-0.06, 0.009,0.009,5,steel)
    Lamps.head(g, bike, level, black)
    if level == 1 then return end
    g:box(-0.049, -0.367, 0.037, 0.03, 0.059, 0.046, steel, 0, 0.42)
    g:oval(-0.159,0.256,0.09, 0.027,0.021,0.026,10,0xc89046)
    for s = -1, 1, 2 do
        g:tube(s*0.222,0.256,0.071, s*0.145,0.08,-0.043, 0.003,0.003,4,black)
        g:tube(s*0.145,0.08,-0.043, s*0.013,0.041,-0.022, 0.003,0.003,4,black)
    end
end

-- At zero crank angle the right arm points up. Each platform has its own level transform.
function bike.crank(g, level)
    if level ~= 0 then
        g:tube(0.047,0,0, 0.069,0,0, 0.093,0.093,8,steel)
        g:box(0, 0, 0, 0.17, 0.035, 0.035, black)
        for s = -1, 1, 2 do
            g:box(s*0.087, s*bike.crankRadius/2, 0, 0.036, bike.crankRadius, 0.027, steel)
        end
        return
    end
    Forms.ring(g, 20, {
        {0.052,0.094,steel}, {0.066,0.094,metal}, {0.066,0.073,steel}, {0.052,0.073,black},
    }, 0, 0)
    g:tube(-0.091,0,0, 0.091,0,0, 0.022,0.022,8,black)
    for s = -1, 1, 2 do
        local y = s*bike.crankRadius
        g:tube(s*0.078,0,0, s*0.085,y,0, 0.018,0.013,6,steel)
        g:tube(s*0.075,y,0, s*0.118,y,0, 0.012,0.009,6,metal)
    end
    for i = 1, 4 do
        local a = i*math.pi/2
        g:box(0.06,0.045*math.cos(a),0.045*math.sin(a), 0.012,0.076,0.016,black, 0,a)
    end
    for i = 1, 16 do
        local a = i*math.pi/8
        g:box(0.06,0.094*math.cos(a),0.094*math.sin(a), 0.01,0.008,0.015,steel, 0,a)
    end
end

function bike.pedal(g, level)
    g:box(0, 0, 0, 0.096, 0.024, 0.077, black)
    if level ~= 0 then return end
    for s = -1, 1, 2 do g:box(0, 0, s*0.039, 0.072, 0.013, 0.004, 0xf6a632) end
end

return bike
