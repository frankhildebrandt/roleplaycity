-- Sliding leaves use regular object solids and the engine's replicated open-door set.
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
    box.travel, box.floor = travel, site.world.floor or 0
    doors[#doors + 1] = box
end

-- The closed collision box stays at the threshold. Only the displayed leaf slides.
function Doors.display(world)
    for _, box in ipairs(world.objects.polizeiDoors) do
        local leaf = box.object
        local dx = world.open[box.id] and box.travel or 0
        leaf.x, leaf.z = box.x + leaf.c*dx, box.z - leaf.s*dx
        leaf.cx, leaf.cz = leaf.x, leaf.z
    end
end

return Doors
