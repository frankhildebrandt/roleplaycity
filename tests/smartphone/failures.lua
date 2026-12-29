local Fixture = require("tests.smartphone.fixture")
local f = Fixture.new()
local a, one = f:join(1, "A", "Alma Nord")
local b, two = f:join(2, "B", "Ben West")
local first, second = a.number, b.number
local writes = f.writes
f:send(a, "offer 2")
f.writeError = true
f:send(b, "agree " .. two.invite.number)
assert(not a.offer and not two.invite and not next(a.contacts) and not next(two.contacts))
assert(f.writes == writes + 1 and one.alert.detail == "Telefonspeicher nicht verfügbar")
f.writeError = false
f:exchange(a, b)
local thread = one.contacts[second]
thread.draft, thread.pending = "Bleibt erhalten", "Bleibt erhalten"
f.writeError = true
f:send(a, "text " .. second .. " " .. thread.draft)
assert(not thread.pending and thread.draft == "Bleibt erhalten" and one.alert.failed)
assert(#thread.history == 0 and not two.contacts[first].history[1])
f:send(a, "block " .. second)
assert(not next(one.blocked) and a.contacts[second] == b and b.contacts[first] == a)
f:send(a, "group Fährteam")
assert(not next(one.groups))
f.writeError = false
f:send(a, "group Fährteam")
local room = assert(one.rooms[1])
local id = room.number
f:send(a, "invite " .. id .. " " .. second)
f.writeError = true
f:send(b, "accept " .. id)
assert(two.groups[id].inviter and #room.members == 1)
f:send(b, "decline " .. id)
assert(two.groups[id].inviter and room.outgoing[second])
f.writeError = false
f:send(b, "accept " .. id)

-- A well-formed but inconsistent member list must never deliver text to somebody else's session.
local stranger = f:join(6, "C", "Clara Süd")
local damaged = f.archive:get(id)
damaged.members[stranger.number] = {name = stranger.characterName, since = 0, seen = 0}
assert(f.archive:write({[id] = damaged}))
f.sent, writes = {}, f.writes
f:send(a, "text " .. id .. " Nur für Mitglieder")
for _, event in ipairs(f.sent) do assert(event[1] ~= stranger.id, "Message escaped membership") end
assert(one.alert.failed and f.writes == writes)
damaged.members[stranger.number] = nil
assert(f.archive:write({[id] = damaged}))
local key = "phone-" .. first
local own = f.archive:get(key)
assert(f.archive:write({[key] = f.archive:get("phone-" .. stranger.number)}))
f:send(a, "group Falsche Zuordnung")
assert(f.writes == writes and #one.rooms == 1 and one.alert.detail == "Telefonspeicher nicht verfügbar")
assert(f.archive:write({[key] = own}))

f.writeError = true
f:send(b, "leave " .. id)
f:send(a, "text " .. id .. " Mannschaft")
assert(one.alert.failed and #room.members == 2 and #two.groups[id].history == 0)
f.writeError = false

-- A bad read is neither permission to overwrite the log nor a first visit.
writes = f.writes
f.readError = id
f:send(b, "text " .. id .. " Fehler")
assert(two.alert.failed and f.writes == writes)
f.sim:leave(2)
b, two = f:join(3, "B")
assert(not b.number and not two.number and not next(one.contacts[second].history) and f.writes == writes)
f.sim:leave(3)
f.readError = true
b, two = f:join(4, "B")
assert(not b.number and not next(two.contacts) and f.writes == writes)
f.sim:leave(4)
f.readError = false
b, two = f:join(5, "B")
assert(b.number == second and a.contacts[second] == b and two.groups[id])
f:send(a, "text " .. second .. " Wieder da")
assert(two.contacts[first].history[1].text == "Wieder da")
f.writeError = true
a = f:reset(a, "Paula Ost")
assert(not a.number and not one.number and not next(one.contacts) and not next(one.groups))
assert(not b.contacts[first] and not two.contacts[first].slot)
f = Fixture.new(f)
a, one = f:join(2, "A")
b, two = f:join(1, "B")
assert(a.number ~= first and not next(one.contacts) and not next(one.groups))
assert(not two.contacts[first] and #two.groups[id].members == 1)
assert(f.archive:write({[id] = {broken = true}}))
writes = f.writes
f:send(b, "text " .. id .. " Defekt")
assert(two.alert.failed and f.writes == writes and f.archive:get(id).broken)
