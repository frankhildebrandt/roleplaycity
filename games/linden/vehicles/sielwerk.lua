local car = require("games.linden.vehicles.coachwork.car")
-- The big cars of Sielwerk.
return {
    vesper = car({
        name = "Sielwerk Vesper", category = "Limousine",
        smooth = 27, paint = 0x36538c, halfWidth = 1.08, halfLength = 2.39, height = 1.54,
        axle = 1.435, track = 0.803, radius = 0.347,
        seatX = -0.425, seatY = -0.035, seatZ = 0.015,
        plateY = 0.385, plateRear = 0.64, third = {1.325, 1.24, 0.34, 0.02},
        signs = {{0, 0.592, -2.33, 0.07}, {0, 0.785, 2.335, 0.052}},
        coach = require("games.linden.vehicles.coachwork.models.vesper"),
    }),
}
