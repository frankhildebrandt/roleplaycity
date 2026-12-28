local Sliding = require("games.linden.placements.schiebetueren")
local Doors = {}

-- The flat has its own front door on the east wall, independent of the clubhouse.
Doors.entrances = {
    ganghof_seilerei = {
        x = -.45, z = -.15, w = 1.94, h = 2.474, style = "oak", swing = -1,
        rear = {x = 8.05, z = -3.12, yaw = 90, w = 1.76, h = 2.374, style = "blue", swing = -1},
    },
    ganghof_blechwerk = {x = 1, z = -.15, w = 2.24, h = 2.624, style = "steel", swing = -1},
    ganghof_wohnhaus = {x = .45, z = -.15, w = 1.84, h = 2.404, style = "blue", swing = -1},
}

-- Travel is local +X. Centre each panel and its handles inside the partition cavity.
local function panel(site, floor, x, z, yaw)
    Sliding.place(site, "ganghof_tuer", {x = x, z = z, lift = floor, yaw = yaw}, 1.29)
end

function Doors.seilerei(site, floor)
    panel(site, floor, -3.22, -5.95, 180)
    panel(site, floor, -1, -5.95, 0)
    panel(site, floor, 3.79, -5.95, 180)
    panel(site, floor, 5.83, -5.95, 0)
end

function Doors.blechwerk(site, floor)
    panel(site, floor, -1.52, -3.74, 90)
    panel(site, floor, -4.13, -5.8, 0)
end

function Doors.wohnhaus(site, floor)
    panel(site, floor, -.68, -4.65, 180)
    panel(site, floor, 1.82, -4.65, 0)
end

return Doors
