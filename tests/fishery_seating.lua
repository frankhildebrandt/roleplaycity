local Game = require("games.linden")
local expected = {losflut = 24, westwacht = 4, kielrauch = 4, nullwelle = 5, kielbruch = 3}

-- Only try seats a player can approach from the door. A wall also has to block the use prompt.
return function(world, target, point)
    local player, guest = Game.spawn(1, "Nele"), Game.spawn(2, "Sven")
    local players = {player}
    local seen, tested, queue = {}, {}, {}
    local count, stride, head = 0, 100, 1
    local function visit(i, j)
        if math.abs(i) > 36 or j > 6 or j < -48 then return end
        local key = i+stride*j
        if seen[key] then return end
        seen[key] = true
        local x, z = point(i/4, j/4)
        if world:blocked(x, z, Game.radius) then return end
        queue[#queue+1] = {i, j}
        player.x, player.z = x, z
        local verb, seat = Game.interaction(world, player, players)
        if verb ~= "sit" or tested[seat] then return end
        tested[seat], count = true, count+1
        assert(Game.action(world, player, players, "use") and player.state.sitting)
        assert(seat.object.fixed and player.seatObject == seat.object and player.x == seat.x and player.z == seat.z)
        assert(math.cos(player.yaw-seat.object.yaw) < -.999 and Game.location(world, player) == target.name)
        assert(math.abs(world:height(seat.x, seat.z)-seat.object.y) < .04, "Seat above ground")
        guest.x, guest.z = x, z
        assert(select(2, Game.interaction(world, guest, {player, guest})) ~= seat)
        assert(Game.action(world, player, players, "use") and not player.state.sitting)
        assert(player.x == x and player.z == z)
    end
    visit(0, 4)
    while head <= #queue do
        local i, j = unpack(queue[head])
        visit(i+1, j)
        visit(i-1, j)
        visit(i, j+1)
        visit(i, j-1)
        head = head+1
    end
    assert(count == expected[target.id], ("%s has %d accessible seats"):format(target.name, count))
    return count
end
