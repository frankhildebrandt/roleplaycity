local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local arrival = require("games.linden.island.arrival")
local Visit = {}

-- Use the travel action when the atlas contains the pack. Also run the pack in isolation.
function Visit.arrive(world, site, players, id)
    local player = Game.spawn(id, "Gast " .. id)
    local target = site.target
    if Atlas.targets[target.id] then
        assert(Game.action(world, player, players, "travel:" .. target.id))
    else
        player.x, player.z = arrival(world, target, player, players, Game.radius)
        player.yaw = -target.yaw
    end
    assert(player.x and not world:blocked(player.x, player.z, Game.radius))
    assert(world:height(player.x, player.z) > Game.layout.terrain.sea)
    assert(Game.location(world, player) == target.name and player.yaw == -target.yaw)
    players[id] = player
    return player
end

function Visit.walk(world, site, player, u, v)
    local x, z = site.x + site.facing*u, site.z + site.facing*v
    world:move(player, x-player.x, z-player.z, Game.radius)
    assert(math.abs(player.x-x) + math.abs(player.z-z) < 0.001,
        ("%s blocked before %.2f / %.2f at %.2f / %.2f"):format(site.target.id, x, z, player.x, player.z))
end

-- Approach the stools from behind and the pews and benches from the aisle.
local function approach(site, seat)
    local id = site.target.id
    local u, v = (seat.x-site.x)*site.facing, (seat.z-site.z)*site.facing
    if id == "schiefer" and u < -5 then return {{0,7.44},{u,7.44},{u,4.27}} end
    local aisle = {stern = 0.68, seefunk = 1.12, bergwacht = v > 0 and 0.955 or -0.955,
                   kapelle = v-0.91, schiefer = 5.35}
    return {{0,aisle[id]},{u,aisle[id]}}
end

function Visit.sit(world, site)
    local party = {}
    for i, seat in ipairs(site.seats) do
        local player = Visit.arrive(world, site, party, i)
        Visit.walk(world, site, player, 0, 10.1)
        for _, step in ipairs(approach(site, seat)) do Visit.walk(world, site, player, unpack(step)) end
        assert(Game.interaction(world, player, party) == "sit")
        assert(Game.action(world, player, party, "use") and player.state.sitting)
        assert(player.x == seat.x and player.z == seat.z and player.yaw == seat.yaw, site.target.id)
    end
    return party
end

function Visit.leave(world, site, party)
    local other = Game.spawn(#party+1, "Gast")
    other.x, other.z = party[1].standing.x, party[1].standing.z
    assert(not Game.action(world, other, party, "use"), "Seat was assigned twice")
    world.grid:prune({}, 0)
    for i, player in ipairs(party) do
        local origin = player.standing
        assert(Game.action(world, player, party, "use") and not player.state.sitting)
        assert(player.x == origin.x and player.z == origin.z)
        local path = approach(site, site.seats[i])
        for j = #path-1, 1, -1 do Visit.walk(world, site, player, unpack(path[j])) end
        Visit.walk(world, site, player, 0, 14)
    end
end

return Visit
