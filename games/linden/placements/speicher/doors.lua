local Sliding = require("games.linden.placements.schiebetueren")
local Doors = {
    entrance = {w = 2.4, h = 2.70, style = "blue", swing = -1},
}

-- Match the ten pockets in the warehouse partitions. The two end doors retract towards the lounge.
function Doors.place(site, floor)
    local function panel(x, z, yaw)
        Sliding.place(site, "speicher_tuer", {x = x, z = z, lift = floor, yaw = yaw}, 1.27)
    end
    for _, x in ipairs({-10.3, -5.3, 7.12, 10.22}) do panel(x, -5.5) end
    panel(-10.92, -8.2)
    panel(-3.22, -8.2, 180)
    panel(3.22, -8.2)
    panel(9.32, -8.2)
    panel(-1.45, -15.25, 90)
    panel(1.45, -15.25, 90)
end

return Doors
