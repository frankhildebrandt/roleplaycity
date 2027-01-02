local car = require("games.linden.vehicles.coachwork.car")

return car({
    name = "Tordalk Skua", category = "Hypersportwagen", smooth = 32, paint = 0x15110c, accent = 0xf4f2ec,
    halfWidth = 1.14, halfLength = 2.42, height = 1.38,
    axle = 1.4, track = 0.868, radius = 0.385,
    seatX = -0.39, seatY = -0.15, seatZ = 0.1,
    plateY = 0.26, plateRear = 0.53, third = {0.92,2.2,0.34,0.01}, roofZ = -0.18, stripeZ = -0.4, stripeLength = 0.72,
    signs = {{0, 0.41, -2.27, 0.055}, {0, 0.745, 2.28, 0.05}},
    coach = require("games.linden.vehicles.coachwork.models.skua"),
})
