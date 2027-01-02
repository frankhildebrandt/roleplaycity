local Forward = require("games.linden.vehicles.transit.cabin.forward")
local part = require("games.linden.vehicles.transit.part")
-- The curves of the truck, see transit/hull.lua: {height, metres inwards} for the sides and {height, Z} for both ends.

-- An upright cab with a tall bumper, a wide windscreen and dark mudguards.
local cab = part {
    face = Forward,
    width = 1.066, corner = 0.16, heel = 0.05, bow = 0.07, low = 0.3, plastic = 0.84, floor = 1.03, back = -1.34,
    step = {depth = 0.18, low = 0.3, dark = true, rungs = {0.37, 0.67}},
    flank = {{0.3,0.02}, {0.42,0}, {1.5,0}, {2.46,0.06}},
    nose = {{0.3,-3.455}, {0.36,-3.5}, {0.48,-3.518}, {0.79,-3.518}, {0.826,-3.5}, {0.84,-3.47}, {1.3,-3.464}, {1.56,-3.438}, {2.46,-3.21}},
    tail = {{0,-1.34}},
    roof = {top = 2.46, radius = 0.14, rise = 0.13, crown = 0.03},
    cowl = 1.57, flap = 1.53, bonnet = 0.885, grip = {-1.905, 1.3}, hook = 0.42,
    slots = {{0,0.645,0.56,0.775}, {0,0.36,0.5,0.43}}, fog = {0.84,0.385,0.036},
    lamp = {low = 0.47, high = 0.765, split = 0.675},
    headlamp = {
        corners = {{0.685,0.505}, {1.05,0.505}, {1.095,0.73}, {0.685,0.73}}, round = 0.025, pieces = {8,5,8,5}, far = {3,1,3,1},
        units = {{0.785,0.63,0.078}, {0.935,0.63,0.064}},
        line = {{0.705,0.525}, {1.0,0.525}, {1.0,0.54}, {0.705,0.54}},
        amber = {{1.022,0.535}, {1.046,0.535}, {1.075,0.71}, {1.03,0.71}},
    },
    nosepiece = {top = 1.285, grille = {low = 0.875, high = 1.245, foot = 0.57, half = 0.645, slats = 6}},
    door = {sill = 1.022, belt = 1.55, top = 2.38, front = -3.06, corner = -3.055, head = -2.94, rear = -1.762,
            glass = {0.045,0.05,0.05,0.06}, round = 0.05},
    windscreen = {low = 1.6, high = 2.41, foot = 0.95, head = 0.92},
    arch = {radius = 0.502, depth = 0.7, lip = 0.05, front = 0.7, dark = true},
    mirror = {1.235, 2.0, -3.13, width = 0.2, height = 0.46, arms = {-0.17, 0.15}, painted = true},
    cabin = {cowl = -3.3, base = 1.66}, belt = 1.55, lining = 1.02,
    trim = {wood = 0x6b7679, leather = 0x2c363a},
    seats = {leather = 0x2a3338, cloth = 0x3e5a62},
}

-- The deflector leads the wind from the roof of the cab over the box. The roof in front of it stays free for fittings.
local deflector = part {
    width = 0.925, corner = 0.24, heel = 0.05, bow = 0.06, low = 2.58, flank = {{2.58,0}, {2.9,0.015}, {3.05,0.05}, {3.13,0.1}},
    nose = {{2.58,-2.5}, {2.64,-2.465}, {2.8,-2.33}, {3.0,-2.08}, {3.08,-1.93}, {3.13,-1.78}}, tail = {{0,-1.35}},
    roof = {top = 3.13, radius = 0.03, rise = 0.015, crown = 0.01},
}

-- The box for the freight stands on a rail. Metal covers its edges.
local box = part {
    width = 1.12, corner = 0.045, heel = 0.045, low = 1.0, rail = 1.1, cornice = 3.13, edge = 0.055,
    flank = {{0,0}}, nose = {{0,-1.245}}, tail = {{0,3.446}},
    roof = {top = 3.2, radius = 0.045, crown = 0.015},
}

return {cab = cab, deflector = deflector, box = box}
