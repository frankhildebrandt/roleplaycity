-- Leave the first block of three IDs per cell for shops and the next block for stations.
local extent = require("games.linden.island.atlas").extent
local Leaf = require("games.linden.doors.leaf")
local Motion = require("games.linden.doors.motion")
local first = 2 * (3 * (2 * extent + 1)^2)
local Doors = {}

-- Limit use to the current doorway. A person in the middle of the hall can pass freely.
local function reachable(box, player)
    local x, z = player.x - box.x, player.z - box.z
    return (player.state.floor or 0) == 0 and math.abs(box.cos*x - box.sin*z) <= box.w/2 + 0.18
        and math.abs(box.sin*x + box.cos*z) <= 0.96
end

function Doors.place(site, model, offset, travel)
    local objects = site.world
    objects.slidingDoors = objects.slidingDoors or {}
    local doors = objects.slidingDoors
    local leaf = site:place(model, offset)
    local box = objects:door(leaf, first + #doors + 1, reachable)
    Leaf.slider(box, travel)
    doors[#doors + 1] = box
    return box
end

function Doors.display(world)
    if world.objects then Motion.preview(world, world.objects.slidingDoors) end
end

return Doors
