local Cast = require("games.linden.vehicles.coachwork.cast")
local cab = require("games.linden.vehicles.transit.cabin")
local chassis = require("games.linden.vehicles.transit.chassis")
local Shape = require("games.linden.vehicles.transit.truck.shape")
local cargo = require("games.linden.vehicles.transit.truck.cargo")
local crest = require("games.linden.vehicles.transit.truck.crest")
local distant = require("games.linden.vehicles.transit.truck.distant")
local livery = require("games.linden.vehicles.transit.truck.livery")
local underbody = require("games.linden.vehicles.transit.truck.underbody")

-- The truck of the freight company. "cab" holds the curves of its front.
local truck = {
    name = "Boddengut 72", category = "Lkw", smooth = 40, cab = Shape.cab,
    halfWidth = 1.34, halfLength = 3.58, height = 3.26,
    axle = 2.06, track = 0.91, radius = 0.435,
    seatX = -0.54, seatY = 0.82, seatZ = -2.34,
    frontZ = -3.536, rearZ = 3.52, plateY = 0.529,
    lightX = 0.785, lightY = 0.63, lightZ = -3.47,
    tailX = 0.749, tailY = 0.672, tailZ = 3.526,
    indicators = {{1.045,0.63,-3.392,0.05,0.18}, {0.947,0.672,3.528,0.092,0.104}},
    paint = 0xde542e, accent = 0xf3ebd2,
    roofY = 2.61, roofZ = -2.835,
    stripeX = 1.12, stripeY = 1.36, stripeZ = 1.08, stripeLength = 4.28,
    signs = {{0, 1.345, -3.478, 0.14}, {0.53, 2.606, 3.478, 0.24}},
}

local pour = Cast.keep(function(g, level)
    if level == 2 then return distant(g, truck, Cast.paint, Cast.roof) end
    chassis(g, truck, level)
    underbody(g, truck, level)
    cab(g, Shape.cab, level, Cast.paint, Cast.roof)
    crest(g, level, Cast.paint, Cast.roof)
    cargo(g, level, Cast.paint, Cast.roof)
    livery(g, level, Cast.paint, Cast.roof)
end)

function truck.build(g, level, paint, accent)
    pour(g, level, paint or truck.paint, accent or truck.accent)
end

return truck
