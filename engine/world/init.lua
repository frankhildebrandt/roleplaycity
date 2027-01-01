local Collision = require("engine.world.collision")
local Grid = require("engine.world.grid")
local World = {}
World.__index = World
-- Metres of stair above a line before it passes below, and how thick the surface of the storey above counts.
local cover, slab = 0.5, 0.2

function World.new(layout)
    return setmetatable({
        grid = Grid.new(layout.size, layout.extent, layout.generate), open = {}, terrain = layout.terrain,
        objects = layout.objects, above = layout.above, clearance = layout.clearance or 2,
    }, World)
end

function World:height(x, z)
    return self.terrain and self.terrain.height(x, z) or 0
end

-- A moving leaf keeps its own collider even when its doorway is open.
local function collider(world, box)
    if world.labor and world.labor.hidden[box.object] then return end
    if world.dynamic and world.dynamic.hidden[box.object] then return end
    if world.fallen and world.fallen[box.id] then return end
    return (world.poses and world.poses[box]) or (not world.open[box.id] and box)
end

-- Query the static grid and the local moving-object overlay through one visitor.
function World:solids(left, back, right, front, visit)
    local hit = self.grid:visit(left, back, right, front, function(cell)
        for _, solid in ipairs(cell.solids) do
            local box = collider(self, solid)
            if box and visit(box) then return true end
        end
    end)
    if hit then return true end
    if self.labor and self.labor:visit(left, back, right, front, visit) then return true end
    if self.dynamic and self.dynamic:visit(left, back, right, front, visit) then return true end
    return false
end

-- A player in the air passes over what lies below the feet, "raised", and under what hangs above the head, "crown".
function World:blocked(x, z, radius, player)
    if math.max(math.abs(x), math.abs(z)) + radius > self.grid.edge then return true end
    if self.terrain and self.terrain.blocked(x, z, radius) then return true end
    local floor
    return self:solids(x - radius, z - radius, x + radius, z + radius, function(box)
        if not Collision.overlaps(box, x, z, radius) then return end
        if not box.volume then return true end
        floor = floor or self:height(x, z)
        local feet, head = floor, floor + self.clearance
        if player and player.raised then feet, head = math.max(feet, player.raised), math.max(head, player.crown) end
        if box.y >= head or box.y + box.h <= feet + (box.step or 0.04) then return end
        if player and self.props and self.props:contact(player, box, x, z) then return end
        return true
    end)
end

local function clear(world, player, x, z, radius)
    if player.state and world.occupants and world.occupants:blocked(player, x, z) then return false end
    if not world.level and world.vehicles and world.vehicles:blocked(x, z, radius) then return false end
    if world.props and player.state and player.state.carry and not world.props:canMove(player, x, z) then return false end
    return not world:blocked(x, z, radius, player)
end

-- Resolve axes separately so a player can slide along a wall or door frame.
function World:move(player, dx, dz, radius)
    local steps = math.max(1, math.ceil(math.max(math.abs(dx), math.abs(dz)) / (radius * 0.5)))
    for _ = 1, steps do
        local x, z = player.x + dx / steps, player.z + dz / steps
        if dx ~= 0 and clear(self, player, x, player.z, radius) then player.x = x end
        if dz ~= 0 and clear(self, player, player.x, z, radius) then player.z = z end
    end
end

-- Whether a point of a line lies in the ground or in the floor of the storey above, which only exists in its own view.
-- Upper storeys have no solid ground: a surface far above the line belongs to the next flight of stairs and leaves room
-- to pass below.
local function buried(world, x, y, z, padding)
    local surface = world:height(x, z)
    if world.terrain.bed then surface = world.terrain.bed(x, z, surface) end
    if y < surface + padding and not (world.level and surface - y > cover) then return true end
    local above = world.above and world.above((world.level or 0) + 1, x, z)
    return above ~= nil and math.abs(y - above + slab / 2) < slab / 2 + padding
end

-- Follow a line in steps of half a metre and narrow down the place where it runs into a surface.
local function submerge(world, from, to, padding, first)
    local dx, dy, dz = to.x - from.x, to.y - from.y, to.z - from.z
    local function hit(t) return buried(world, from.x + t * dx, from.y + t * dy, from.z + t * dz, padding) end
    local steps = math.ceil(math.sqrt(dx*dx + dy*dy + dz*dz) * 2)
    for i = 1, math.floor(steps * first) do
        if hit(i / steps) then
            local low, high = (i - 1) / steps, i / steps
            for _ = 1, 6 do
                local middle = (low + high) / 2
                if hit(middle) then high = middle else low = middle end
            end
            return low
        end
    end
    return first
end

-- Return the free share of a line between two points.
function World:trace(from, to, padding, ignore)
    padding = padding or 0
    local first = 1
    self:solids(math.min(from.x, to.x) - padding, math.min(from.z, to.z) - padding,
                    math.max(from.x, to.x) + padding, math.max(from.z, to.z) + padding, function(box)
        if not ignore or ignore[box.object] ~= true then
            first = math.min(first, Collision.trace(box, from, to, padding))
        end
    end)
    return self.terrain and submerge(self, from, to, padding, first) or first
end

function World:nearDoor(player, radius)
    local result
    self.grid:visit(player.x - radius, player.z - radius, player.x + radius, player.z + radius, function(cell)
        for _, door in ipairs(cell.doors) do
            local distance = math.sqrt((door.x - player.x)^2 + (door.z - player.z)^2)
            if distance <= radius and (not door.reachable or door:reachable(player)) then
                radius, result = distance, door
            end
        end
    end)
    return result
end

local function switched(world, list, point, radius, visit)
    for _, item in ipairs(list or {}) do
        if world.open[item.id] and (item.x - point.x)^2 + (item.z - point.z)^2 < radius^2 then visit(item.id) end
    end
end

-- A door may carry a lock and a switch in its room as further replicated bits. Fallen street furniture and the
-- switches of a cell, such as those of machines, are one more each.
-- The base grid lacks the doors of upper storeys in houses, so the game lists the active ones.
function World:openDoorsNear(point, radius, visit)
    if not next(self.open) then return end
    for _, door in pairs(self.active or {}) do
        if door.floor > 0 and (door.x - point.x)^2 + (door.z - point.z)^2 < radius^2 then
            if self.open[door.id] then visit(door.id) end
            if self.open[door.lockId] then visit(door.lockId) end
        end
    end
    self.grid:visit(point.x - radius, point.z - radius, point.x + radius, point.z + radius, function(cell)
        switched(self, cell.brittle, point, radius, visit)
        switched(self, cell.switches, point, radius, visit)
        for _, door in ipairs(cell.doors) do
            if (self.open[door.id] or self.open[door.lockId] or self.open[door.switchId] or self.open[door.alarmId])
                and (door.x - point.x)^2 + (door.z - point.z)^2 < radius^2 then
                if self.open[door.id] then visit(door.id) end
                if self.open[door.lockId] then visit(door.lockId) end
                if self.open[door.switchId] then visit(door.switchId) end
                if self.open[door.alarmId] then visit(door.alarmId) end
            end
        end
    end)
end

function World:toggle(door, players, radius)
    if self.open[door.id] then
        for _, player in pairs(players) do
            if Collision.overlaps(door, player.x, player.z, radius) then return false end
        end
        self.open[door.id] = nil
    else
        self.open[door.id] = true
    end
    return true
end

return World
