local coachwork = require("games.linden.vehicles.coachwork")
local cockpit = require("games.linden.vehicles.utility.cockpit")
local shelf = 0x1f2f35

local car = {
    name = "Sielwerk Tide", category = "Minivan", paint = 0x329789, accent = 0xf2e5c4,
    halfWidth = 1.12, halfLength = 2.51, height = 1.86,
    axle = 1.54, track = 0.83, radius = 0.355,
    seatX = -0.43, seatY = 0.13, seatZ = -0.62,
    frontZ = -2.4494, rearZ = 2.4005, plateY = 0.374, plateRear = 0.68,
    lightX = 0.598, lightY = 0.652, lightZ = -2.332,
    tailX = 0.716, tailY = 0.829, tailZ = 2.376, third = {1.69,2.2,0.42,0.014},
    indicators = {{0.65,0.461,-2.41,0.17,0.026}, {0.716,0.705,2.381,0.085,0.066}},
    roofY = 1.81, roofZ = 0.27,
    stripeX = 0.942, stripeY = 0.577, stripeZ = 0, stripeLength = 2.03,
    signs = {{0, 0.652, -2.376, 0.078}, {0, 0.86, 2.39, 0.07}},
    coach = require("games.linden.vehicles.coachwork.models.tide"),
}

function car.build(g, level, paint, accent)
    accent = accent or car.accent
    coachwork(g, car, level, paint or car.paint, accent)
    if level == 2 then return end
    g:box(0,0.98,1.86, 1.6,0.04,0.56, shelf)
    cockpit(g, car, level, accent, car.coach.cabin.cowl, 1.7,-0.74)
end

return car
