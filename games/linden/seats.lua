local Seats = {chairOffset = 0.86}
local reach, upright = 1.5, math.cos(math.rad(5))

-- The form names the measures of a seat without a model, see postures/furniture.lua.
function Seats.add(cell, x, z, yaw, form)
    cell.seats[#cell.seats + 1] = {x = cell.x + x, z = cell.z + z, yaw = yaw, form = form}
end

local function occupied(seat, players, body)
    for _, other in pairs(players) do
        if other.state.sitting then
            if body and other.seatObject == seat.object then return true end
            if math.abs(other.x - seat.x) < 0.01 and math.abs(other.z - seat.z) < 0.01 then return true end
        end
    end
    return false
end

local function visible(world, x, z, seat)
    local from = {x = x, y = world:height(x, z) + 1.55, z = z}
    local to = {x = seat.x, y = world:height(seat.x, seat.z) + 1.35, z = seat.z}
    return world:trace(from, to) == 1
end

-- A small tilt and floor tolerance allow resting furniture on paving and rugs.
local function usable(world, body, seat)
    if body.held or body.floor ~= (world.level or 0) then return false end
    if 1 - 2*(body.qx^2 + body.qz^2) < upright then return false end
    return not seat.y or math.abs(seat.y - world:height(seat.x, seat.z)) < 0.10
end

function Seats.nearest(world, player, players)
    local nearest, best = nil, reach^2
    local x, z, dynamic = player.x, player.z, world.dynamic
    local function consider(seat)
        if seat.box and world.open[seat.box.id] then return end
        local distance = (seat.x - x)^2 + (seat.z - z)^2
        if distance >= best then return end
        local body = dynamic and dynamic.list[dynamic.ids[seat.object]]
        if body and not usable(world, body, seat) then return end
        if not occupied(seat, players, body) and visible(world, x, z, seat) then
            nearest, best = seat, distance
        end
    end
    world.grid:visit(x - reach, z - reach, x + reach, z + reach, function(cell)
        for _, seat in ipairs(cell.seats) do
            if not dynamic or not dynamic.hidden[seat.object] then consider(seat) end
        end
    end)
    if dynamic then
        for _, mesh in ipairs(dynamic.moved) do
            if mesh.seat then consider(mesh.seat) end
        end
    end
    return nearest
end

-- Furniture may name its heading after any number of turns. A player's heading stays within half a turn to both sides, as
-- the network and the profile expect it. Headings that already do are not touched.
local function heading(yaw)
    return math.abs(yaw) <= math.pi and yaw or (yaw + math.pi) % (2*math.pi) - math.pi
end

function Seats.sit(player, seat)
    player.standing = {x = player.x, z = player.z, yaw = player.yaw}
    player.state.sitting, player.state.pose, player.seatObject = true, nil, seat.object
    player.x, player.z, player.yaw, player.speed = seat.x, seat.z, heading(seat.yaw), 0
end

local function near(point, x, z, radius)
    return point and (point.x - x)^2 + (point.z - z)^2 < (2*radius)^2
end

-- Reserve other players' return spots even when their seated bodies are elsewhere.
local function vacant(world, player, players, x, z, radius)
    if world:blocked(x, z, radius) then return false end
    local floor = world.level or 0
    if floor == 0 and world.vehicles and world.vehicles:blocked(x, z, radius) then return false end
    local crowd = world.occupants
    if crowd and crowd:occupied(player, x, z, world:height(x, z), radius) then return false end
    for _, other in pairs(players) do
        if other ~= player and (other.state.floor or 0) == floor then
            if near(other.standing, x, z, radius) or (not crowd and near(other, x, z, radius)) then return false end
        end
    end
    return visible(world, x, z, player)
end

-- Try the original approach first, then nearby positions on the same side of any wall.
local function exit(world, player, players, radius)
    local origin = player.standing
    if vacant(world, player, players, origin.x, origin.z, radius) then return origin end
    local heading = math.atan2(origin.x - player.x, origin.z - player.z)
    for i = 0, 15 do
        local angle = heading + (i % 2 == 0 and i/2 or -(i+1)/2)*math.pi/8
        for distance = 2*radius + 0.1, reach, radius do
            local x, z = player.x + math.sin(angle)*distance, player.z + math.cos(angle)*distance
            if vacant(world, player, players, x, z, radius) then return {x = x, z = z, yaw = origin.yaw} end
        end
    end
end

function Seats.stand(player, world, players, radius)
    local spot = player.standing
    if world and spot then spot = exit(world, player, players or {}, radius or 0.32) end
    if not spot then return false end
    player.x, player.z, player.yaw = spot.x, spot.z, spot.yaw
    player.state.sitting, player.state.pose = false, nil
    player.standing, player.seatObject = nil, nil
    return true
end

return Seats
