local coachwork = require("games.linden.vehicles.coachwork")
local cockpit = require("games.linden.vehicles.utility.cockpit")
local shelf = 0x1d282f

local car = {
    name = "Kliffwerk Skar", category = "SUV", paint = 0x246893, accent = 0xe7b369,
    halfWidth = 1.12, halfLength = 2.36, height = 1.86,
    axle = 1.43, track = 0.84, radius = 0.386,
    seatX = -0.43, seatY = 0.17, seatZ = -0.2,
    frontZ = -2.287, rearZ = 2.214, plateY = 0.515, plateRear = 0.78,
    lightX = 0.64, lightY = 0.8165, lightZ = -2.155,
    tailX = 0.74, tailY = 0.917, tailZ = 2.196, third = {1.69,2.08,0.42,0.014},
    indicators = {{0.65,0.5535,-2.262,0.17,0.032}, {0.74,0.7915,2.196,0.12,0.06}},
    roofY = 1.787, roofZ = 0.3,
    stripeX = 0.952, stripeY = 0.66, stripeZ = 0, stripeLength = 1.7,
    signs = {{0, 0.8, -2.2, 0.1}, {0, 0.965, 2.204, 0.07}},
    coach = require("games.linden.vehicles.coachwork.models.skar"),
}

function car.build(g, level, paint, accent)
    coachwork(g, car, level, paint or car.paint, accent or car.accent)
    if level == 2 then return end
    g:box(0,1.06,1.6, 1.64,0.04,1.0, shelf)
    cockpit(g, car, level, accent or car.accent, car.coach.cabin.cowl, 1.68,-0.5)
end

return car
