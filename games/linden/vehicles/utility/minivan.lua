local car = require("games.linden.vehicles.coachwork.car")

return car({
    name = "Sielwerk Tide", category = "Minivan", paint = 0x329789, accent = 0xf2e5c4,
    halfWidth = 1.12, halfLength = 2.51, height = 1.86,
    axle = 1.54, track = 0.83, radius = 0.355,
    seatX = -0.43, seatY = 0.13, seatZ = -0.62,
    plateY = 0.374, plateRear = 0.68, third = {1.69,2.2,0.42,0.014}, roofZ = 0.27,
    signs = {{0, 0.652, -2.376, 0.078}, {0, 0.86, 2.39, 0.07}},
    coach = require("games.linden.vehicles.coachwork.models.tide"),
})
