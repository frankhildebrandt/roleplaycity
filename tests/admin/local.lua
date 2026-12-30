local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Profiles = require("engine.profiles")
local Server = require("engine.server")
local Session = require("engine.client.session")
local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0, characters = true, profiles = Profiles.temporary(1)})
assert(not server.admissions and not server.admin)

local function check(name)
    local client = Session.new(Game, {name = name, host = host, port = server.host:port()})
    local function await(condition)
        local deadline = clock.now() + 3
        repeat
            server:poll(1)
            server:update()
            client:poll()
            if condition() then return end
        until clock.now() > deadline
        error("Local admin test timeout")
    end
    await(function() return client.profile and client.players[client.id] end)
    if not client.profile.created then
        client:action("start 24 " .. Holdings.basic(client.profile.code) .. " Test Nord")
        await(function() return client.profile.created end)
    end
    local player = server.sim.players[client.id]
    local cash, revision = player.economy.cash, player.economy.revision
    for _, action in ipairs({"view", "cash " .. revision .. " 100", "item " .. revision .. " apple",
            "immortal 1", "flight noclip", "debug 1", "vehicle 5"}) do
        client:action("app admin " .. action)
    end
    client:action("app econ view")
    await(function() return client.inbox.economy end)
    assert(not client.inbox.admin and not player.admin and not player.flight)
    assert(client.inbox.economy.state.cash == cash and player.economy.revision == revision)
    assert(not server.sim.world.vehicles.changed)
    client:close("Test")
    await(function() return server.sim.count == 0 end)
end

check("leadership")
check("leadership")
