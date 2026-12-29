local Fixture = require("tests.business.fixture")
local identity = require("games.linden.life.identity")
local Rules = require("games.linden.business.rules")
local Money = require("games.linden.economy.money")
local f = Fixture.new()
local owner, team = f:join(1, "Mira"), {}
f:act(owner, "found Hafenhandel", "founded")
for i = 1, Rules.team + 1 do
    local worker = f:join(i + 1, "Gast" .. i)
    f:connect(owner, worker)
    team[i] = worker
end
local function offer(p, status)
    f:act(owner, "hire " .. p.number .. " buy 250", status)
end
for i = 1, Rules.orders do offer(team[i], "sent") end
offer(team[#team], "pending")
for i = 1, Rules.team do f:act(team[i], "accept " .. i, "signed") end
local peer = team[#team]
offer(peer, "team")
local ticket = owner.mail.state.ticket
f:act(owner, "fire 4", "ended")
offer(peer, "sent")
f:act(peer, "accept " .. peer.mail.state.orders[1].id, "signed")
f:act(owner, "fire 4", "changed", ticket)
assert(owner.mail.state.firm.staff[4].name == peer.characterName and not team[4].mail.state.job)

-- A reserved incoming item also occupies capacity against another order or a manual deposit.
local firm = f.store.data.firms[identity(owner)]
firm.stock.water, firm.bank = Rules.capacity - 1, Money.limit
f:act(owner, "view", "ready")
f:act(owner, "deposit 1", "limit")
local buy = "buy " .. peer.number .. " water 1 50 0"
local order = f:act(owner, buy, "sent").orders[1]
f:act(owner, buy, "capacity")
f:act(owner, "store water 1", "capacity")
f:act(owner, "cancel " .. order.id, "cancelled")
f:act(owner, "store water 1", "moved")
assert(owner.mail.state.firm.stock.water.count == Rules.capacity)
local bill = f:act(owner, "bill " .. peer.number .. " 1 Fahrt", "sent").orders[1]
f:act(peer, "accept " .. bill.id, "limit")
assert(peer.economy.bank == Money.bank and owner.mail.state.firm.bank == Money.limit)

-- Incomplete and malformed replies cannot replace the last valid snapshot.
local state = owner.mail.state
for _, bad in ipairs({
    "", "reply 1-2-3 ready 0\nfirm 12 0 Kiosk", "reply 1-2-3 ready 999999999",
    "notice 1-2-3 accepted 2\norder 2 bogus buy 1 1 1 30 water\tFirma\tKäufer\tTeam",
    "notice 1-2-3 accepted 2\njob boss 12 Name", string.rep("0", 8193),
}) do
    owner.mail:receive(bad)
    assert(owner.mail.state == state)
end
local attempts = f.store.attempts
f.sent = {}
for _ = 1, 25 do f.service:receive(owner, "view") end
assert(#f.sent <= 7 and owner.mail.status == "busy" and f.store.attempts == attempts)
