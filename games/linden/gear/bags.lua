-- Measures of the bags in metres. A model stands on its own floor and shows its front towards +Z.
--
-- "handle" is the middle of the grip, "deep" the thickness beside the leg and "fall" the distance from the grip to the
-- centre of mass. "loose" is the share of the swing along the way that the handle allows in a fist. "stand" and "lie"
-- are the two ways a bag rests on the ground: half the width and depth of the area it covers there, the point of its
-- model that touches the ground in the middle, and the pitch and roll of the model. "slack" names loose straps that
-- only show while nobody wears the bag.
local quarter = math.pi / 2

local function object(name)
    return "assets/objects/" .. name .. "/model.glb"
end

return {
    pack = {
        model = object("tasche_rucksack"), slack = object("tasche_rucksack_riemen"),
        stand = {0.11, 0.06, pin = {0, 0, 0.075}, pitch = 0, roll = 0},
        lie = {0.11, 0.17, pin = {0, 0.22, 0.20}, pitch = quarter, roll = 0},
        handle = {0, 0.486, 0.012}, deep = 0.20, fall = 0.28, loose = 0.7,
    },
    suitcase = {
        model = object("motel_koffer"), scale = 0.85,
        stand = {0.30, 0.08, pin = {0, 0.12, -0.238}, pitch = -quarter, roll = 0},
        lie = {0.30, 0.19, pin = {0, 0, 0}, pitch = 0, roll = 0},
        handle = {0, 0.120, 0.311}, deep = 0.23, fall = 0.30, loose = 0.3,
    },
    briefcase = {
        model = object("tasche_aktentasche"),
        stand = {0.18, 0.04, pin = {0, 0, 0}, pitch = 0, roll = 0},
        lie = {0.18, 0.13, pin = {0, 0.15, -0.046}, pitch = -quarter, roll = 0},
        handle = {0, 0.342, 0}, deep = 0.12, fall = 0.19, loose = 0.3,
    },
    sports = {
        model = object("tasche_sporttasche"),
        stand = {0.22, 0.07, pin = {0, 0, 0}, pitch = 0, roll = 0},
        handle = {0, 0.398, 0}, deep = 0.27, fall = 0.27, loose = 0.6,
    },
    shopping = {
        model = object("tasche_einkauf"),
        stand = {0.15, 0.07, pin = {0, 0, 0}, pitch = 0, roll = 0},
        lie = {0.15, 0.17, pin = {0, 0.18, -0.074}, pitch = -quarter, roll = 0},
        handle = {0, 0.470, 0}, deep = 0.15, fall = 0.32, loose = 0.9, light = true,
    },
    holster = {
        model = object("tasche_holster"), slack = object("tasche_holster_guertel"),
        stand = {0.08, 0.08, pin = {0.027, -0.08, -0.05}, pitch = 0, roll = -quarter},
        handle = {0, 0, 0}, deep = 0.05, fall = 0.10, loose = 1,
    },
    food = {
        model = object("tasche_imbiss"),
        stand = {0.09, 0.05, pin = {0, 0, 0}, pitch = 0, roll = 0},
        lie = {0.09, 0.11, pin = {0, 0.12, -0.056}, pitch = -quarter, roll = 0},
        handle = {0, 0.283, 0}, deep = 0.12, fall = 0.18, loose = 0.45, light = true,
    },
    parcel = {
        model = object("tasche_paket"),
        stand = {0.15, 0.10, pin = {0, 0, 0}, pitch = 0, roll = 0},
        handle = {0, 0.28, 0}, deep = 0.20, fall = 0.17, loose = 0.4,
    },
}
