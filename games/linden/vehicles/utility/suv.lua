local hull = require("games.linden.vehicles.utility.hull")
local Profiles = require("games.linden.vehicles.utility.profiles")
local windows = require("games.linden.vehicles.utility.windows")
local Trim = require("games.linden.vehicles.utility.trim")
local Panels = require("games.linden.vehicles.utility.panels")
local Seats = require("games.linden.vehicles.utility.seats")
local cockpit = require("games.linden.vehicles.utility.cockpit")
local lights = require("games.linden.vehicles.utility.skar")
local roof, graphite = 0x22303d, 0x283642
local car = {
    name = "Kliffwerk Skar", category = "SUV", paint = 0x246893, accent = 0xe7b369,
    halfWidth = 1.12, halfLength = 2.36, height = 1.86,
    axle = 1.43, track = 0.84, radius = 0.386,
    seatX = -0.43, seatY = 0.17, seatZ = -0.2,
    frontZ = -2.33, rearZ = 2.33, plateY = 0.455,
    lightX = 0.653, lightY = 0.779, lightZ = -2.281,
    tailX = 0.641, tailY = 0.795, tailZ = 2.281, third = {1.622,1.74,0.474,0.037},
    indicators = {{0.654,0.692,-2.283,0.184,0.02}, {0.789,0.8,2.283,0.036,0.1}},
    roofY = 1.8, roofZ = 0.23,
    stripeX = 0.955, stripeY = 0.636, stripeZ = 0, stripeLength = 1.75,
    signs = {{0, 0.757, -2.262, 0.09}, {0, 0.84, 2.283, 0.085}},
    bodyZ = 2.25, sill = 0.256, belt = 0.92, bevel = 0.102, flare = 0.048, lip = 0.124,
    corners = 6, archSteps = 20, shoulderSteps = 4, smooth = 38,
}

local body = {
    {-2.25,0.834,0.943,0.947}, {-2.148,0.876,0.986,1.005}, {-1.768,0.881,1.036,1.056},
    {-1.17,0.879,1.101,1.113}, {0.132,0.879,1.106}, {1.073,0.879,1.127},
    {1.671,0.875,1.158}, {2.015,0.872,1.172,1.185}, {2.148,0.858,1.123,1.141},
    {2.25,0.824,1.013,1.023},
}
local canopy = {
    {-0.627,0.697,1.654,1.709}, {-0.528,0.779,1.657,1.752}, {-0.241,0.802,1.681,1.8},
    {0.977,0.807,1.679,1.8}, {1.54,0.784,1.638,1.741}, {1.736,0.737,1.63,1.692},
}

local function details(g, accent)
    for s = -1, 1, 2 do
        Trim.seam(g, car, s, -0.855,-0.898, 0.879,1.102)
        Trim.seam(g, car, s, 0.135,0.174, 0.879,1.107)
        Trim.seam(g, car, s, 0.861,1.036, 0.879,1.126)
        Trim.handle(g, car, s, 0.856,0,accent)
        Trim.handle(g, car, s, 0.868,0.79,accent)
        Panels.line(g, s, 0.959, graphite, 0.422,-0.912, 0.461,0.904, 0.054)
        Panels.line(g, s, 0.961, accent, 0.435,-0.91, 0.474,0.902, 0.014)
        g:box(s*0.956,0.307,0, 0.069,0.093,1.872, roof)
    end
    g:box(0,1.622,1.711, 0.474,0.037,0.056, 0xdd3a34)
end

local function rails(g, level, accent)
    for s = -1, 1, 2 do
        if level == 0 then
            g:box(s*0.65,1.837,0.418, 0.041,0.035,1.799, accent)
            for _, z in ipairs({-0.412,1.248}) do
                g:box(s*0.65,1.792,z, 0.053,0.084,0.199, roof, 0,z < 0 and -0.18 or 0.18)
            end
        else
            Panels.side(g, s, {0.65,1.75,-0.5}, {0.65,1.851,-0.415},
                        {0.65,1.851,1.241}, {0.65,1.75,1.318}, accent)
            Panels.side(g, s, {0.65,1.851,-0.415}, {0.61,1.851,-0.415},
                        {0.61,1.851,1.241}, {0.65,1.851,1.241}, accent)
        end
    end
end

function car.build(g, level, paint, accent)
    paint, accent = paint or car.paint, accent or car.accent
    hull(g, car, level, paint)
    Profiles.body(g, car, level, paint, body)
    Profiles.roof(g, car, level, roof, canopy)
    rails(g, level, accent)
    windows(g, level, {
        {{0.879,1.094,-1.17,0.119}, {0.752,1.673,-0.554,0.101}, paint},
        {{0.879,1.1,0.129,0.096}, {0.794,1.69,0.21,0.114}},
        {{0.879,1.121,1.038,0.069}, {0.793,1.695,1.119,0.061}},
        {{0.876,1.149,1.666,0.354}, {0.761,1.66,1.33,0.224}, paint},
    })
    Trim.bumpers(g, car, level, graphite)
    Trim.mirrors(g, car, level, paint, -0.852)
    lights(g, car, level, accent)
    if level == 2 then return end
    Seats.lining(g, car, level, -1.17,2.022,0.821,1.126, accent)
    Seats.pair(g, car, level, car.seatZ, graphite, 0x9a6249)
    Seats.bench(g, car, level, 0.768, graphite, 0x9a6249)
    g:box(0,1.061,1.553, 1.764,0.1,1.026, roof)
    cockpit(g, car, level, accent, -1.17,1.664,-0.529)
    if level == 0 then details(g, accent) end
end

return car
