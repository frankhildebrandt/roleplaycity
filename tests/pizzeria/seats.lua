local Game = require("games.linden")
local Levels = require("games.linden.levels")

-- Enter from the doors, flood the actual collision map, and try every distinct E interaction.
return function(world, point, floor)
    local view = Levels.view(world, floor)
    local player, guest = Game.spawn(1, "Mira"), Game.spawn(2, "Emil")
    player.state.floor, guest.state.floor = floor, floor
    local stride, free, seats = 180, {}, {}
    for j = 2, 150 do
        for i = -86, 86 do
            local p = point(i/10, j/10)
            local flight = i > -60 and i < -40 and j >= 80 and j < 125
            local inside = floor == 0 or Levels.supports(world.objects, floor, p.x, p.z)
            if inside and not flight and not view:blocked(p.x, p.z, Game.radius) then
                free[j*stride+i] = p
            end
        end
    end

    local function try(p)
        player.x, player.z = p.x, p.z
        local verb, seat = Game.interaction(world, player, {player})
        if verb ~= "sit" or seats[seat] then return false end
        seats[seat] = true
        assert(Game.action(world, player, {player}, "use"))
        assert(player.seatObject == seat.object and math.cos(player.yaw-seat.object.yaw) < -.999)
        if floor == 1 then
            local restored = Game.spawn(3, "Jule")
            assert(Game.profile.restore(world, restored, {}, Game.profile.encode(player), Game.radius))
            assert(restored.state.floor == 1 and restored.seatObject == seat.object)
        end
        guest.x, guest.z = p.x, p.z
        assert(select(2, Game.interaction(world, guest, {player, guest})) ~= seat)
        assert(Game.action(world, player, {player}, "use") and not player.state.sitting)
        assert(player.x == p.x and player.z == p.z and player.state.floor == floor)
        return true
    end

    local function fill(x, depth, expected)
        local seed = x*10 + depth*10*stride
        assert(free[seed], "Blocked threshold or leaking partition")
        local count, head, queue = 0, 1, {}
        local function visit(index)
            local p = free[index]
            if not p then return end
            queue[#queue+1], free[index] = index, nil
            if try(p) then count = count+1 end
        end
        visit(seed)
        while head <= #queue do
            local index = queue[head]
            visit(index-1)
            visit(index+1)
            visit(index-stride)
            visit(index+stride)
            head = head+1
        end
        assert(count == expected, ("At %.1f / %.1f reached %d of %d seats"):format(x, depth, count, expected))
    end

    if floor == 0 then
        fill(0, 1, 20)
        fill(-8, 8, 1)
        fill(-3, 8, 0)
        fill(-2.8, 12.6, 0)
        fill(3.4, 12.6, 2)
        fill(5.8, 12.6, 1)
    else
        fill(-5, 13.1, 4)
    end
    local _, pocket = next(free)
    if pocket then error(("Isolated floor area at %.1f / %.1f"):format(pocket.x, pocket.z)) end
end
