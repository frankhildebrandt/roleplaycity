local Holdings = require("tests.holdings")
-- A guest role over a real connection: the gateway record names the account all the time, and a lost role ends it.
return function(server, client, name, path, write, await, connect)
    local function refresh(record, condition)
        write(path, record)
        server.admissions.nextCheck = 0
        await(client, condition)
        server.admissions.nextCheck = math.huge
    end
    local function figure() return server.sim.players[client.id] end
    local function direct(request, condition)
        local tick = server.sim.tick
        await(client, function() return server.sim.tick > tick + 10 end)
        client:action("app direct " .. request)
        await(client, condition)
    end
    -- Nobody sees the account in the snapshots, only that the slot has another figure.
    local seen
    local function changed()
        local label = client.players[client.id].name
        assert(label ~= name and label:match("^Figur%-%d+$"), label)
        if label == seen then return false end
        seen = label
        return true
    end
    local function away() return client.profile.status == "guest" and changed() end
    local function back()
        return not figure().guest and client.profile.name == "Nova Ludwig" and changed()
    end
    local own = client.inbox
    local look = Holdings.basic(client.profile.code)

    assert(not client.inbox.direction)
    refresh(name .. "\ngamemaster", function() return client.inbox.direction end)
    direct("run weather rain 0 5", function() return client.inbox.direction.note == "started" end)
    direct("run role 52 " .. look .. " Jonte Ahlers", away)
    assert(client.profile.name == "Jonte Ahlers" and client.inbox ~= own and client.inbox.shelf == own)
    await(client, function() return client.inbox.direction and client.inbox.number end)

    -- The gateway still knows the account. Neither a check nor a second session may confuse the two.
    refresh(name .. "\nreset\ngamemaster", function() return figure().resetGranted end)
    connect(name, name .. "\ngamemaster")
    assert(figure().guest and not client.profile.reset)
    client:action("ch:" .. look)
    await(client, function() return client.profile.status == "saved" end)
    direct("stop role", back)
    assert(client.inbox.number == own.number and not client.inbox.shelf)

    direct("run role 52 " .. look .. " Jonte Ahlers", away)
    local before = server.sim.profiles.saved[name]
    refresh(name, back)
    await(client, function() return not client.inbox.direction end)
    assert(server.sim.profiles.saved[name] == before)
    refresh(name .. "\nleadership\ngamemaster", function() return client.inbox.direction and client.inbox.admin end)
    direct("run role 52 " .. look .. " Jonte Ahlers", function() return not client.inbox.admin and away() end)
    direct("stop role", back)
    refresh(name .. "\nleadership\ngamemaster", function() return client.inbox.admin end)
    refresh(name .. "\nleadership", function() return not client.inbox.direction end)
end
