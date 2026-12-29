-- Exercise the actual ENet owner channel against a local gateway record, including live withdrawal.
return function(server, client, name, path, write, await)
    local p, inbox = server.sim.players[client.id], client.inbox
    -- The admin flight and car tests need an outdoor plaza after admission.
    assert(require("games.linden.klint.airport.airfield").contains(p.x, p.z))
    p.x, p.z, p.yaw = -0.5, 6.35, -0.15
    server.sim.world.occupants:update(p)
    server.sim.interest:update(p)
    local function send(action, condition)
        client:action("app admin " .. action)
        await(client, condition)
    end
    await(client, function() return inbox.admin end)
    assert(not inbox.admin.immortal and inbox.admin.mode == "off")
    send("immortal 1", function() return inbox.admin.immortal end)
    send("flight noclip", function() return inbox.admin.mode == "noclip" end)
    client:move(0, 0, true)
    await(client, function() return (client.players[p.id].state.lift or 0) > 0.1 end)
    client:move(0, 0, false)

    local before = p.economy.cash
    local request = "cash " .. inbox.admin.revision .. " 100"
    write(path, name .. "\nteam\nsupport\nmoderation\ndevelopment")
    send(request, function() return not inbox.admin end)
    assert(not p.admin and not p.flight and not p.state.lift and p.economy.cash == before)
    assert(not server.sim.world:blocked(p.x, p.z, server.sim.game.radius))

    local function refresh(record, condition)
        write(path, record)
        server.admissions.nextCheck = 0
        await(client, condition)
        server.admissions.nextCheck = math.huge
    end
    refresh(name .. "\nleadership", function() return inbox.admin end)
    send("debug 1", function() return inbox.admin.debug end)
    send("vehicle 10", function() return inbox.admin.status == "parked" end)
    local id = p.admin.car.id
    refresh(name, function() return not inbox.admin end)
    assert(not p.admin and not server.sim.world.vehicles.list[id])
    refresh(name .. "\nleadership", function() return inbox.admin end)
    assert(not inbox.admin.debug and not inbox.admin.immortal and inbox.admin.mode == "off")
end
