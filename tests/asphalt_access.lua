local Game = require("games.linden")
local Plan = require("games.linden.places.asphalt.plan")
local expected = {gleishaken = 9, betonbucht = 24, tiefgang = 4, spruehwerft = 7, reststrom = 11}

-- Walk the connected floor from the road, checking seats from real, unobstructed return positions.
return function(world, site, player)
    local id = site.target.id
    local other = Game.spawn(2, "Emil")
    local players = {player}
    local function door(x, d, verb)
        player.x, player.z = Plan.point(site, x, d)
        assert(Game.interaction(world, player, players) == verb and Game.action(world, player, players, "use"))
        Game.updateDoors(world, players, .5, Game.radius)
    end
    if id == "reststrom" then
        Game.updateDoors(world, players, 3, Game.radius)
        door(0, -.86, "open")
        door(4.95, 12.06, "open")
    end

    local step = 10
    local stride, free, queue, seen = site.w*step+3, {}, {}, {}
    local count = 0
    for j = -step, site.d*step do
        for i = -site.w*step/2, site.w*step/2 do
            local x, z = Plan.point(site, i/step, j/step)
            if not world:blocked(x, z, Game.radius) then
                local index, y = j*stride+i, world:height(x, z)
                local left, before = free[index-1], free[index-stride]
                assert((not left or math.abs(y-left.y) < .24) and (not before or math.abs(y-before.y) < .24),
                    ("%s drop at %.3f, %.3f"):format(id, i/step, j/step))
                free[index] = {x = x, z = z, y = y}
            end
        end
    end

    local function visit(index)
        local p = free[index]
        if not p then return end
        queue[#queue+1], free[index] = index, nil
        player.x, player.z = p.x, p.z
        local verb, seat = Game.interaction(world, player, players)
        if verb ~= "sit" or seen[seat] then return end
        seen[seat], count = true, count+1
        assert(Game.action(world, player, players, "use"))
        assert(player.seatObject == seat.object and math.cos(player.yaw-seat.object.yaw) < -.999)
        other.x, other.z = p.x, p.z
        assert(select(2, Game.interaction(world, other, {player, other})) ~= seat)
        assert(Game.action(world, player, players, "use"))
        assert(not player.state.sitting and player.x == p.x and player.z == p.z)
    end
    visit(-stride*step)
    local head = 1
    while head <= #queue do
        local i = queue[head]
        visit(i+1)
        visit(i-1)
        visit(i+stride)
        visit(i-stride)
        head = head+1
    end
    local _, pocket = next(free)
    if pocket then error(("%s isolated floor at %.3f, %.3f"):format(id, pocket.x, pocket.z)) end
    assert(count == expected[id], ("%s reached %d seats, expected %d"):format(id, count, expected[id]))
    print(("%-13s %5d reachable floor samples, %2d seats"):format(id, #queue, count))
    if id == "reststrom" then
        door(4.95, 13.54, "close")
        Game.updateDoors(world, players, 3, Game.radius)
    end
end
