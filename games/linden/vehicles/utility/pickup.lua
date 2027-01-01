local hull = require("games.linden.vehicles.utility.hull")
local Profiles = require("games.linden.vehicles.utility.profiles")
local windows = require("games.linden.vehicles.utility.windows")
local Panels = require("games.linden.vehicles.utility.panels")
local Trim = require("games.linden.vehicles.utility.trim")
local Seats = require("games.linden.vehicles.utility.seats")
local cockpit = require("games.linden.vehicles.utility.cockpit")
local lights = require("games.linden.vehicles.utility.kapp")
local bed = require("games.linden.vehicles.utility.bed")
local rubber, iron = 0x202c32, 0x606f72
local car = {
    name = "Riffwerft Kapp", category = "Pick-up", paint = 0xe38b29, accent = 0x36434a,
    halfWidth = 1.17, halfLength = 2.69, height = 1.98,
    axle = 1.65, track = 0.895, radius = 0.425,
    seatX = -0.46, seatY = 0.28, seatZ = -0.15,
    frontZ = -2.66, rearZ = 2.66, plateY = 0.53,
    lightX = 0.691, lightY = 0.866, lightZ = -2.617,
    tailX = 0.769, tailY = 0.873, tailZ = 2.617, third = {1.781,0.541,0.351,0.041},
    indicators = {{0.6915,0.765,-2.619,0.245,0.052}, {0.7685,0.9635,2.619,0.193,0.045}},
    roofY = 1.951, roofZ = -0.166,
    stripeX = 1.007, stripeY = 0.712, stripeZ = 0, stripeLength = 2.09,
    signs = {{0, 0.84, -2.617, 0.105}, {0, 0.79, 2.584, 0.088}},
    bodyZ = 2.58, sill = 0.327, belt = 1.018, bevel = 0.105, flare = 0.065, lip = 0.14,
    corners = 3, archSteps = 18, shoulderSteps = 2, smooth = 26,
}

local body = {
    {-2.58,0.872,1.062,1.073}, {-2.475,0.938,1.114,1.148}, {-2.221,0.937,1.149,1.194},
    {-1.233,0.931,1.203,1.227}, {0.337,0.931,1.211}, {0.552,0.931,1.207,1.208},
    {0.656,0.924,1.197,1.197}, {1.65,0.924,1.197}, {2.466,0.924,1.197,1.197},
    {2.475,0.912,1.194,1.194},
    {2.58,0.871,1.148,1.156},
}
local canopy = {
    {-0.855,0.751,1.787,1.832}, {-0.785,0.837,1.79,1.901}, {-0.556,0.857,1.81,1.951},
    {0.255,0.857,1.81,1.951}, {0.455,0.836,1.801,1.908}, {0.53,0.73,1.797,1.841},
}

local function details(g, accent)
    for s = -1, 1, 2 do
        Trim.seam(g, car, s, -0.972,-1.052, 0.931,1.204)
        Trim.seam(g, car, s, 0.244,0.256, 0.931,1.21)
        Trim.seam(g, car, s, 0.582,0.582, 0.929,1.204)
        Trim.handle(g, car, s, 0.974,0.081,iron)
        g:box(s*1.029,0.358,-0.165, 0.136,0.069,1.706, rubber)
        g:box(s*1.067,0.386,-0.19, 0.061,0.028,1.446, iron)
        Panels.line(g, s, 1.01, accent, 0.517,-1.081, 0.517,0.568, 0.087)
        Panels.line(g, s, 1.01, accent, 0.517,0.591, 0.517,1.082, 0.087)
        Panels.line(g, s, 1.01, rubber, 0.962,-1.33, 0.962,-1.092, 0.066)
        for i = 0, 3 do
            local z = -1.302+i*0.057
            Panels.line(g, s, 1.013, iron, 0.93,z, 0.99,z-0.014, 0.015)
        end
        g:box(s*0.842,0.308,2.139, 0.319,0.173,0.037, rubber, 0,-0.067)
    end
    g:tube(0.962,1.116,-1.267, 0.867,1.809,-0.83, 0.054,0.048,8,rubber)
    g:box(0.869,1.827,-0.839, 0.12,0.095,0.166, rubber, 0,0.21)
    g:box(0,1.781,0.516, 0.351,0.041,0.047, 0xcf4332)
end

function car.build(g, level, paint, accent)
    paint, accent = paint or car.paint, accent or car.accent
    hull(g, car, level, paint)
    Profiles.body(g, car, level, paint, body)
    Profiles.roof(g, car, level, paint, canopy)
    windows(g, level, {
        {{0.931,1.194,-1.237,0.122}, {0.829,1.805,-0.782,0.12}, paint},
        {{0.931,1.201,0.242,0.314}, {0.807,1.817,0.195,0.271}, paint},
    })
    Trim.bumpers(g, car, level, accent)
    Trim.mirrors(g, car, level, accent, -0.875)
    lights(g, car, level, accent)
    bed(g, car, level, accent)
    if level == 2 then return end
    Seats.lining(g, car, level, -1.243,0.543,0.861,1.232, 0x95623b)
    Seats.pair(g, car, level, car.seatZ, 0x543b32,0xc3894e)
    g:box(0,0.796,0.484, 1.743,0.829,0.089, rubber)
    cockpit(g, car, level, paint, -1.233,1.801,-0.757)
    if level == 0 then details(g, accent) end
end

return car
