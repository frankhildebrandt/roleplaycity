-- Reserve the blocks below for shops, stations, sliding doors and building entrances.
local Leaf = require("games.linden.doors.leaf")
local Entrances = require("games.linden.placements.haustueren")
local extent = require("games.linden.island.atlas").extent
local first = 12 * (2 * extent + 1)^2
local Doors = {}

function Doors.place(room, x, number)
    local objects = room.world
    local doors = objects.motelDoors
    local leaf = room:place("motel_tuer", {x = x, z = -.044, lift = .01})
    local door = objects:door(leaf, first + #doors + 1, Entrances.reachable)
    door.floor, door.yaw, door.number = objects.floor or 0, leaf.yaw, number
    door.single, door.swing, door.depth, door.leaves = true, -1, door.w, {}
    Leaf.add(door, -1, door)
    doors[#doors+1] = door
end

return Doors
