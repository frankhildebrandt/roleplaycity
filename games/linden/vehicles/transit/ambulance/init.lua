local Cast = require("games.linden.vehicles.coachwork.cast")
local Box = require("games.linden.vehicles.transit.ambulance.box")
local Livery = require("games.linden.vehicles.transit.ambulance.livery")
local Shape = require("games.linden.vehicles.transit.ambulance.shape")
local Ward = require("games.linden.vehicles.transit.ambulance.ward")
local cab = require("games.linden.vehicles.transit.cabin")
local chassis = require("games.linden.vehicles.transit.chassis")
local distant = require("games.linden.vehicles.transit.ambulance.distant")

-- A transporter with the sick bay of the clinic on its chassis. Only the clinic drives it. "cab" holds the curves of
-- its front.
local ambulance = {
    name = "Boddengut 72 R", category = "Rettungswagen", smooth = 40, cab = Shape.cab,
    halfWidth = 1.34, halfLength = 3.58, height = 3.15,
    axle = 2.06, track = 0.91, radius = 0.435,
    seatX = -0.54, seatY = 0.82, seatZ = -2.34,
    frontZ = -3.536, rearZ = 3.52, plateY = 0.529,
    lightX = 0.775, lightY = 1.0, lightZ = -3.43,
    tailX = 0.945, tailY = 0.905, tailZ = 3.473,
    indicators = {{1.045,1.05,-3.335,0.05,0.2}, {0.945,0.795,3.475,0.16,0.07}},
    paint = 0xf1efe6, accent = 0x0d7f78,
    roofY = 2.99, roofZ = -1.9,
    stripeX = 1.12, stripeY = 1.36, stripeZ = 1.08, stripeLength = 4.28,
    signs = {{0, 1.09, -3.5, 0.11, 0.06}, {0.45, 0.86, 3.45, 0.115}},
    -- The sick bay: the floor, the middle of the stretcher, the height of its roof and the edge above the rear doors.
    emergency = true, floorY = 1.06, litter = {x = 0.33, z = 1.72}, gate = {x = 1.06, z = 3.44, low = 1.07, high = 2.83},
}

local pour = Cast.keep(function(g, level)
    if level == 2 then return distant(g, ambulance, Cast.paint, Cast.roof) end
    chassis(g, ambulance, level)
    cab(g, Shape.cab, level, Cast.paint, Cast.roof)
    Box.build(g, level, Cast.paint, Cast.roof)
    Ward.build(g, ambulance, Cast.roof, level)
    Livery.flanks(g, ambulance, Cast.roof)
end)

function ambulance.build(g, level, paint, accent)
    pour(g, level, paint or ambulance.paint, accent or ambulance.accent)
end

ambulance.fittings = require("games.linden.vehicles.transit.ambulance.fittings")
return ambulance
