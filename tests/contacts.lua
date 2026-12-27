local Game = require("games.linden")
local Simulation = require("engine.simulation")
local sim = Simulation.new(Game)
local inbox = {}
local service = Game.service.new(sim, function(id, data) inbox[id]:receive(data) end)
sim.service = service
local function join(id, name)
    local player = sim:join(id, name)
    inbox[id] = Game.inbox.new()
    service:join(player)
    return player, inbox[id]
end
local function send(player, data)
    sim.tick = sim.tick + 30
    service:receive(player, data)
end

local a, one = join(1, "Jo")
local b, two = join(2, "Bo")
local c, three = join(3, "Mo")
a.x, a.z, b.x, b.z = 0, -1.35, 0, 1.35
send(a, "offer 2")
assert(not two.invite and not one.offered, "A closed door must block contact offers")
assert(Game.action(sim.world, b, sim.players, "use"))
send(a, "offer 2")
assert(one.offered and two.invite)
send(c, "agree " .. a.number)
assert(not next(three.contacts) and two.invite)
b.z = 6
send(b, "agree " .. a.number)
assert(not one.offered and not two.invite and not next(two.contacts))
a.x, a.z = 0, 6
send(a, "offer 2")
send(b, "decline " .. a.number)
assert(not a.offer and not two.invite and not next(one.contacts))
send(b, "offer 1")
send(b, "cancel")
assert(not b.offer and not one.invite)
send(a, "offer 2")
sim.tick = sim.tick + 30 * 60
service:update()
assert(not b.invite and not one.offered)
send(b, "offer 1")
send(a, "agree " .. b.number)
local peer = assert(one.contacts[b.number])
send(a, "text " .. b.number .. " " .. string.rep("a", 181))
assert(#peer.history == 0 and one.alert.failed)
for i = 1, 68 do send(a, "text " .. b.number .. " " .. i) end
assert(#peer.history == 64 and peer.history[1].text == "5" and two:unread() == 64)
send(a, "offer 3")
send(c, "agree " .. a.number)
assert(three.contacts[a.number])
send(a, "call " .. b.number)
local key = two.call.key
send(a, "pick " .. key)
send(c, "pick " .. key)
send(b, "pick " .. key .. "0")
send(c, "call " .. a.number)
assert(not three.call and not two.line and not one.line)
send(b, "hang " .. key)
assert(not two.call and not one.call and peer.history[64].status == "Anruf abgelehnt")
send(a, "call " .. b.number)
sim.tick = sim.tick + 25 * 60
service:update()
assert(not a.call and not two.call and two.contacts[a.number].history[64].status == "Verpasster Anruf")
send(a, "call " .. b.number)
send(b, "pick " .. two.call.key)
send(b, "hang " .. key)
send(a, "device 2")
sim.tick = sim.tick + 60 * 60
service:update()
assert(one.line and one.line == two.line and a.state.device == 3)
send(b, "hang " .. two.call.key)
assert(not one.line and not two.line and not one.speaker and a.state.device == 2 and not b.state.device)

-- Changing an ENet slot must never bring back the previous relationship.
for i = 1, 40 do
    sim:leave(2)
    b = join(2, "Guest" .. i)
    send(a, "offer 2")
    send(b, "agree " .. a.number)
end
assert(#one.order == 32 and not one.contacts[peer.number] and one.contacts[c.number].slot == 3)
local count = 0
for _ in pairs(one.contacts) do count = count + 1 end
assert(count == 32)
a.state.wave = 2
local data = Game.state.encode(a.state)
assert(#data <= require("engine.protocol").stateLimit and Game.state.decode(data).device == 2)
assert(not Game.state.decode(data .. ":3") and not Game.state.decode(data:sub(1, -2) .. "!"))
