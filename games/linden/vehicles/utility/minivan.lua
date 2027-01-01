local hull = require("games.linden.vehicles.utility.hull")
local Profiles = require("games.linden.vehicles.utility.profiles")
local windows = require("games.linden.vehicles.utility.windows")
local Panels = require("games.linden.vehicles.utility.panels")
local Trim = require("games.linden.vehicles.utility.trim")
local Seats = require("games.linden.vehicles.utility.seats")
local cockpit = require("games.linden.vehicles.utility.cockpit")
local lights = require("games.linden.vehicles.utility.tide")
local rubber, slate = 0x18272e, 0x334950
local car = {
    name = "Sielwerk Tide", category = "Minivan", paint = 0x329789, accent = 0xf2e5c4,
    halfWidth = 1.12, halfLength = 2.51, height = 1.86,
    axle = 1.54, track = 0.83, radius = 0.355,
    seatX = -0.43, seatY = 0.13, seatZ = -0.62,
    frontZ = -2.48, rearZ = 2.48, plateY = 0.374,
    lightX = 0.607, lightY = 0.701, lightZ = -2.425,
    tailX = 0.68, tailY = 0.735, tailZ = 2.425, third = {1.663,2.16,0.492,0.035},
    indicators = {{0.7625,0.693,-2.427,0.065,0.042}, {0.7745,0.661,2.427,0.041,0.058}},
    roofY = 1.846, roofZ = 0.27,
    stripeX = 0.938, stripeY = 0.577, stripeZ = 0, stripeLength = 2.07,
    signs = {{0, 0.735, -2.42, 0.09}, {0, 0.66, 2.42, 0.085}},
    bodyZ = 2.4, sill = 0.192, belt = 0.845, bevel = 0.112, flare = 0.027, lip = 0.099,
    corners = 7, archSteps = 24, shoulderSteps = 5, smooth = 42,
}

local body = {
    {-2.4,0.808,0.856,0.861}, {-2.288,0.866,0.923,0.936}, {-2.122,0.878,0.964,0.998},
    {-1.865,0.884,1.037,1.063}, {-1.098,0.884,1.022}, {-0.169,0.884,1.016},
    {1.033,0.884,1.02}, {2.005,0.883,1.054}, {2.27,0.88,1.073,1.082},
    {2.288,0.874,1.072,1.078}, {2.4,0.796,0.936,0.948},
}
local canopy = {
    {-1.134,0.715,1.634,1.69}, {-1.028,0.799,1.67,1.752}, {-0.791,0.829,1.711,1.806},
    {-0.4,0.836,1.746,1.846}, {1.418,0.836,1.746,1.846}, {1.876,0.833,1.722,1.814},
    {2.108,0.827,1.687,1.764}, {2.214,0.744,1.668,1.717},
}

local function doors(g, level, accent)
    for s = -1, 1, 2 do
        Panels.line(g, s, 0.941, rubber, 0.828,1.033, 0.828,2.188, 0.029)
        Panels.line(g, s, 0.941, accent, 0.37,-1.064, 0.391,1.067, 0.027)
        if level == 0 then
            Trim.seam(g, car, s, -1.032,-1.099, 0.884,1.022)
            Trim.seam(g, car, s, -0.169,-0.169, 0.884,1.016)
            Trim.seam(g, car, s, 1.02,1.033, 0.884,1.02)
            Trim.handle(g, car, s, 0.77,-0.326,accent)
            Trim.handle(g, car, s, 0.77,0.002,accent)
            Panels.line(g, s, 0.943, 0x92a6a7, 0.833,1.059, 0.833,2.157, 0.009)
            Panels.line(g, s, 0.941, rubber, 0.317,-0.149, 0.317,1.016, 0.018)
            g:box(s*0.934,0.242,0, 0.053,0.084,2.162, slate)
            g:box(s*0.786,0.931,0.359, 0.067,0.039,0.442, slate)
        end
    end
end

function car.build(g, level, paint, accent)
    paint, accent = paint or car.paint, accent or car.accent
    hull(g, car, level, paint)
    Profiles.body(g, car, level, paint, body)
    Profiles.roof(g, car, level, accent, canopy)
    windows(g, level, {
        {{0.884,1.029,-1.865,0.147}, {0.773,1.688,-1.044,0.115}},
        {{0.884,1.011,-0.23,0.121}, {0.827,1.752,-0.207,0.111}},
        {{0.884,1.015,0.979,0.106}, {0.827,1.752,0.996,0.103}},
        {{0.883,1.049,2.005,0.265}, {0.807,1.705,1.918,0.197}},
    })
    Trim.bumpers(g, car, level, paint)
    Trim.mirrors(g, car, level, accent, -1.236)
    lights(g, car, level)
    if level == 2 then return end
    Seats.lining(g, car, level, -1.87,2.273,0.817,1.047, 0xb48e6c)
    Seats.pair(g, car, level, car.seatZ, slate,0xc0ad90)
    Seats.pair(g, car, level, 0.32, slate,0xc0ad90)
    Seats.bench(g, car, level, 1.278, slate,0xc0ad90)
    g:box(0,0.932,2.03, 1.64,0.236,0.492, slate)
    cockpit(g, car, level, accent, -1.865,1.698,-0.994)
    doors(g, level, accent)
end

return car
