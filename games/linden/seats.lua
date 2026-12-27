local Seats = {chairOffset = 0.86}

function Seats.add(cell, x, z, yaw)
    cell.seats[#cell.seats + 1] = {x = cell.x + x, z = cell.z + z, yaw = yaw}
end

local function occupied(seat, players)
    for _, other in pairs(players) do
        if other.state.sitting and math.abs(other.x - seat.x) < 0.01 and math.abs(other.z - seat.z) < 0.01 then
            return true
        end
    end
    return false
end

function Seats.nearest(world, player, players)
    local cell = world.grid:at(player.x, player.z)
    local nearest, best = nil, 1.5^2
    for _, seat in ipairs(cell.seats) do
        local distance = (seat.x - player.x)^2 + (seat.z - player.z)^2
        if distance < best and not occupied(seat, players) then
            local from = {x = player.x, y = 1.55, z = player.z}
            local to = {x = seat.x, y = 1.35, z = seat.z}
            if world:trace(from, to) == 1 then nearest, best = seat, distance end
        end
    end
    return nearest
end

function Seats.sit(player, seat)
    player.standing = {x = player.x, z = player.z, yaw = player.yaw}
    player.state.sitting = true
    player.x, player.z, player.yaw, player.speed = seat.x, seat.z, seat.yaw, 0
end

function Seats.stand(player)
    local spot = player.standing
    player.x, player.z, player.yaw = spot.x, spot.z, spot.yaw
    player.state.sitting, player.standing = false, nil
end

return Seats
