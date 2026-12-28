local Sliding = require("games.linden.placements.schiebetueren")
local Doors = {}

-- The brass porthole door opens inwards. Garden leaves swing out onto the clear deck.
local function house(entry, garden, depth, pair)
    return {
        x = entry, z = -.13, w = 1.56, h = 2.34, swing = -1, single = true, model = pair and "lotsen_portal" or "lotsen_haustuer",
        rear = {x = garden, z = .13-depth, yaw = 180, swing = 1, single = not pair,
                style = pair and "steel" or "oak", w = pair and 2.08 or 1.30, h = pair and 2.45 or 2.34},
    }
end

Doors.entrances = {
    lotsen_kutter = house(2.12, .59, 10.6),
    lotsen_boje = house(0, -.60, 11.6),
    lotsen_brise = house(-2.45, 1.74, 13.2),
    lotsen_fjord = house(4.5, 2.45, 14.6, true),
    lotsen_sund = house(-4.5, 2, 15.6, true),
}

local panels = {
    lotsen_kutter = {{-.23, -7.46, 90}, {1.41, -7.46, 90}},
    lotsen_boje = {{-1.52, -7.94, 90}, {1.35, -6.65, 0}},
    lotsen_brise = {{1.49, -3.1, -90}, {-1, -8.12, 180}},
    lotsen_fjord = {{-3.5, -8.8, 180}, {-.04, -8.8, 180}, {4.76, -8.8, 0}},
    lotsen_sund = {{-3.17, -3.66, -90}, {1.68, -6.05, 0}, {-2.28, -11.66, 90}},
}

-- Park the entrance GLB in its open pose for haustueren.register to bind to this jamb.
function Doors.place(site, id, floor)
    local door = Doors.entrances[id]
    site:place(door.model, {x = door.x-door.w/2, z = door.z-door.w/2, yaw = 90, lift = floor+.006})
    for _, panel in ipairs(panels[id]) do
        Sliding.place(site, "lotsen_schiebetuer", {
            x = panel[1], z = panel[2], yaw = panel[3], lift = floor,
        }, 1.24)
    end
end

return Doors
