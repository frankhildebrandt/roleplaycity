local Panels = require("games.linden.vehicles.convertibles.panels")
local body = require("games.linden.vehicles.convertibles.body")
local cabin = require("games.linden.vehicles.convertibles.cabin")
local distant = require("games.linden.vehicles.convertibles.distant")
local canopy = require("games.linden.vehicles.supersport.canopy")
local trim = require("games.linden.vehicles.supersport.trim")

-- A closed two-seater with its engine behind the cabin. Raised wings stand over a low bonnet, and the roof runs down
-- to the tail in one sweep.
local spec = {
    name = "Kliffwerk Orkan", category = "Supersportler", smooth = 32,
    halfWidth = 1.13, halfLength = 2.27, height = 1.36,
    axle = 1.3, track = 0.862, radius = 0.345,
    seatX = -0.39, seatY = -0.15, seatZ = 0.10,
    frontZ = -2.222, rearZ = 2.222, plateY = 0.337,
    lightX = 0.62, lightY = 0.532, lightZ = -2.231,
    tailX = 0.62, tailY = 0.765, tailZ = 2.231,
    indicators = {{0.764,0.35,-2.23,0.018,0.1}, {0.765,0.75,2.234,0.13,0.022}},
    stripeX = 0.976, stripeY = 0.47, stripeZ = -0.18, stripeLength = 1.12,
    signs = {{0, 0.515, -2.222, 0.075}, {0, 0.6, 2.222, 0.08}},
    roofY = 1.352, roofZ = 0.16,
    paint = 0xffcf1a, accent = 0x1d252c,
}

local model = {
    spec = spec, sport = true, floor = 0.088,
    screenZ = -0.865, screenY = 0.802, header = -0.215, shelf = 0.5, deck = 0.902,
    sections = {
        {-2.215,0.79,0.505,0.585,0.578,0.51},
        {-2.09,0.925,0.585,0.68,0.625,0.535},
        {-1.735,1.0,0.735,0.822,0.727,0.625},
        {-1.3,1.022,0.822,0.893,0.795,0.715, well = true},
        {-0.865,0.976,0.72,0.84,0.802,0.802},
        {-0.15,0.976,0.692,0.808,0.8},
        {0.5,0.976,0.775,0.912,0.902,0.902},
        {0.865,1.022,0.83,0.957,0.915,0.915},
        {1.3,1.052,0.852,0.982,0.925,0.925, well = true},
        {1.735,1.035,0.82,0.962,0.925,0.925},
        {2.08,0.972,0.79,0.905,0.905,0.905},
        {2.215,0.9,0.735,0.845,0.868,0.872},
    },
}

function spec.build(g, level, paint, accent)
    paint, accent = paint or spec.paint, accent or spec.accent
    if level == 2 then
        distant(g, model, paint)
    else
        body(g, model, level, paint, accent)
        cabin(g, model, level, paint, accent)
        trim(g, model, level, paint, accent)
    end
    canopy(g, model, level, paint, accent)
end

function spec.decal(g, level, color)
    if level == 2 then return end
    Panels.stripe(g, spec, -0.72, 0.42, 0.3, 0.4, 0.05, color)
    if level == 0 then Panels.stripe(g, spec, -0.6, 0.42, 0.365, 0.47, 0.012, color) end
end

return spec
