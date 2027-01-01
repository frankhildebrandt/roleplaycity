local Tractor = require("games.linden.vehicles.transit.tractor")
local Freight = require("games.linden.vehicles.transit.freight")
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
    stripeX = 1.12, stripeY = 1.36, stripeZ = 1.08, stripeLength = 4.28, deflector = true,
    signs = {{0, 1.325, -3.503, 0.16}, {0.663, 2.606, 3.478, 0.24}},
}

function truck.build(g, level, paint, accent)
    paint, accent = paint or truck.paint, accent or truck.accent
    if level == 2 then return distant.truck(g, truck, paint, accent) end
    Freight.frame(g, truck, level)
    Freight.box(g, paint, accent, level)
    Tractor.build(g, truck, level, paint, accent)
end

return truck
