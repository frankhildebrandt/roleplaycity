local Sliding = require("games.linden.placements.schiebetueren")
local Doors = {entrance = {z = -.15, w = 2.2, h = 2.5, style = "blue", swing = -1}}

-- Local +X is the pocket. Each bathroom and bedroom retracts away from the hall.
function Doors.place(site, floor)
    local function panel(x, z, yaw)
        Sliding.place(site, "moewenhof_tuer", {x = x, z = z, lift = floor, yaw = yaw}, 1.26)
    end
    for _, side in ipairs({-1, 1}) do
        for _, z in ipairs({-3.05, -17.55}) do panel(side*2.05, z, 90) end
        for _, z in ipairs({-4.64, -19.65}) do
            local yaw = side < 0 and 180 or 0
            panel(side*3.18, z, yaw)
            panel(side*6.66, z, yaw)
        end
    end
end

return Doors
