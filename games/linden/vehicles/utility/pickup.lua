local car = require("games.linden.vehicles.coachwork.car")

return car({
    name = "Riffwerft Kapp", category = "Pick-up", paint = 0xe38b29,
    halfWidth = 1.17, halfLength = 2.69, height = 1.98,
    axle = 1.65, track = 0.895, radius = 0.425,
    seatX = -0.46, seatY = 0.28, seatZ = -0.15,
    plateY = 0.53, plateRear = 0.755, third = {1.822,0.545,0.35,0.03}, roofZ = -0.166, stripeLength = 1.9,
    signs = {{0, 0.83, -2.6, 0.1}, {0, 0.92, 2.584, 0.085}},
    coach = require("games.linden.vehicles.coachwork.models.kapp"),
})
