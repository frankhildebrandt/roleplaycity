local Sliding = require("games.linden.placements.schiebetueren")
local Doors = {entrance = {z = -.15, w = 2.4, h = 2.66, style = "steel", swing = 0}}

-- One symmetric panel slides towards local +X. Its yaw selects the pocket beside each opening.
function Doors.place(site, floor)
    local function panel(x, z, yaw)
        Sliding.place(site, "lichtflut_tuer", {x = x, z = z, lift = floor, yaw = yaw}, 1.42)
    end
    panel(-10, -5.1, 180)
    panel(-5.65, -5.1, 180)
    panel(5.82, -5.1, 0)
    panel(-6.55, -7.65, 180)
    panel(-1.35, -11.2, 90)
    panel(-1.35, -15.55, 90)
    panel(9.6, -7.65, 0)
    panel(1.35, -15.55, 90)
    panel(5.85, -7.65, 0)
    panel(1.35, -8.55, 90)
    panel(1.35, -11.65, 90)
end

return Doors
