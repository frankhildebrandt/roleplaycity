local Collision = require("engine.world.collision")
local Acoustics = {}
local max, min, abs, sqrt = math.max, math.min, math.abs, math.sqrt

-- Losses count as extra metres of distance. Doors and walls stop a whisper. A normal voice gets through a thin
-- partition from close by, and a metre of masonry needs shouting.
Acoustics.door = 4.5
function Acoustics.wall(thickness)
    return 5 + 8 * max(0, thickness - 0.1)
end

-- 0 is clear, 1 is dull. A detour around a corner keeps most of the voice.
local function tone(loss, detour)
    if loss > 0 then return min(1, 0.4 + loss / 15) end
    return min(0.35, 0.08 * detour)
end

local function length(a, b)
    return sqrt((a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2)
end

local function around(box, p)
    return Collision.overlaps(box, p.x, p.z, 0.01)
end

-- Shelves, counters, posts and lamps stand in the room. Only something wide and taller than both heads encloses it.
local function gather(world, from, to)
    local head, foot, list = max(from.y, to.y) + 0.25, min(from.y, to.y), {}
    local left, back = min(from.x, to.x) - 3, min(from.z, to.z) - 3
    local right, front = max(from.x, to.x) + 3, max(from.z, to.z) + 3
    world:solids(left, back, right, front, function(box)
        local y, reach = box.y or 0, box.w + box.d
        if y + box.h < head or y > foot or box.x + reach < left or box.x - reach > right
            or box.z + reach < back or box.z - reach > front then return end
        if box.id and world.open[box.id] or (box.brittle or not box.id) and max(box.w, box.d) < 0.9 then return end
        if not around(box, from) and not around(box, to) then list[#list + 1] = box end
    end)
    return list
end

-- The two leaves of a door count once. So do the lining and the shell of one wall, where the thicker layer decides.
local function obstruct(boxes, from, to, skip, hits)
    local doors, walls, last, layers = 0, 0, nil, nil
    local span = length(from, to)
    for _, box in ipairs(boxes) do
        local at = not (skip and box.id == skip) and Collision.trace(box, from, to, 0) or 1
        if at < 1 then
            if hits then hits[#hits + 1] = box end
            if box.id and not box.brittle then
                if box.id ~= last then doors, last = doors + Acoustics.door, box.id end
            else
                local loss, near = Acoustics.wall(min(box.w, box.d)), nil
                layers = layers or {}
                for _, layer in ipairs(layers) do
                    if abs(layer.at - at) * span < 0.35 then near = layer end
                end
                if not near then
                    near = {at = at, loss = 0}
                    layers[#layers + 1] = near
                end
                walls = walls + max(0, loss - near.loss)
                near.loss = max(near.loss, loss)
            end
        end
    end
    return doors + walls
end

-- Compare the straight line with the doors nearby and the free ends of the walls in between.
-- Returns the additional metres and how dull the voice arrives. Nobody hears anything beyond the limit.
function Acoustics.path(world, from, to, floor, limit)
    local direct = length(from, to)
    local boxes = gather(world, from, to)
    local hits = {}
    local loss = obstruct(boxes, from, to, nil, hits)
    if loss == 0 then return 0, 0 end
    local best, muffle = min(limit or math.huge, direct + loss), tone(loss, 0)
    local y = (from.y + to.y) / 2
    -- Most doors of a large house are too far away. Discard them before building a route.
    local function near(x, z, extra)
        return sqrt((from.x - x)^2 + (from.z - z)^2) + sqrt((to.x - x)^2 + (to.z - z)^2) + extra < best
    end
    local function try(points, skip, extra)
        local path = extra
        for i = 2, #points do path = path + length(points[i-1], points[i]) end
        if path >= best then return end
        local detour, blocked = path - extra - direct, extra
        for i = 2, #points do blocked = blocked + obstruct(boxes, points[i-1], points[i], skip) end
        path = direct + detour + blocked
        if path < best then best, muffle = path, tone(blocked, detour) end
    end
    world.grid:visit(min(from.x, to.x) - 3, min(from.z, to.z) - 3, max(from.x, to.x) + 3, max(from.z, to.z) + 3,
                     function(cell)
        for _, door in ipairs(cell.doors) do
            local shut = world.open[door.id] and 0 or Acoustics.door
            if (door.floor or 0) == floor and near(door.x, door.z, shut) then
                local sin, cos = door.sin or 0, door.cos or 1
                local side = sin * (from.x - door.x) + cos * (from.z - door.z) < 0 and -1 or 1
                local reach = side * ((door.d or 0.14) / 2 + 0.3)
                try({from, {x = door.x + sin*reach, y = y, z = door.z + cos*reach},
                     {x = door.x - sin*reach, y = y, z = door.z - cos*reach}, to},
                    door.id, shut)
            end
        end
    end)
    for i = 1, min(4, #hits) do
        local box = hits[i]
        local c, s = box.cos or 1, box.sin or 0
        local function corner(u, v) return {x = box.x + c*u + s*v, y = y, z = box.z - s*u + c*v} end
        local wide = box.w >= box.d
        local half, depth = (wide and box.w or box.d) / 2 + 0.3, (wide and box.d or box.w) / 2 + 0.05
        local dx, dz = from.x - box.x, from.z - box.z
        local across = wide and s*dx + c*dz or c*dx - s*dz
        if across < 0 then depth = -depth end
        for side = -1, 1, 2 do
            if wide then try({from, corner(side*half, depth), corner(side*half, -depth), to}, nil, 0)
            else try({from, corner(depth, side*half), corner(-depth, side*half), to}, nil, 0) end
        end
    end
    return best - direct, muffle
end

return Acoustics
