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

-- Another player on the same slot never takes over a contact. All saved contacts stay, with and without a connection.
local number = b.number
local called = #two.calls
for i = 1, 40 do
    sim:leave(2)
    assert(not one.contacts[b.number].slot)
    b = join(2, "Guest" .. i)
    assert(b.number ~= number)
    send(a, "offer 2")
    send(b, "agree " .. a.number)
end
local Phonebook = require("games.linden.social.phonebook")
assert(#Phonebook.sorted(one) == 42 and one.contacts[number] == peer and not peer.slot)
send(a, "text " .. number .. " Bist du da?")
assert(peer.history[64].text == "Bist du da?" and not peer.pending)
send(a, "call " .. number)
assert(not a.call and one.alert.detail == "Kontakt nicht erreichbar")

-- The figure comes back on another slot with its number, its contact book and the name it gave a contact.
b, two = join(5, "Bo")
assert(b.number == number and peer.slot == 5 and two.contacts[a.number].name == "Jo" and two.contacts[a.number].slot == 1)
assert(two.contacts[a.number].unread == 64 and two.contacts[a.number].history[1].text == "Bist du da?")
send(b, "save " .. a.number .. " Jo vom Hafen")
sim:leave(5)
b, two = join(5, "Bo")
assert(two.contacts[a.number].name == "Jo vom Hafen")

-- The list of calls comes back with the figure. Old missed calls are no news any more.
assert(called == 3 and #two.calls == called and two.calls[1].seconds and two.calls[2].missed and two.missed == 0)
assert(not two.calls[1].out and two.calls[1].number == a.number and #one.calls == called and one.calls[1].out)

-- A dialled number reaches a stranger, who sees the number only.
send(c, "text " .. number .. " Hallo, hier ist Mo")
local stranger = assert(two.contacts[c.number])
assert(stranger.stranger and stranger.name == c.number and stranger.history[1].text == "Hallo, hier ist Mo")
assert(#Phonebook.sorted(two) == 1 and three.contacts[number].stranger)
send(b, "save " .. c.number .. " Mo")
assert(not stranger.stranger and stranger.name == "Mo" and stranger.slot == 3)

-- A blocked caller learns nothing more than that nobody can be reached, and a text just stays without an answer.
send(b, "block " .. c.number .. " 1")
send(c, "text " .. number .. " Hallo?")
assert(#stranger.history == 1 and #three.contacts[number].history == 2)
send(c, "call " .. number)
assert(three.alert.detail == "Kontakt nicht erreichbar" and not c.call and not two.call)
send(b, "text " .. c.number .. " Nein")
assert(two.alert.detail == "Du hast die Nummer blockiert")
send(b, "block " .. c.number .. " 0")
send(b, "card " .. a.number .. " " .. c.number)
local shared = peer.history[#peer.history]
assert(shared.card == c.number and shared.name == "Mo")
send(b, "forget " .. c.number)
assert(stranger.stranger and #Phonebook.sorted(two) == 1)
for _, data in ipairs({"save 12 X", "save " .. b.number .. " Ich", "save " .. a.number .. " \1", "block 1 1",
    "card " .. a.number .. " 999999", "text", "text 5", "like", "write", "write news", "alarm 3 x", "take", "save"}) do
    send(b, data)
end
assert(#Phonebook.sorted(two) == 1)

-- On loudspeaker the other side knows that somebody may be listening.
send(a, "call " .. number)
send(b, "pick " .. two.call.key)
send(b, "speaker 1")
assert(service:public(b) and not service:public(a) and two.call.speaker and one.call.public)
send(b, "speaker 0")
assert(not service:public(b) and not one.call.public)
send(a, "hang " .. one.call.key)
assert(one.calls[1].out and one.calls[1].seconds and not two.calls[1].out and two.missed == 0)
sim:leave(1)
assert(two.contacts[a.number] and not two.contacts[a.number].slot)
a.state.wave = 2
local data = Game.state.encode(a.state)
assert(#data <= require("engine.protocol").stateLimit and Game.state.decode(data).device == 2)
assert(not Game.state.decode(data .. ":3") and not Game.state.decode(data:sub(1, -2) .. "!"))

-- A phone forgets strangers without a conversation once its list is full. They can still write afterwards.
a, one = join(1, "Jo")
local d = join(6, "Di")
send(d, "call " .. a.number)
send(d, "hang " .. one.call.key)
send(a, "wipe " .. d.number)
sim:leave(6)
for i = 1, Phonebook.recent do Phonebook.open(one, tostring(300000 + i)) end
assert(not one.contacts[d.number])
d = join(6, "Di")
send(d, "text " .. a.number .. " Ich bin es wieder")
assert(one.contacts[d.number].history[1].text == "Ich bin es wieder" and one.contacts[d.number].slot == 6)

-- The number of a figure that is gone never belongs to somebody else, not even if chance picks it again.
local former, random, drawn = d.number, math.random, {}
sim:leave(6)
math.random = function(...)
    drawn[#drawn + 1] = #drawn < 2 and tonumber(former) or random(...)
    return drawn[#drawn]
end
d = sim:join(6, "Di")
d.resetUsed = true
inbox[6] = Game.inbox.new()
service:join(d)
math.random = random
assert(#drawn > 2 and d.number ~= former and not service.directory.numbers[former])
send(a, "text " .. former .. " Bist du es?")
assert(one.alert.detail == "Kontakt nicht erreichbar")
