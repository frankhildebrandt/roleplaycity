local car = require("games.linden.vehicles.coachwork.car")

return car({
    name = "Tordalk Sterntaucher", category = "Sportwagen", smooth = 32, paint = 0x465c6e,
    halfWidth = 1.08, halfLength = 2.24, height = 1.295,
    axle = 1.26, track = 0.84, radius = 0.375,
    seatX = -0.37, seatY = -0.165, seatZ = 0.1,
    plateY = 0.335, plateRear = 0.49, third = {0.892,2.04,0.34,0.01}, roofZ = 0.16, stripeZ = -0.2, stripeLength = 0.9,
    signs = {{0, 0.49, -2.068, 0.052, 0.72}, {0, 0.65, 2.15, 0.045}},
    coach = require("games.linden.vehicles.coachwork.models.sterntaucher"),
})
