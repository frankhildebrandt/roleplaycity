local Sliding = require("games.linden.placements.schiebetueren")
local flats = require("games.linden.housing.moewenhof")
local Doors = {entrance = {z = -.15, w = 2.2, h = 2.5, style = "blue", swing = -1}}

-- Local +X is the pocket. Each bathroom and bedroom retracts away from the hall.
function Doors.place(site, floor)
    local function panel(x, z, yaw)
        return Sliding.place(site, "moewenhof_tuer", {x = x, z = z, lift = floor, yaw = yaw}, 1.26)
    end
    for _, side in ipairs({-1, 1}) do
        for _, flat in ipairs(flats) do
            local door = flat.door
            if door.x*side > 0 then panel(door.x, door.z, door.yaw).home = flat.id end
        end
        local yaw = side < 0 and 180 or 0
        for _, flat in ipairs(flats) do
            if flat.door.x*side > 0 then
                panel(flat.bath, flat.split, yaw)
                panel(flat.bedroom, flat.split, yaw)
            end
        end
    end
end

return Doors
