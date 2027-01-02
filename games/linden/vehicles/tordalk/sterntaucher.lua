local car = require("games.linden.vehicles.coachwork.car")

return car({
    name = "Tordalk Sterntaucher", category = "Sportwagen", smooth = 32, paint = 0x8295a3,
    halfWidth = 1.08, halfLength = 2.2, height = 1.32,
    axle = 1.25, track = 0.815, radius = 0.35,
    seatX = -0.37, seatY = -0.15, seatZ = 0.1,
    plateY = 0.27, plateRear = 0.49, third = {0.91,2.04,0.34,0.01}, roofZ = 0.16, stripeZ = -0.2, stripeLength = 0.9,
    signs = {{0, 0.47, -2.016, 0.052, 0.72}, {0, 0.65, 2.11, 0.045}},
    coach = require("games.linden.vehicles.coachwork.models.sterntaucher"),
})
