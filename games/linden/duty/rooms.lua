local targets = require("games.linden.island.atlas").targets
local Site = require("games.linden.klint.kcpd.site")
local shop = require("games.linden.klint.motors.sites")[6]
local Rooms = {}

-- Inner wall faces in metres from the two main thresholds. The door recesses belong to the hall.
local rooms = {
    {origin = targets.stadt.origin, floor = 1, left = -7.76, right = -.79, back = -11.08, front = -6.15,
     x = -4.12, z = -7.52, yaw = 0},
    {origin = targets.krankenhaus.origin, floor = 0, left = 5.84, right = 8.475, back = -1.96, front = -.185,
     x = 6.82, z = -1.16, yaw = -math.pi / 2},
}

-- The office of Tiefgang 12 and the strip in front of it. Its site does not turn.
assert(shop.name == "Tiefgang 12" and shop.turn == 0)
rooms[3] = {origin = shop, floor = 0, left = -5.4, right = 5.4, back = -33.5, front = -24.6, x = 0, z = -26, yaw = 0}

-- Compare absolute coordinates so points on a wall stay outside.
function Rooms.at(player)
    local floor = (player.state or player).floor or 0
    if floor==0 and player.x>112.92 and player.x<119.86 and player.z>13056.2 and player.z<13062.38 then
        return 1
    end
    if floor == 1 and player.x > Site.x - 12.42 and player.x < Site.x - 4.58
        and player.z > Site.z + 18.08 and player.z < Site.z + 24.92 then
        return 1
    end
    for id, room in ipairs(rooms) do
        local origin = room.origin
        if floor == room.floor and player.x > origin.x + room.left and player.x < origin.x + room.right
            and player.z > origin.z + room.back and player.z < origin.z + room.front then
            return id
        end
    end
    return nil
end

-- Return a fresh standing pose in the aisle, facing the lockers with player yaw in radians.
function Rooms.center(id)
    local room = rooms[id]
    if not room then return end
    return {x = room.origin.x + room.x, z = room.origin.z + room.z, yaw = room.yaw, floor = room.floor}
end

return Rooms
