local Surfaces = require("games.linden.vehicles.surfaces")
local Body = require("games.linden.vehicles.transit.bodywork")
local Curves = require("games.linden.vehicles.transit.curves")
local Frames = require("games.linden.vehicles.transit.frames")
local Cab = require("games.linden.vehicles.transit.cab")
local sign = require("games.linden.vehicles.transit.signs")
local flank = require("games.linden.vehicles.transit.flanks")
local distant = require("games.linden.vehicles.transit.distant")
local saloon = require("games.linden.vehicles.transit.saloon")
local bus = {
    name = "Dünensprung 86", category = "Linienbus", smooth = 40,
    halfWidth = 1.365, halfLength = 4.3, height = 3.04,
    axle = 2.18, track = 0.94, radius = 0.415,
    seatX = -0.63, seatY = 0.49, seatZ = -3.15,
    frontZ = -4.239, rearZ = 4.22, plateY = 0.407,
    lightX = 0.762, lightY = 0.722, lightZ = -4.251,
    tailX = 0.903, tailY = 0.862, tailZ = 4.246,
    paint = 0x07828a, accent = 0xfaecd3,
    roofY = 2.827, roofZ = -2.539,
    stripeX = 1.165, stripeY = 0.73, stripeZ = -0.75, stripeLength = 1.62,
}
local trim, grey, red = 0x152832, 0x43575d, 0xc5382d
local amber, white = 0x01df9227, 0xd9f0e9
local face = Body.face

local function destination(g, near)
    Frames.lens(g, 0,2.496,-4.116, 1.933,0.289,0.043,0x0b191d)
    sign(g, "7", 0.789,2.491,-4.124, 0.223,amber)
    sign(g, "WESTHAFEN", -0.143,2.491,-4.124, 0.193,amber)
    face(g, 0.619,2.489,-4.123, 0.012,0.205,0x80552c)
    Frames.lens(g, 0.701,2.504,4.179, 0.346,0.257,0.036,0x0b191d)
    sign(g, "7", 0.701,2.507,4.186, 0.193,amber)
    if not near then return end
    g:box(1.151,2.486,-1.944, 0.065,0.248,1.66,0x0b191d)
    sign(g, "7", 1.189,2.486,-1.282, 0.18,amber,1)
    sign(g, "WESTHAFEN", 1.189,2.486,-2.047, 0.161,amber,1)
end

local function roof(g, paint, accent, near)
    local edge = {
        {2.345,1.165,-4.106,4.171,0.195},
        {2.651,1.165,-4.106,4.171,0.195,trim},
        {2.694,1.163,-4.104,4.169,0.193,paint},
    }
    Curves.crown(edge, bus.roofY, 0.145, near and 5 or 3, accent)
    Curves.shell(g, edge, trim, near and 8 or 4)
    local unit = {{2.814,0.758,-0.763,2.55,0.183}, {2.943,0.758,-0.709,2.55,0.183,grey}}
    Curves.crown(unit, 3.023, 0.104, near and 3 or 1, accent)
    Curves.shell(g, unit, nil, near and 4 or 2)
    if not near then return end
    for _, z in ipairs({-1.42, 3.253}) do g:box(0,2.84,z, 0.747,0.051,0.696,grey) end
    for _, z in ipairs({0.207, 1.641}) do
        g:tube(0,3.019,z, 0,3.032,z, 0.457,0.446,22,trim)
        for i = -3, 3 do
            local w, v = math.sqrt(0.19-i*i*0.01), z+i*0.1
            Surfaces.quad(g, {-w,3.04,v-0.02}, {-w,3.04,v+0.02}, {w,3.04,v+0.02}, {w,3.04,v-0.02}, grey)
        end
    end
end

local function nose(g, paint, accent, level)
    Curves.endPanel(g, -3.911, 1.165, {
        {0.244,0.899,-4.158}, {0.279,0.921,-4.222,trim}, {0.307,0.934,-4.239,trim},
        {0.524,0.934,-4.239,paint}, {0.584,0.923,-4.211,paint},
        {0.895,0.914,-4.193,accent}, {1.053,0.97,-4.169,trim}, {2.345,0.97,-4.106,trim,0.144},
    }, level == 0 and 8 or 4, trim)
    g:box(0,0.503,-4.234, 1.224,0.038,0.035,trim)
    for s = -1, 1, 2 do
        Body.mirror(g, s, 1.26, 1.941, -3.89, 1.116, -4.024, paint, level == 0)
        local x = s*bus.lightX
        Frames.lens(g, x,0.75,-4.244, 0.42,0.254,0.067,trim,level == 0 and 0.069, s*0.083)
        Frames.lens(g, x,bus.lightY,bus.lightZ, 0.235,0.101,0.032,white)
        Frames.lens(g, s*0.918,0.779,-4.25, 0.038,0.166,0.018,0xf5a236)
        if level == 0 then
            Frames.lens(g, s*0.735,0.83,-4.251, 0.31,0.03,0.014,white,nil,s*0.114)
            Frames.lens(g, s*0.594,0.747,-4.25, 0.03,0.162,0.014,white)
            Frames.lens(g, s*0.743,0.386,-4.247, 0.162,0.054,0.026,trim)
            g:box(s*0.067,0.718,-4.218, 0.161,0.05,0.031,paint, 0,0,-s*0.477)
        end
    end
    if level ~= 0 then return end
    Cab.wipers(g, 1.053, -4.109)
    g:box(0,2.265,-4.008, 2.083,0.164,0.023,0x395969, 0,0.034)
    g:tube(0,0.797,-4.195, 0,0.797,-4.22, 0.047,0.044,16,0xf1a536)
end

local function rear(g, paint, accent, near)
    Curves.endPanel(g, 3.976, 1.165, {
        {0.244,0.958,4.164}, {0.269,0.974,4.205,trim}, {0.312,0.985,4.22,trim},
        {1.054,0.985,4.22,paint}, {1.31,0.985,4.22,accent},
        {1.381,0.97,4.186,trim}, {2.345,0.97,4.171,trim,0.135},
    }, near and 8 or 4, trim)
    for s = -1, 1, 2 do
        Frames.lens(g, s*bus.tailX,0.808,4.24, 0.253,0.52,0.074,trim,near and 0.044)
        Frames.lens(g, s*bus.tailX,bus.tailY,bus.tailZ, 0.206,0.133,0.038,red)
        if near then
            Frames.lens(g, s*0.985,1.14,4.244, 0.039,0.431,0.019,red,0.052)
            Frames.lens(g, s*bus.tailX,0.738,4.245, 0.204,0.072,0.026,0xf0952b)
            Frames.lens(g, s*bus.tailX,0.635,4.245, 0.191,0.054,0.024,white)
            Frames.lens(g, s*0.943,2.631,4.179, 0.112,0.033,0.016,red)
        end
    end
    g:box(0,0.773,4.214, 1.271,0.328,0.042,trim)
    if not near then return end
    for i = 0, 3 do g:box(0,0.665+i*0.072,4.237, 1.213,0.026,0.019,grey) end
    g:box(0,2.385,4.175, 0.626,0.044,0.06,red)
    g:box(0,1.156,4.226, 0.347,0.038,0.027,grey)
end

function bus.build(g, level, paint, accent)
    paint, accent = paint or bus.paint, accent or bus.accent
    if level == 2 then return distant.bus(g, bus, paint, accent) end
    local near = level == 0
    roof(g, paint, accent, near)
    destination(g, near)
    nose(g, paint, accent, level)
    rear(g, paint, accent, near)
    for s = -1, 1, 2 do flank(g, bus, s, paint, accent, level) end
    saloon(g, bus, paint, near)
end

return bus
