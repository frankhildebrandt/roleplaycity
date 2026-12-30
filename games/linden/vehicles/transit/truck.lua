local Curves = require("games.linden.vehicles.transit.curves")
local Body = require("games.linden.vehicles.transit.bodywork")
local Cab = require("games.linden.vehicles.transit.cab")
local Freight = require("games.linden.vehicles.transit.freight")
local Glass = require("games.linden.vehicles.glass")
local distant = require("games.linden.vehicles.transit.distant")
local truck = {
    name = "Boddengut 72", category = "Lkw", smooth = 40,
    halfWidth = 1.34, halfLength = 3.58, height = 3.26,
    axle = 2.06, track = 0.91, radius = 0.435,
    seatX = -0.54, seatY = 0.82, seatZ = -2.34,
    frontZ = -3.536, rearZ = 3.52, plateY = 0.529,
    lightX = 0.711, lightY = 0.801, lightZ = -3.526,
    tailX = 0.749, tailY = 0.672, tailZ = 3.526,
    indicators = {{0.853,0.827,-3.52,0.048,0.176}, {0.947,0.672,3.528,0.092,0.104}},
    paint = 0xde542e, accent = 0xf3ebd2,
    roofY = 2.65, roofZ = -2.835,
    stripeX = 1.12, stripeY = 1.36, stripeZ = 1.08, stripeLength = 4.28,
}
local rubber, bright = 0x1e2d33, 0xbed0cf

local function nose(g, paint, accent, level)
    Curves.endPanel(g, -3.088, 1.067, {
        {0.289,0.791,-3.417}, {0.319,0.819,-3.504,rubber}, {0.365,0.828,-3.536,rubber},
        {0.612,0.828,-3.536,rubber},
        {0.668,0.841,-3.49,paint}, {1.023,0.841,-3.464,paint}, {1.486,0.804,-3.445,paint},
        {1.593,0.841,-3.421,accent}, {1.653,0.865,-3.4,rubber},
    }, level == 0 and 10 or 5, rubber)
    g:box(0,0.916,-3.462, 1.061,0.531,0.072,rubber)
    g:box(0,1.336,-3.425, 1.446,0.17,0.115,rubber)
    g:box(0,1.335,-3.48, 1.325,0.031,0.047,bright)
    for s = -1, 1, 2 do
        local x = s*truck.lightX
        g:box(s*0.72,0.826,-3.449, 0.354,0.298,0.097,rubber)
        g:box(x,truck.lightY,-3.504, 0.231,0.106,0.044,0xd4e7e0)
        g:box(s*0.853,0.827,-3.487, 0.048,0.176,0.061,0xf39728)
        if level == 0 then
            g:box(s*0.687,0.924,-3.505, 0.25,0.028,0.022,0xf6efcf)
            g:box(s*0.57,0.876,-3.503, 0.027,0.107,0.022,0xf6efcf)
            g:box(s*0.645,0.464,-3.535, 0.202,0.054,0.028,bright)
            g:box(s*0.064,1.34,-3.508, 0.143,0.091,0.034,accent, 0,0,s*0.4)
        end
    end
    if level ~= 0 then return end
    for i = 0, 4 do
        g:box(0,0.718+0.101*i,-3.506, 0.79+0.042*i,0.031,0.028,0x697f82)
    end
    g:box(0,0.911,-3.514, 0.053,0.492,0.028,rubber)
end

-- Keep the air deflector behind the flat section reserved for roof fittings.
local function canopy(g, paint, accent, level)
    local edge = {
        {2.476,1.042,-3.243,-1.34,0.147},
        {2.53,1.057,-3.247,-1.324,0.159,rubber},
        {2.583,1.048,-3.229,-1.333,0.154,paint},
    }
    Curves.crown(edge, truck.roofY, 0.112, level == 0 and 4 or 3, accent)
    Curves.shell(g, edge, rubber, level == 0 and 6 or 3)
    Curves.shell(g, {
        {2.636,0.937,-2.548,-1.405,0.175},
        {2.724,0.96,-2.38,-1.375,0.173,paint},
        {2.959,0.985,-2.023,-1.341,0.172,paint},
        {3.064,0.982,-1.84,-1.333,0.147,paint},
        {3.111,0.955,-1.728,-1.351,0.128,paint},
        {3.125,0.924,-1.638,-1.382,0.1,paint},
    }, nil, level == 0 and 5 or 2)
    if level ~= 0 then return end
    for _, x in ipairs({-0.795, -0.165, 0, 0.165, 0.795}) do
        g:box(x,2.573,-3.228, 0.081,0.044,0.042,0xf7b342)
    end
end

local function cabSide(g, s, paint, accent, level)
    local x = s*1.028
    Body.arch(g, truck, s, -truck.axle, 1.067, 0.293, 1.019, paint, level)
    g:box(x,0.656,-2.8415, 0.078,0.726,0.493,paint)
    g:box(x,0.656,-1.4375, 0.078,0.726,0.175,paint)
    g:box(x,1.308,-2.219, 0.078,0.578,1.738,paint)
    g:box(x,1.627,-2.219, 0.085,0.064,1.738,rubber)
    g:box(s*1.019,2.064,-1.551, 0.095,0.84,0.402,paint)
    g:box(s*0.996,2.056,-1.773, 0.106,0.845,0.068,rubber)
    g:tube(s*0.94,1.612,-3.35, s*0.902,2.512,-3.129, 0.085,0.076,level == 0 and 14 or 8,paint)
    Body.mirror(g, s, 1.235, 2.071, -3.057, 0.93, -3.286, paint, level == 0)
    Body.face(g, s*1.071,1.5395,-2.219, 1.738,0.107,accent,s)
    Glass.side(g, s, {0.94,1.612,-3.35}, {0.902,2.512,-3.129}, {0.99,2.48,-1.773}, {0.99,1.627,-1.773})
    if level ~= 0 then return end
    g:tube(s*0.897,1.653,-3.334, s*0.864,2.48,-3.127, 0.062,0.049,6,rubber)
    g:box(s*1.068,1.305,-1.756, 0.012,0.566,0.014,rubber)
    g:box(s*1.071,1.445,-1.919, 0.025,0.099,0.202,rubber)
    g:box(s*1.085,1.456,-1.919, 0.019,0.028,0.155,bright)
    g:box(s*1.075,0.632,-2.823, 0.025,0.515,0.37,rubber)
    for i = 0, 1 do
        g:box(s*1.027,0.396+0.277*i,-2.823, 0.158,0.052,0.376,bright)
    end
    g:box(s*1.068,0.951,-2.823, 0.023,0.043,0.137,0xe89c31)
end

function truck.build(g, level, paint, accent)
    paint, accent = paint or truck.paint, accent or truck.accent
    if level == 2 then return distant.truck(g, truck, paint, accent) end
    Freight.frame(g, truck, level)
    Freight.box(g, paint, accent, level)
    canopy(g, paint, accent, level)
    Glass.across(g, true, {0.94,1.612,-3.35}, {0.902,2.512,-3.129})
    nose(g, paint, accent, level)
    g:box(0,1.73,-1.409, 2.042,1.538,0.116,rubber)
    g:box(0,0.995,-2.291, 2.021,0.088,1.795,rubber)
    g:box(0,1.584,-3.214, 1.888,0.164,0.269,rubber)
    g:box(0,1.305,-3.136, 2.058,0.634,0.107,rubber)
    for s = -1, 1, 2 do
        cabSide(g, s, paint, accent, level)
        Cab.seat(g, truck, s*truck.seatX, paint, level == 0)
    end
    if level == 0 then
        Cab.controls(g, truck, paint)
        Cab.radio(g, 0.03,1.665,-3.032)
        g:box(0,1.224,-2.378, 0.429,0.375,1.744,rubber)
        g:box(0,1.719,-3.183, 1.958,0.112,0.284,0x354347)
        g:box(0.535,1.652,-2.962, 0.804,0.062,0.056,paint)
        g:tube(-0.109,1.385,-2.639, -0.148,1.546,-2.534, 0.025,0.026,7,bright)
        g:oval(-0.148,1.55,-2.528, 0.048,0.057,0.049,8,rubber)
    end
end

return truck
