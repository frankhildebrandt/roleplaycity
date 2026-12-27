-- Leave the first block of three IDs per cell for shops and the next block for stations.
local extent = require("games.linden.island.atlas").extent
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
    box.travel = travel
    doors[#doors + 1] = box
end

-- Keep collision at the threshold. Only the visible leaf retracts into the wall.
function Doors.display(world)
    local doors = world.objects and world.objects.slidingDoors
    if not doors then return end
    for _, box in ipairs(doors) do
        local leaf = box.object
        local dx = world.open[box.id] and box.travel or 0
        leaf.x, leaf.z = box.x + leaf.c*dx, box.z - leaf.s*dx
        leaf.cx, leaf.cz = leaf.x, leaf.z
    end
end

return Doors
