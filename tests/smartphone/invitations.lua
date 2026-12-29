local Fixture = require("tests.smartphone.fixture")
local f = Fixture.new()
local a, one = f:join(1, "A", "Alma Nord")
local b, two = f:join(2, "B", "Ben West")
local draft, empty = f:join(3, "draft")
local writes = f.writes
f:send(a, "offer 3")
assert(not empty.invite and not f.sim.service:join(draft) and f.writes == writes)
f.sim:leave(3)

-- Reusing either end of a pending offer cannot transfer consent or reveal the number.
f:send(a, "offer 2")
local token = two.invite.number
f.sim:leave(1)
assert(not two.invite)
local replacement, other = f:join(1, "C", "Clara Süd")
f:send(replacement, "offer 2")
f:send(b, "agree " .. token)
assert(two.invite.name == replacement.characterName and not next(two.contacts))
token = two.invite.number
f.sim:leave(2)
local c, three = f:join(2, "D", "Denis Ost")
f:send(c, "agree " .. token)
assert(not next(three.contacts) and not other.offered)

-- Blocking removes pending invitations in either direction and preserves accepted memberships.
a, one = f:join(3, "A")
b, two = f:join(4, "B")
f:exchange(a, b)
local function invite(sender, inbox, target, name)
    f:send(sender, "group " .. name)
    local id = inbox.rooms[1].number
    f:send(sender, "invite " .. id .. " " .. target.number)
    return id
end
local shared = invite(a, one, b, "Hafen")
f:send(b, "accept " .. shared)
local fromA = invite(a, one, b, "Nord")
local fromB = invite(b, two, a, "West")
f.sim:leave(4)
f:send(a, "block " .. b.number)
assert(not one.groups[fromB] and not next(one.groups[fromA].outgoing) and not one.groups[shared].known[b.number])
f = Fixture.new(f)
b, two = f:join(1, "B")
a, one = f:join(2, "A")
assert(not two.groups[fromA] and not next(two.groups[fromB].outgoing))
f:send(b, "accept " .. fromA)
assert(not two.groups[fromA])
f:send(b, "text " .. shared .. " Land in Sicht")
assert(one.groups[shared].history[1].author == b.characterName and not next(a.contacts))

-- Leaving the last occupied seat withdraws even an offline invitation.
f:send(a, "unblock " .. b.number)
f:exchange(a, b)
assert(one.groups[shared].known[b.number] and two.groups[shared].known[a.number])
f:send(a, "invite " .. fromA .. " " .. b.number)
f.sim:leave(1)
f:send(a, "leave " .. fromA)
b, two = f:join(3, "B")
assert(not two.groups[fromA] and #two.groups[shared].members == 2)
