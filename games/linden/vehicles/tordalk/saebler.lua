local car = require("games.linden.vehicles.coachwork.car")

return car({
    name = "Tordalk Säbler", category = "Sportcoupé", smooth = 32, paint = 0x0e3a29,
    halfWidth = 1.15, halfLength = 2.4, height = 1.36,
    axle = 1.4, track = 0.865, radius = 0.36,
    seatX = -0.39, seatY = -0.15, seatZ = 0.42,
    plateY = 0.285, plateRear = 0.545, third = {0.91,2.1,0.34,0.01}, roofZ = 0.45, stripeZ = -0.4, stripeLength = 0.72,
    signs = {{0, 0.475, -2.3, 0.05}, {0, 0.69, 2.25, 0.042}},
    coach = require("games.linden.vehicles.coachwork.models.saebler"),
})
