local Collision = require("engine.world.collision")
local Grid = require("engine.world.grid")
local World = {}
World.__index = World

function World.new(layout)
    return setmetatable({
        grid = Grid.new(layout.size, layout.extent, layout.generate), open = {},
    }, World)
end

function World:blocked(x, z, radius)
    if math.max(math.abs(x), math.abs(z)) + radius > self.grid.edge then return true end
    return self.grid:visit(x - radius, z - radius, x + radius, z + radius, function(cell)
        for _, box in ipairs(cell.solids) do
            if not self.open[box.id] and Collision.overlaps(box, x, z, radius) then return true end
        end
    end)
end

-- Resolve axes separately so a player can slide along a wall or door frame.
function World:move(player, dx, dz, radius)
    local steps = math.max(1, math.ceil(math.max(math.abs(dx), math.abs(dz)) / (radius * 0.5)))
    for _ = 1, steps do
        local x, z = player.x + dx / steps, player.z + dz / steps
        if dx ~= 0 and not self:blocked(x, player.z, radius) then player.x = x end
        if dz ~= 0 and not self:blocked(player.x, z, radius) then player.z = z end
    end
end

function World:trace(from, to, padding)
    padding = padding or 0
    local first = 1
    self.grid:visit(math.min(from.x, to.x) - padding, math.min(from.z, to.z) - padding,
                    math.max(from.x, to.x) + padding, math.max(from.z, to.z) + padding, function(cell)
        for _, box in ipairs(cell.solids) do
            if not self.open[box.id] then first = math.min(first, Collision.trace(box, from, to, padding)) end
        end
    end)
    return first
end

function World:nearDoor(player, radius)
    local result
    self.grid:visit(player.x - radius, player.z - radius, player.x + radius, player.z + radius, function(cell)
        for _, door in ipairs(cell.doors) do
            local distance = math.sqrt((door.x - player.x)^2 + (door.z - player.z)^2)
            if distance <= radius then radius, result = distance, door end
        end
    end)
    return result
end

function World:openDoorsNear(point, radius, visit)
    if not next(self.open) then return end
    self.grid:visit(point.x - radius, point.z - radius, point.x + radius, point.z + radius, function(cell)
        for _, door in ipairs(cell.doors) do
            if self.open[door.id] and (door.x - point.x)^2 + (door.z - point.z)^2 < radius^2 then
                visit(door.id)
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
