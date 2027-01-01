local Kit = require("tests.luggage")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Server = require("engine.server")
local Session = require("engine.client.session")
local address = "127.0.0.1"
local server = Server.new(Game, {host = address, port = 0})

local function connect(name)
    return Session.new(Game, {host = address, port = server.host:port(), name = name})
end
local a, b = connect("Nora"), connect("Emil")

local function await(condition, label)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        a:poll()
        b:poll()
        assert(not a.closed and not b.closed, a.status)
        if condition() then return end
    until clock.now() >= deadline
    error("Timeout: " .. label)
end

-- Both connections play a created character. The attacker owns a pistol and faces the victim.
local function admit(session, name, z)
    local player = server.sim.players[session.id]
    if not player.created then
        local look = Holdings.basic(player.state.look)
        assert(Game.characters.request(server.sim, player, "start 29 " .. look .. " " .. name .. " West") == "saved")
        player = server.sim.players[session.id]
    end
    player.x, player.z, player.yaw = -108, z, 0
    server.sim.interest:update(player)
    return player
end

await(function() return a.count == 2 and b.count == 2 end, "both clients see each other")
local shooter, victim = admit(a, "Nora", 80), admit(b, "Emil", 72)
shooter.economy.pocket = Kit.fill("pocket", {pistol = 1})
local cash = victim.economy.cash

-- Every step travels as a message of the first client and comes back to the second one as visible state.
a:action("app econ " .. shooter.economy.revision .. " use pocket 1")
await(function() return b.players[a.id] and b.players[a.id].state.weapon == 4 end, "the other client sees the pistol")
local function shoot(seen, label)
    a:action("app arm aim 0 0")
    await(function() return b.players[a.id].state.aim end, "the raised pistol")
    a:action("app arm strike 0 0 0 150")
    await(seen, label)
end
shoot(function()
    return b.players[b.id].state.activity == 7 and b.players[b.id].state.influence and a.players[b.id].state.influence
end, "the wound on both clients")
await(function() return not shooter.attack end, "the pause between two shots")
shoot(function() return a.players[b.id].state.ragdoll and b.players[b.id].state.ragdoll end, "the collapse on both clients")
assert(victim.economy.rest > 0 and victim.economy.cash == cash)
b:close("Test complete")
a:close("Test complete")
