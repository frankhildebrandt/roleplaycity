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
    foerde = car({
        name = "Sielwerk Förde", category = "Kombi",
        smooth = 27, paint = 0x35867a, halfWidth = 1.1, halfLength = 2.49, height = 1.7,
        axle = 1.48, track = 0.824, radius = 0.36,
        seatX = -0.435, seatY = 0.045, seatZ = -0.014,
        plateY = 0.43, plateRear = 0.71, third = {1.492, 2.088, 0.36, 0.016}, roofZ = 0.57,
        signs = {{0, 0.645, -2.43, 0.07}, {0, 0.886, 2.424, 0.055}},
        coach = require("games.linden.vehicles.coachwork.models.foerde"),
    }),
}
