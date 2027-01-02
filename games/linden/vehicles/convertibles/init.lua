local car = require("games.linden.vehicles.coachwork.car")
-- The open cars with a folding soft top, see docs/cabrios.md.
return {
    roadster = car({
        name = "Sielbrand", category = "Sportroadster",
        smooth = 30, paint = 0xe94e27, accent = 0x263346, halfWidth = 1.07, halfLength = 2.06, height = 1.53,
        axle = 1.24, track = 0.79, radius = 0.33,
        seatX = -0.4, seatY = -0.065, seatZ = 0.135,
        plateY = 0.335, plateRear = 0.54, third = {0.8,2.005,0.46,0.014},
        signs = {{0, 0.46, -2, 0.05}, {0, 0.676, 2.035, 0.045}},
        coach = require("games.linden.vehicles.coachwork.models.sielbrand"),
    }),
    cabrio = car({
        name = "Strandhafer", category = "Küstencabrio",
        smooth = 27, paint = 0x47b5ac, accent = 0xffe6b1, halfWidth = 1.06, halfLength = 2.24, height = 1.61,
        axle = 1.345, track = 0.77, radius = 0.32,
        seatX = -0.395, seatY = 0.005, seatZ = -0.03,
        plateY = 0.345, plateRear = 0.58, third = {0.868,2.172,0.3,0.014},
        signs = {{0, 0.582, -2.19, 0.06}, {0, 0.72, 2.195, 0.06}},
        coach = require("games.linden.vehicles.coachwork.models.strandhafer"),
    }),
}
