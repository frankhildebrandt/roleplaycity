local Game = require("games.linden")
local radius = Game.radius

-- Flood from the entrance through open doors. A free spot alone can be on the wrong side of a wall.
local function reachable(world, site)
    local left, top = site.x-site.rx, site.z-site.rz
    local width, depth = 8*site.rx, 8*site.rz
    local stride = width+1
    local seen, queue, head = {}, {}, 1
    local function visit(i, j)
        if i < 0 or i > width or j < 0 or j > depth then return end
        local key = i + stride*j
        if seen[key] ~= nil then return end
        local free = not world:blocked(left+i/4, top+j/4, radius)
        seen[key] = free
        if free then queue[#queue+1] = key end
    end
    visit(4*(site.target.x-left), 4*(site.target.z-top))
    while head <= #queue do
        local key = queue[head]
        local i, j = key%stride, math.floor(key/stride)
        visit(i+1, j)
        visit(i-1, j)
        visit(i, j+1)
        visit(i, j-1)
        head = head+1
    end
    return function(seat, player)
        local a, b = math.floor((seat.x-left)*4), math.floor((seat.z-top)*4)
        for i = a-5, a+6 do
            for j = b-5, b+6 do
                if seen[i + stride*j] then
                    player.x, player.z = left+i/4, top+j/4
                    local verb, item = Game.interaction(world, player, {player})
                    if verb == "sit" and item == seat then return true end
                end
            end
        end
    end
end

-- Reserve both the occupied seat and the walkable standing spot until the guest gets up.
return function(world, site, player)
    local approach, guest = reachable(world, site), Game.spawn(2, "Emil")
    local count = 0
    world.grid:visit(site.x-site.rx, site.z-site.rz, site.x+site.rx, site.z+site.rz, function(cell)
        for _, seat in ipairs(cell.seats) do
            if math.abs(seat.x-site.x) <= site.rx and math.abs(seat.z-site.z) <= site.rz then
                assert(approach(seat, player), ("No seat access at %.2f, %.2f"):format(seat.x, seat.z))
                guest.x, guest.z = player.x, player.z
                assert(Game.action(world, player, {player}, "use") and player.state.sitting)
                assert(player.seatObject == seat.object and player.x == seat.x and player.z == seat.z)
                assert(select(2, Game.interaction(world, guest, {player, guest})) ~= seat)
                assert(Game.action(world, player, {player}, "use") and not player.state.sitting)
                assert(player.x == guest.x and player.z == guest.z and not world:blocked(player.x, player.z, radius))
                count = count+1
            end
        end
    end)
    return count
end
