local Server = require("engine.server")
local Session = require("engine.client.session")
local Game = require("games.linden")

local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})
local function join(name)
    return Session.new(Game, {host = host, port = server.host:port(), name = name})
end
local actor, witness = join("Jo"), join("Ben")

-- Only the actor stops polling, as during the first upload of a new neighbourhood.
local function step(loading)
    server:poll(2)
    server:update()
    witness:poll()
    assert(not witness.closed, witness.status)
    if not loading then
        actor:poll()
        assert(not actor.closed, actor.status)
    end
end

local ready = clock.now() + 4
repeat
    step(false)
    assert(clock.now() < ready, "Waiting for both clients")
until actor.count == 2 and witness.count == 2
local id = actor.id
local player = server.sim.players[id]
local warm = clock.now() + 2.5
repeat step(false) until clock.now() >= warm

-- Start the pause only once an unreliable movement has reached the simulation.
local moving = clock.now() + 2
repeat
    actor:move(0, -1, false)
    actor.host:flush()
    step(false)
    assert(clock.now() < moving, "Movement did not reach the server")
until player.move and player.speed > 0
local lastInput = player.lastInput
local pause = clock.now() + 5.2
repeat
    step(true)
    assert(server.sim.players[id] == player and witness.count == 2, "Lost actor during scene load")
until clock.now() >= pause
assert(player.lastInput >= lastInput and server.sim.tick - player.lastInput > 15, "Input still arriving during pause")
assert(not player.move and player.speed == 0, "Held a stale movement")

local resume = clock.now() + 2
repeat
    step(false)
    assert(clock.now() < resume, "Did not catch up after loading")
until actor.tick >= server.sim.tick - 12 and actor.players[id].speed == 0
assert(actor.id == id and actor.count == 2 and witness.players[id])
