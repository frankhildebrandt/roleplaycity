-- Sliding leaves use regular object solids and the engine's replicated open-door set.
local Doors = {}

-- Linden reserves three door numbers per map cell. Allocate beyond the last shop.
function Doors.enable(objects, extent)
    objects.polizeiDoors = {first = 3 * (2 * extent + 1)^2}
end

local function collider(objects, leaf)
    local half = objects.size / 2
    for _, box in ipairs(objects.solids:at(leaf.x + half, leaf.z + half)) do
        if box.object == leaf then return box end
    end
    error("Missing cell door collider")
end

-- Static layouts park each leaf beside the doorway.
function Doors.place(site, model, x, z, travel)
    local doors = site.world.polizeiDoors
    local leaf = site:place(model, {x = doors and x or x + travel, z = z})
    if not doors then return end
    local box = collider(site.world, leaf)
    box.travel, box.floor = travel, site.world.floor or 0
    box.id = doors.first + #doors + 1
    doors[#doors + 1] = box
end

-- Keep interactions inside the doorway's own bay, on either side of the leaf.
function Doors.near(world, player)
    if player.state.sitting or not world.objects.polizeiDoors then return end
    for _, box in ipairs(world.objects.polizeiDoors) do
        local x, z = player.x - box.x, player.z - box.z
        local u, v = box.cos*x - box.sin*z, box.sin*x + box.cos*z
        if box.floor == (player.state.floor or 0) and math.abs(u) <= box.w/2 + .18 and math.abs(v) <= 1.22 then
            return box
        end
    end
end

-- Only this game server adds the custom leaves to snapshots. Preserve all shop doors.
function Doors.connect(world)
    local shops = world.openDoorsNear
    function world:openDoorsNear(point, radius, visit)
        shops(self, point, radius, visit)
        for _, box in ipairs(self.objects.polizeiDoors) do
            if self.open[box.id] and (box.x - point.x)^2 + (box.z - point.z)^2 < radius^2 then
                visit(box.id)
            end
        end
    end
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
