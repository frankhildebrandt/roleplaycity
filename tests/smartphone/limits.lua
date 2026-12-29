local Fixture = require("tests.smartphone.fixture")
local Rules = require("games.linden.social.phone.rules")
local f = Fixture.new()
local a, one = f:join(1, "A", "Alma Nord")
local b, two = f:join(2, "B", "Ben Süd")
local c, three = f:join(3, "C", "Clara West")
f:exchange(a, b)
f:exchange(a, c)
for _, title in ipairs({" ", string.rep("a", Rules.title+1), "Hallo\nHallo", "x\0y", "\195"}) do
    f:send(a, "group " .. title)
    assert(not next(one.groups))
end
for i = 1, Rules.groups+1 do f:send(a, "group Team " .. i) end
assert(#one.rooms == Rules.groups and one.alert.detail == "Kein freier Platz")
local room = one.rooms[1]
local id = room.number
f:send(a, "invite " .. id .. " " .. b.number)
f:send(b, "accept " .. id)
for _, body in ipairs({"", " ", string.rep("Ö", 181), "Hallo\nHallo", "x\0y", "\195"}) do
    f:send(a, "text " .. id .. " " .. body)
    assert(one.alert.failed and #two.groups[id].history == 0)
end
a.credits, a.refill = 1, f.sim.tick
f:send(a, "text " .. id .. " " .. string.rep("ä", 180), true)
f:send(a, "text " .. id .. " Spam", true)
assert(#two.groups[id].history == 1 and one.alert.detail == "Bitte kurz warten")
f:send(c, "invite " .. id .. " " .. a.number)
assert(not three.groups[id])
for i = 4, Rules.contacts+1 do
    local peer = f:join(i, tostring(i), "Imke West")
    f:exchange(a, peer)
    f:send(a, "invite " .. id .. " " .. peer.number)
end
assert(Rules.count(room.outgoing) == Rules.members-2 and #one.order == Rules.contacts)
local extra = f:join(40, "more", "Laura West")
f:send(a, "offer " .. extra.id)
assert(not extra.invite and one.alert.detail == "Kein freier Platz")

-- Login queues stay bounded and cannot outlive a relationship.
for _, n in ipairs({b.number, c.number}) do
    for i = 1, Rules.history do f:send(a, "text " .. n .. " " .. i) end
end
f.sim:leave(1)
a, one = f:join(1, "A")
assert(one.order[1].number == c.number and one.order[2].number == b.number)
local delayed = assert(next(a.backlog))
assert(one.contacts[delayed].history[#one.contacts[delayed].history].text == tostring(Rules.history))
local peer = a.contacts[delayed]
f:send(peer, "text " .. a.number .. " Während der Anmeldung")
assert(one.contacts[delayed].unread == 1)
f:send(a, "block " .. delayed)
assert(not a.backlog[delayed] and not one.contacts[delayed])
for _ = 1, 10 do f.sim.service:update() end
assert(not next(a.backlog) and not one.contacts[delayed])

-- Reset a full book with live and offline contacts, shared rooms and pending invitations.
local old = a.number
f.sim:leave(4)
a = f:reset(a, "Jule Ost")
assert(a.number ~= old and not next(a.contacts) and not next(one.groups) and not next(one.blocked))
for _, inbox in pairs(f.inbox) do
    if inbox ~= f.inbox[4] then assert(not inbox.contacts[old] and not (inbox.groups[id] or {}).inviter) end
end
local guest, restored = f:join(4, "4")
assert(not guest.contacts[old] and not restored.contacts[old] and not restored.groups[id])
