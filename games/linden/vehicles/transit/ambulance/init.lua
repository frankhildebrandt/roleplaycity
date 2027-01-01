local Tractor = require("games.linden.vehicles.transit.tractor")
local Freight = require("games.linden.vehicles.transit.freight")
local Ward = require("games.linden.vehicles.transit.ambulance.ward")
local Livery = require("games.linden.vehicles.transit.ambulance.livery")
local distant = require("games.linden.vehicles.transit.ambulance.distant")

-- The chassis and the cab of the Boddengut 72 with the sick bay of the clinic on top. Only the clinic drives it.
local ambulance = {
    name = "Boddengut 72 R", category = "Rettungswagen", smooth = 40,
    halfWidth = 1.34, halfLength = 3.58, height = 3.15,
    axle = 2.06, track = 0.91, radius = 0.435,
    seatX = -0.54, seatY = 0.82, seatZ = -2.34,
    frontZ = -3.536, rearZ = 3.52, plateY = 0.529,
    lightX = 0.711, lightY = 0.801, lightZ = -3.526,
    tailX = 0.749, tailY = 0.672, tailZ = 3.526,
    indicators = {{0.853,0.827,-3.52,0.048,0.176}, {0.947,0.672,3.528,0.092,0.104}},
    paint = 0xf1efe6, accent = 0x0d7f78,
    roofY = 2.65, roofZ = -2.835,
    stripeX = 1.12, stripeY = 1.36, stripeZ = 1.08, stripeLength = 4.28,
    signs = {{0, 1.325, -3.503, 0.16}, {0.663, 1.385, 3.464, 0.115}},
    -- The sick bay: the floor, the middle of the stretcher, the height of its roof and the edge above the rear doors.
    emergency = true, floorY = 1.06, litter = {x = 0.33, z = 1.72}, gate = {x = 1.06, z = 3.44, low = 1.07, high = 2.83},
}

function ambulance.build(g, level, paint, accent)
    paint, accent = paint or ambulance.paint, accent or ambulance.accent
    if level == 2 then return distant(g, ambulance, paint, accent) end
    Freight.frame(g, ambulance, level)
    Ward.body(g, ambulance, paint, accent, level)
    Livery.flanks(g, ambulance, paint, accent, level)
    Tractor.build(g, ambulance, level, paint, accent)
end

ambulance.fittings = require("games.linden.vehicles.transit.ambulance.fittings")
return ambulance
