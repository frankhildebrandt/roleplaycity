-- Sliding leaves use regular object solids and the engine's replicated open-door set.
local Leaf = require("games.linden.doors.leaf")
local Motion = require("games.linden.doors.motion")
local Doors = {}

-- Linden reserves three door numbers per map cell. Allocate beyond the last shop.
function Doors.enable(objects, extent)
    objects.polizeiDoors = {first = 3 * (2 * extent + 1)^2}
end

-- Keep interactions inside the doorway's own bay, on either side of the leaf.
local function reachable(box, player)
    local x, z = player.x - box.x, player.z - box.z
    local u, v = box.cos*x - box.sin*z, box.sin*x + box.cos*z
    return box.floor == (player.state.floor or 0) and math.abs(u) <= box.w/2 + 0.18 and math.abs(v) <= 1.22
end

-- Static layouts park each leaf beside the doorway.
function Doors.place(site, model, x, z, travel)
    local doors = site.world.polizeiDoors
    local leaf = site:place(model, {x = doors and x or x + travel, z = z})
    if not doors then return end
    local box = site.world:door(leaf, doors.first + #doors + 1, reachable)
    box.floor = site.world.floor or 0
    Leaf.slider(box, travel)
    doors[#doors + 1] = box
end

-- Standalone station previews have no simulation clock.
function Doors.display(world)
    Motion.preview(world, world.objects.polizeiDoors)
end

return Doors
