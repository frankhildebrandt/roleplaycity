local Fixture = require("tests.business.fixture")
local Rules = require("games.linden.business.rules")
local Money = require("games.linden.economy.money")
local f = Fixture.new()
local owner, peer, other = f:join(1, "Lea"), f:join(2, "Emil"), f:join(3, "Jo")
f:act(owner, "found Bäcker am Kai", "founded")
f:act(other, "found BÄCKER AM KAI", "taken")
local bill = "bill " .. peer.number .. " 250 Bootsverleih"
f:act(owner, bill, "contact")
owner.contacts[peer.number] = peer
f:act(owner, bill, "contact")
f:connect(owner, peer)
f:act(owner, bill, "sent")
f:act(other, "accept 1", "denied")
f:act(other, "cancel 1", "denied")
f:act(owner, "accept 1", "denied")
f:act(peer, "cancel 1", "cancelled")
f:act(peer, "accept 1", "denied")
f:act(owner, bill, "sent")
local old = peer.mail.state.ticket
f:leave(peer)
local replacement = f:join(2, "Nora")
assert(#owner.mail.state.orders == 0 and replacement.economy.bank == Money.bank)
f:act(replacement, "accept 2", "changed", old)
f:act(replacement, "accept 2", "denied")
f:act(owner, bill, "contact")
local sent = #f.sent
f.service:receive(peer, old .. " accept 2")
assert(#f.sent == sent and owner.mail.state.firm.bank == 0)

-- A remote acceptance reserves an order. The actual handover requires proximity and visibility.
f:connect(owner, other)
f:act(owner, "deposit 500", "paid")
local request = "buy " .. other.number .. " water 1 200 0"
f:act(owner, request, "sent")
other.x = 7
f:act(other, "accept 3", "accepted")
f:act(owner, "deliver 3", "near")
other.x, other.state.floor = 2, 1
f:act(owner, "deliver 3", "near")
other.state.floor, f.sim.world.blocked = 0, true
f:act(owner, "deliver 3", "near")
f.sim.world.blocked, other.state.car = false, 1
f:act(owner, "deliver 3", "busy")
other.state.car, other.economy.rest = nil, 2
f:act(owner, "deliver 3", "busy")
other.economy.rest, other.economy.pocket.water = 0, nil
f:act(owner, "deliver 3", "missing")
other.economy.pocket.water, other.contacts[owner.number] = 1, nil
f:act(owner, "deliver 3", "contact")
f:connect(owner, other)
f:act(other, "cancel 3", "cancelled")
assert(other.economy.bank == Money.bank and owner.mail.state.firm.held == 0)
f:act(owner, request, "sent")
f.sim.tick = f.sim.tick + Rules.timeout
f.service:update(f.sim.tick)
assert(owner.mail.status == "expired" and #other.mail.state.orders == 0)
f:act(other, "accept 4", "denied")
f:act(owner, request, "sent")
f:act(other, "accept 5", "accepted")
f.sim.tick = f.sim.tick + Rules.timeout
f:act(owner, "deliver 5", "denied")
assert(owner.mail.state.firm.held == 0 and other.economy.pocket.water == 1)

-- Untrusted request shapes never change the private economy or the shared ledger.
local tries = f.store.attempts
for _, bad in ipairs({"0", "0005", "-1", "12,50", "90e1", "1.5", "100000000", "999999999999999999999"}) do
    f:act(owner, "deposit " .. bad, "invalid")
    f:act(owner, "hire " .. other.number .. " sell " .. bad, "invalid")
end
for _, bad in ipairs({"water 9", "apple 01", "bread 0", "pack 1", "locker 1", "haze 1", "bread 1 hack"}) do
    f:act(owner, "store " .. bad, "invalid")
end
f:act(owner, "hire " .. other.number .. " owner 500", "invalid")
f:act(owner, "bill " .. other.number .. " 100 Test\nfake", "invalid")
f:act(owner, "withdraw 501", "funds")
f:act(owner, "close", "active")
f:act(other, "withdraw 1", "denied")
f:act(other, "store water 1", "denied")
f:act(other, "take water 1", "denied")
f:act(other, "close", "denied")
owner.economy.revision = owner.economy.revision + 1
f:act(owner, "withdraw 500", "changed")
assert(f.store.attempts == tries)
f:act(owner, "withdraw 500", "paid")
f:act(owner, "close", "closed")
assert(not owner.mail.state.firm and owner.economy.bank == Money.bank)

-- A new server can number a different invoice "1" without persisting an intervening operation.
local function invoice(store, amount)
    local round = Fixture.new(store)
    local seller, buyer = round:join(1, "Nora"), round:join(2, "Emil")
    round:connect(seller, buyer)
    round:act(seller, "bill " .. buyer.number .. " " .. amount .. " Fahrt", "sent")
    assert(buyer.mail.state.orders[1].id == "1")
    return round, buyer
end
local setup = Fixture.new()
setup:act(setup:join(1, "Nora"), "found Taxi", "founded")
local _, previous = invoice(setup.store, 125)
local restart, current = invoice(setup.store, 9000)
restart:act(current, "accept 1", "changed", previous.mail.state.ticket)
assert(current.economy.bank == Money.bank)
