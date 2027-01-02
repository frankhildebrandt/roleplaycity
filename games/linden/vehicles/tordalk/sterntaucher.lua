local car = require("games.linden.vehicles.coachwork.car")

return car({
    name = "Tordalk Sterntaucher", category = "Sportwagen", smooth = 32, paint = 0xffcf1a, accent = 0x1d252c,
    halfWidth = 1.13, halfLength = 2.27, height = 1.36,
    axle = 1.3, track = 0.862, radius = 0.345,
    seatX = -0.39, seatY = -0.15, seatZ = 0.1,
    plateY = 0.285, plateRear = 0.52, third = {0.91,2.1,0.34,0.01}, roofZ = 0.16, stripeZ = -0.4, stripeLength = 0.72,
    signs = {{0, 0.45, -2.135, 0.055}, {0, 0.735, 2.17, 0.05}},
    coach = require("games.linden.vehicles.coachwork.models.orkan"),
})
