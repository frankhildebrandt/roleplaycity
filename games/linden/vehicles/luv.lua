local coachwork = require("games.linden.vehicles.coachwork")
local cockpit = require("games.linden.vehicles.utility.cockpit")
local shelf = 0x1b242a

local car = {
    name = "Reetwerft Luv S", category = "Kleinwagen", paint = 0xff5d29, accent = 0x222e39,
    halfWidth = 1.02, halfLength = 1.96, height = 1.55,
    axle = 1.24, track = 0.754, radius = 0.32,
    seatX = -0.39, seatY = -0.025, seatZ = 0.185,
    frontZ = -1.875, rearZ = 1.816, plateY = 0.3, plateRear = 0.66,
    lightX = 0.58, lightY = 0.634, lightZ = -1.755,
    tailX = 0.59, tailY = 0.721, tailZ = 1.795, third = {1.415,1.245,0.34,0.016},
    indicators = {{0.58,0.416,-1.848,0.15,0.042}, {0.6405,0.6395,1.797,0.094,0.066}},
    roofY = 1.538, roofZ = 0.45,
    stripeX = 0.86, stripeY = 0.53, stripeZ = -0.09, stripeLength = 1.14,
    signs = {{0, 0.634, -1.8, 0.07}, {0, 0.815, 1.797, 0.06, 0.2}},
    coach = require("games.linden.vehicles.coachwork.models.luv"),
}

-- The dashboard wears the colour of the body.
function car.build(g, level, paint, accent)
    paint = paint or car.paint
    coachwork(g, car, level, paint, accent or car.accent)
    if level == 2 then return end
    g:box(0,0.875,1.25, 1.44,0.04,0.74, shelf)
    cockpit(g, car, level, paint, car.coach.cabin.cowl, 1.43,-0.18)
end

return car
