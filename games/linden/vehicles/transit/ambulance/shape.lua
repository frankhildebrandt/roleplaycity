local Hull = require("games.linden.vehicles.transit.hull")
-- The curves of the ambulance, see transit/hull.lua: {height, metres inwards} for the sides and {height, Z} for both ends.
local common = {
    hull = Hull, axle = 2.06, radius = 0.435, seatX = -0.54, seatY = 0.82, seatZ = -2.34, plateY = 0.529, frontZ = -3.536,
}

local function part(shape)
    local spec = {coach = shape}
    for key, value in pairs(common) do spec[key] = value end
    return spec
end

-- A transporter with a short steep bonnet, tall lamps and a wide dark grille.
local cab = part {
    width = 1.066, corner = 0.2, heel = 0.04, bow = 0.08, low = 0.3, plastic = 0.6, floor = 1.03, back = -1.34, step = 0.16,
    flank = {{0.3,0.022}, {0.5,0}, {1.3,0}, {1.6,0.016}, {2.46,0.105}},
    nose = {{0.28,-3.46}, {0.36,-3.508}, {0.596,-3.522}, {0.602,-3.502}, {0.8,-3.498}, {1.12,-3.478}, {1.28,-3.436}, {1.46,-3.335}, {1.68,-3.205}, {2.07,-3.04}, {2.46,-2.875}},
    tail = {{0,-1.34}},
    roof = {top = 2.46, radius = 0.13, rise = 0.11, crown = 0.03},
    cowl = 1.64, bonnet = 0.9, grip = {-1.905, 1.3}, hook = 0.62,
    slots = {{0.3,0.4,0.56,0.49}}, fog = {0.84,0.45,0.045},
    lamp = {low = 0.78, high = 1.28, split = 0.61},
    headlamp = {
        corners = {{0.655,0.86}, {0.985,0.835}, {1.085,1.18}, {0.695,1.135}}, round = 0.03, pieces = {8,5,8,5}, far = {3,1,3,1},
        units = {{0.775,1.0,0.082}, {0.925,1.02,0.066}},
        line = {{0.69,0.885}, {0.965,0.863}, {0.972,0.885}, {0.697,0.907}},
        amber = {{1.018,0.93}, {1.034,0.93}, {1.07,1.155}, {1.03,1.15}},
    },
    nosepiece = {grille = {low = 0.84, high = 1.17, foot = 0.53, half = 0.58, slats = 5, line = 1.01}},
    door = {sill = 1.022, belt = 1.42, top = 2.38, front = -3.06, corner = -3.045, head = -2.58, rear = -1.762,
            drop = 0, glass = {0.045,0.05,0.05,0.06}, round = 0.05},
    windscreen = {low = 1.66, high = 2.4, foot = 0.93, head = 0.9},
    arch = {radius = 0.502, depth = 0.7, lip = 0.05, front = 0.7},
    mirror = {1.245, 1.93, -3.06, width = 0.17, height = 0.4, arms = {-0.13, 0.12}},
    cabin = {cowl = -3.19, base = 1.7}, belt = 1.42, lining = 1.02,
    trim = {wood = 0x6b7679, leather = 0x2c363a},
    seats = {leather = 0x2a3338, cloth = 0x3e5a62},
}

-- The box of the sick bay with skirts between the wheels.
local box = part {
    width = 1.12, corner = 0.07, heel = 0.06, low = 0.42, skirt = 1.0, top = 2.9,
    flank = {{0.42,0.012}, {0.6,0}, {2.9,0}}, nose = {{0,-1.245}}, tail = {{0,3.446}}, roof = {},
    arch = {radius = 0.502, depth = 0.7, lip = 0.05},
    windows = {{-0.53, right = true}, {2.35}}, window = {low = 2.05, high = 2.59, half = 0.38},
}

-- The hood above the cab shares the roof with the box. Its lamps reach around both corners.
local canopy = part {
    width = 1.12, corner = 0.3, heel = 0.06, bow = 0.05, low = 2.56,
    flank = {{0,0}}, nose = {{2.56,-2.6}, {2.64,-2.655}, {2.68,-2.66}, {2.9,-2.56}}, tail = {{0,3.446}},
    roof = {top = 2.9, radius = 0.09, crown = 0},
    beacon = {{0.72,2.7}, {1.26,2.7}, {1.26,2.87}, {0.8,2.87}},
}

-- The beam above the rear doors carries the lamps at the back.
local beam = part {
    width = 1.1, corner = 0.05, heel = 0.12, low = 2.885, flank = {{0,0}}, nose = {{0,3.14}},
    tail = {{2.88,3.47}, {3.06,3.462}}, roof = {top = 3.05, radius = 0.04, crown = 0},
    beacon = {{0.82,2.915}, {1.17,2.915}, {1.17,3.03}, {0.82,3.03}},
}

return {cab = cab, box = box, canopy = canopy, beam = beam}
