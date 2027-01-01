local Furniture = require("games.linden.postures.furniture")
local Support = {}
local abs, cos, sin, min, max = math.abs, math.cos, math.sin, math.min, math.max
-- An unknown seat carries a person and offers nothing else. The studio has an open sofa without walls.
local plain, studio = {front = 0.21, back = 0.21, half = 0.24}, {front = 0.39, back = 0.29, top = 0.92, half = 1}
local toe = 0.13

-- Find the record of the seat a person sits on, also on furniture somebody has moved.
local function locate(world, x, z)
    local found
    local function matches(seat)
        if abs(seat.x - x) < 0.01 and abs(seat.z - z) < 0.01 then found = seat end
        return found ~= nil
    end
    for _, mesh in ipairs(world.dynamic and world.dynamic.moved or {}) do
        if mesh.seat and matches(mesh.seat) then return found end
    end
    world.grid:visit(x - 0.01, z - 0.01, x + 0.01, z + 0.01, function(cell)
        for _, seat in ipairs(cell.seats) do
            if matches(seat) then return true end
        end
    end)
    return found
end

-- Room on the left and right of a person up to the ends of the furniture. Only its frame and the two headings matter,
-- so the size of a moved piece needs no world position.
local function sides(seat, size)
    if size.half then return size.half, size.half end
    local item, bounds = seat.object, seat.object.shape.bounds
    local turn, scale = seat.yaw - item.yaw, item.scale
    local rx, rz = cos(turn), -sin(turn)
    local best, left, right = math.huge, 0, 0
    for _, place in ipairs(item.shape.seats) do
        local x, z = item.x + item.c * (place.x or 0) + item.s * (place.z or 0),
                     item.z - item.s * (place.x or 0) + item.c * (place.z or 0)
        local distance = abs(x - seat.x) + abs(z - seat.z)
        if distance < best then
            local middle = (bounds.x - (place.x or 0)) * rx + (bounds.z - (place.z or 0)) * rz
            local half = (abs(rx) * bounds.w + abs(rz) * bounds.d) / 2
            best, left, right = distance, (half - middle) * scale, (half + middle) * scale
        end
    end
    return left, right
end

local function clear(world, x, z, yaw, reach)
    return not world or not world:blocked(x - sin(yaw) * reach, z - cos(yaw) * reach, toe)
end

-- Describe a seat and the floor in front of it. Look at the feet of a bent leg first, then at those of a stretched one.
function Support.seat(world, x, z, yaw)
    local seat = world and locate(world, x, z)
    local size = not world and studio or seat and Furniture[seat.object and seat.object.shape.id or seat.form] or plain
    local left, right = size.half or plain.half, size.half or plain.half
    if seat and seat.object and not size.half then left, right = sides(seat, size) end
    local inner = min(left, right, size.side or left)
    local front = clear(world, x, z, yaw, max(0.62, size.front + 0.2))
    return {
        kind = "seat", size = size, left = left, right = right, has = {
            back = size.top ~= nil, front = front, far = front and clear(world, x, z, yaw, 0.92),
            deep = size.front + size.back >= 0.48, long = size.front + size.back >= 0.58, wide = inner >= 0.38,
            rail = size.top ~= nil and size.top > 0.72 and size.top < 1.02 and max(left, right) >= 0.5,
        },
    }
end

function Support.bed(bed)
    local surface = bed.surface
    return {kind = "bed", bed = bed, has = {
        flat = surface.back < 0.2, broad = bed.halfWidth >= 0.5, board = surface.rest ~= nil,
    }}
end

return Support
