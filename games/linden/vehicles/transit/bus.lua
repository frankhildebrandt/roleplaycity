local Surfaces = require("games.linden.vehicles.surfaces")
local Body = require("games.linden.vehicles.transit.bodywork")
local Cab = require("games.linden.vehicles.transit.cab")
local sign = require("games.linden.vehicles.transit.signs")
local flank = require("games.linden.vehicles.transit.flanks")
local distant = require("games.linden.vehicles.transit.distant")
local saloon = require("games.linden.vehicles.transit.saloon")
local bus = {
    name = "Dünensprung 86", category = "Linienbus",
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
local face, shell = Body.face, Surfaces.shell

local function destination(g, near)
    g:box(0,2.489,-4.06, 1.933,0.301,0.086,0x0b191d)
    sign(g, "7", 0.789,2.491,-4.111, 0.223,amber)
    sign(g, "WESTHAFEN", -0.143,2.491,-4.111, 0.193,amber)
    face(g, 0.619,2.489,-4.11, 0.012,0.205,0x80552c)
    g:box(0.797,2.504,4.173, 0.346,0.257,0.066,0x0b191d)
    sign(g, "7", 0.798,2.507,4.213, 0.193,amber)
    if not near then return end
    g:box(1.151,2.486,-1.944, 0.065,0.248,1.66,0x0b191d)
    sign(g, "7", 1.189,2.486,-1.282, 0.18,amber,1)
    sign(g, "WESTHAFEN", 1.189,2.486,-2.047, 0.161,amber,1)
end

local function roof(g, paint, accent, near)
    shell(g, {
        {2.345,1.148,-4.047,4.145,0.162},
        {2.657,1.163,-4.075,4.173,0.178,trim},
        {2.705,1.169,-4.046,4.162,0.159,paint},
        {2.789,1.091,-3.991,4.125,0.202,accent},
        {bus.roofY,0.964,-3.911,4.057,0.211,accent},
    }, trim)
    shell(g, {
        {2.814,0.758,-0.763,2.55,0.161},
        {2.943,0.758,-0.714,2.55,0.161,grey},
        {3.023,0.668,-0.527,2.457,0.178,accent},
    }, grey)
    if not near then return end
    for _, z in ipairs({-1.42, 3.253}) do g:box(0,2.84,z, 0.747,0.051,0.696,grey) end
    for _, z in ipairs({0.207, 1.641}) do
        g:tube(0,3.019,z, 0,3.032,z, 0.457,0.446,14,trim)
        for i = -3, 3 do
            local w, v = math.sqrt(0.19-i*i*0.01), z+i*0.1
            Surfaces.quad(g, {-w,3.04,v-0.02}, {-w,3.04,v+0.02}, {w,3.04,v+0.02}, {w,3.04,v-0.02}, grey)
        end
    end
end

local function nose(g, paint, accent, level)
    Body.nose(g, -3.968, 1.165, {
        {0.244,0.899,-4.158}, {0.307,0.934,-4.239,trim}, {0.524,0.934,-4.239,paint},
        {0.584,0.923,-4.211,paint}, {0.895,0.914,-4.193,accent}, {1.048,0.954,-4.169,trim},
    }, level)
    g:box(0,0.503,-4.234, 1.224,0.038,0.035,trim)
    g:box(0,1.069,-4.056, 2.037,0.118,0.21,trim)
    for s = -1, 1, 2 do
        g:tube(s*1.065,1.015,-4.062, s*1.043,2.401,-3.932, 0.09,0.08,7,trim)
        g:box(s*1.119,1.694,-3.955, 0.089,1.357,0.115,trim)
        Body.mirror(g, s, 1.26, 1.941, -3.989, 1.075, -4.01, paint, level == 0)
        local x = s*bus.lightX
        g:box(x,0.755,-4.19, 0.382,0.259,0.08,trim, 0,0,s*0.119)
        g:box(x,bus.lightY,-4.23, 0.232,0.099,0.042,white)
        g:box(s*0.91,0.783,-4.229, 0.039,0.151,0.031,0xf5a236)
        if level == 0 then
            g:box(s*0.752,0.833,-4.234, 0.277,0.025,0.026,white, 0,0,s*0.128)
            g:box(s*0.583,0.739,-4.231, 0.035,0.194,0.026,white, 0,0,s*0.459)
            g:box(s*0.743,0.386,-4.239, 0.162,0.054,0.027,trim)
            g:box(s*0.067,0.718,-4.218, 0.161,0.05,0.031,paint, 0,0,-s*0.477)
        end
    end
    if level ~= 0 then return end
    Cab.wipers(g, 1.113, -4.17)
    g:box(0,2.271,-3.987, 1.991,0.159,0.027,0x395969, 0,0.098)
    g:tube(0,0.797,-4.195, 0,0.797,-4.22, 0.047,0.044,10,0xf1a536)
end

local function rear(g, paint, accent, near)
    shell(g, {{0.244,1.118,3.871,4.169,0.115}, {0.312,1.15,3.864,4.22,0.133,trim},
              {1.054,1.15,3.864,4.22,0.133,paint}, {1.31,1.15,3.864,4.22,0.133,accent},
              {1.381,1.144,3.875,4.186,0.112,trim}}, trim)
    for s = -1, 1, 2 do
        g:box(s*1.013,1.856,4.069, 0.216,1.013,0.186,trim)
        g:box(s*bus.tailX,0.808,4.213, 0.253,0.52,0.044,trim)
        g:box(s*bus.tailX,bus.tailY,4.235, 0.206,0.133,0.022,red)
        if near then
            g:box(s*0.985,1.136,4.222, 0.039,0.501,0.024,red)
            g:box(s*bus.tailX,0.738,4.235, 0.204,0.072,0.021,0xf0952b)
            g:box(s*bus.tailX,0.635,4.235, 0.204,0.054,0.021,white)
            g:box(s*1.021,2.637,4.142, 0.116,0.034,0.042,red)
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
