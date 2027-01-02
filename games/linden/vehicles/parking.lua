-- Ordered by network ID. Leave the arrival paths and accessible bays clear.
local parking = {
    {x = -10.7, z = 16, yaw = -90, model = 1, name = "Lindenkai"},
    {x = 14, z = 6.7, yaw = 180, model = 2, name = "Buchladen"},
    {x = -12, z = -48.3, yaw = 180, model = 3, name = "Alter Markt"},
    {x = 259, z = 1, yaw = 180, model = 4, name = "Autohaus"},
    {x = -231.875, z = -19.25, yaw = 180, model = 2, name = "Baudi 09", marked = true},
    {x = -254.125, z = -6.75, yaw = 0, model = 1, name = "Baudi 16", marked = true},
    {x = -153, z = -116.75, yaw = 180, model = 4, name = "Klinik"},
    {x = 3133, z = -2108.65, yaw = 180, model = 3, name = "Motel"},
    {x = -3543, z = -706.45, yaw = 180, model = 1, name = "Westhafen"},
    {x = 427.5, z = 3562, yaw = 90, model = 2, name = "Südhafen"},
    {x = 229.75, z = -0.75, yaw = 180, kind = 9},
    {x = 233.55, z = 0.1, yaw = 180, kind = 8},
    {x = 237, z = 2, yaw = 180, kind = 5},
    {x = 240.7, z = 2, yaw = 180, kind = 6},
    {x = 244.3, z = 2, yaw = 180, kind = 7},
    {x = 247.8, z = 2, yaw = 180, kind = 2},
    {x = 254.65, z = 2, yaw = 180, kind = 12},
    {x = 256.5, z = 2, yaw = 180, kind = 13},
    {x = 261.4, z = 2.8, yaw = 180, kind = 14},
    {x = 263.4, z = 3.4, yaw = 180, kind = 15},
    {x = 266.1, z = 2, yaw = 180, kind = 10},
    {x = 269.5, z = 2, yaw = 180, kind = 11},
    {x = 272.9, z = 2, yaw = 180, kind = 3},
    {x = 276.3, z = 2, yaw = 180, kind = 4},
    {x = -139, z = 12067.15, yaw = 90, model = 4, name = "Cinder Works"},
    {x = 955, z = 11788.85, yaw = -90, kind = 3, name = "Ashbank"},
    {x = 1013, z = 12067.15, yaw = 90, kind = 10, name = "Spindle Yard"},
    {x = 379, z = 11596.85, yaw = -90, kind = 4, name = "Mist Wharf"},
}

for _, bus in ipairs(require("games.linden.klint.transit.bus")) do
    parking[#parking+1] = bus
end
-- New bays go to the end, so all others keep their network IDs.
parking[#parking+1] = {x = 279.9, z = 2, yaw = 180, kind = 16}
for _, car in ipairs(require("games.linden.klint.parked")) do parking[#parking+1] = car end
-- The ambulances of both hospitals. Only the clinic drives them.
parking[#parking+1] = {x = 649, z = 11809.45, yaw = -90, kind = 17, station = 2, marked = true, name = "Klint Hospital"}
parking[#parking+1] = {x = -156.5, z = -118.9, yaw = 0, kind = 17, station = 2, name = "Klinik"}
for _, car in ipairs(require("games.linden.klint.motors.tordalk")) do parking[#parking+1] = car end
return parking
