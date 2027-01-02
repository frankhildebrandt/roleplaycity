local car = require("games.linden.vehicles.coachwork.car")

return car({
    name = "Tordalk Säbler", category = "Sportcoupé", smooth = 32, paint = 0x0e3a29,
    halfWidth = 1.15, halfLength = 2.5, height = 1.38,
    axle = 1.43, track = 0.88, radius = 0.38,
    seatX = -0.39, seatY = -0.15, seatZ = 0.45,
    plateY = 0.25, plateRear = 0.48, third = {0.915,2.1,0.34,0.01}, roofZ = 0.45, stripeZ = -0.4, stripeLength = 0.72,
    signs = {{0, 0.415, -2.44, 0.045}, {0, 0.66, 2.29, 0.042}},
    coach = require("games.linden.vehicles.coachwork.models.saebler"),
})
