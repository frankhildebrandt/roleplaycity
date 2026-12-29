-- Exercise the gateway role refresh and owner snapshots over the normal UDP connection.
return function(server, client, name, path, write, await)
    local sim = server.sim
    local player = sim.players[client.id]
    local function refresh(roles, team)
        write(path, name .. roles)
        server.admissions.nextCheck = 0
        await(client, function() return player.teamRoles.team == team end)
        server.admissions.nextCheck = math.huge
    end
    assert(require("games.linden.klint.airport.arrivals").zone(player.x, player.z) == "apron")
    player.x, player.z = 59.85, 13074.25
    sim.world.occupants:update(player)
    sim.interest:update(player)
    local d = assert(sim.world:nearDoor(player, sim.game.reach))
    assert(d.checkpoint and d.automatic and d.z == 13073)
    local tick = sim.tick
    client:action("use")
    await(client, function() return client.tick > tick + 9 end)
    assert(not sim.world.open[d.id] and not client.open[d.id])
    refresh("\nleadership\nteam", true)
    client:action("use")
    await(client, function()
        return client.open[d.id] and not sim.world:blocked(d.x, d.z, sim.game.radius)
    end)
    refresh("\nleadership", nil)
    await(client, function()
        return not player.state.activity and not client.open[d.id] and sim.world:blocked(d.x, d.z, sim.game.radius)
    end)
    assert(client.inbox.admin and not client.players[client.id].teamRoles)
end
