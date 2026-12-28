local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Needs = require("games.linden.economy.needs")
local Protocol = require("engine.protocol")
local Record = require("games.linden.economy.record")
local f = Fixture.new()
local sim = f.sim
local p, inbox = f:join(1, "Nora")
local peer, other = f:join(2, "Emil")
p.x, p.z, peer.x, peer.z = 0, 5, 1, 5
f:send(p, "offer 2")
f:send(peer, "agree " .. p.number)
f:send(p, "call " .. peer.number)
f:send(peer, "pick " .. other.call.key)
assert(inbox.line and other.line and p.state.device == 3)
p.economy.hunger, p.economy.thirst = Needs.hunger-1, Needs.thirst-1
f:advance(1)
assert(Needs.recovery == 120 and p.economy.rest == 120 and inbox.paused and not other.paused)
local profile = assert(Game.profile.encode(p))
local bad, changes = profile:gsub("%-:0:0:120:", "-:0:0:121:", 1)
assert(changes == 1 and not Game.profile.restore(sim.world, Game.spawn(3, p.name), {}, bad, Game.radius))
assert(not inbox.line and not other.line and not p.state.device)
assert(not p.call and not peer.call and Game.voice.gain(sim.world, p, peer) == 0)
local packet = Protocol.snapshot(sim, peer)
local visible = Protocol.readSnapshot(packet, Game).players[p.id]
assert(visible.state.ragdoll and not visible.state.rest and not visible.economy)
local public = Game.state.encode(p.state)
local before = Record.encode(p.economy)
for _, action in ipairs({"fall", "use", "jump", "duty", "take", "wave", "voice", "travel:kai", "walk:2"}) do
    assert(not Game.action(sim.world, p, sim.players, action))
end
p.resetGranted = true
assert(Game.characters.request(sim, p, "reset 22 " .. p.state.look .. " Ida West") == "busy")
assert(Game.characters.request(sim, p, "ch:" .. p.state.look) == "busy")
for _, message in ipairs({"device 2", "call " .. peer.number, "econ " .. p.economy.revision .. " use pocket water",
    "ink clear", "text " .. peer.number .. " Nachricht"}) do f:send(p, message) end
f:send(peer, "call " .. p.number)
assert(not p.call and not p.state.device and Record.encode(p.economy) == before)
local x, z = p.x, p.z
for _ = 1, 67 do
    sim:input(p, {x = 0, z = 1, run = true})
    sim:step()
end
assert(p.speed == 0 and not p.move and p.x == x and p.z == z)
assert(Game.state.encode(p.state) == public and p.economy.rest == Needs.recovery-1)
sim:leave(p.id)
f:advance(2*Needs.recovery)
p, inbox = f:join(3, "Nora")
assert(inbox.paused and p.economy.rest == Needs.recovery-1 and p.economy.ticks == 7)
assert(Game.state.encode(p.state) == public)
f:advance(59)
assert(inbox.paused and p.state.ragdoll and p.economy.rest == 60 and p.economy.ticks == 7)
sim:leave(p.id)
f:advance(600)
p, inbox = f:join(3, "Nora")
assert(inbox.paused and p.state.ragdoll and p.economy.rest == 60 and p.economy.ticks == 7)
f:advance(59)
assert(inbox.paused and p.state.ragdoll)
for _ = 1, 52 do sim:step() end
assert(inbox.paused and p.economy.rest == 1 and p.economy.ticks == 59)
sim:step()
assert(not inbox.paused and not p.state.ragdoll and p.economy.rest == 0)
f:advance(Needs.recovery)
assert(Needs.percent(p.economy, "hunger") < Needs.warning and Needs.percent(p.economy, "thirst") < Needs.warning)
assert(Game.action(sim.world, p, sim.players, "wave"))

-- A second intoxicant requires explicit confirmation. Both the warning and recovery survive a logout.
p.economy.pocket = {beer = 2, haze = 1}
f:action(p, "risk pocket beer", "changed")
f:action(p, "use pocket beer", "used")
f:action(p, "use pocket haze", "active")
f:action(p, "risk pocket haze", "danger")
assert(inbox.warning and p.economy.risk == Needs.delay and not p.economy.pocket.haze)
f:action(p, "risk pocket beer", "active")
assert(p.economy.pocket.beer == 1)
f:advance(Needs.delay-1)
sim:leave(p.id)
p, inbox = f:join(1, "Nora")
assert(inbox.warning and p.economy.risk == 1)
f:advance(1)
assert(p.economy.rest == Needs.recovery and not p.economy.effect and p.state.ragdoll)
f:advance(Needs.recovery+1)
assert(not p.state.ragdoll and not inbox.paused and p.economy.risk == 0)
