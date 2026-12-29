local Fixture = require("tests.business.fixture")
local identity = require("games.linden.life.identity")
local Record = require("games.linden.economy.record")
local Money = require("games.linden.economy.money")
local f = Fixture.new()
local owner, runner, buyer = f:join(1, "Nora"), f:join(2, "Emil"), f:join(3, "Jo")
f:connect(owner, runner)
f:connect(owner, buyer)
f:act(owner, "found Bäcker am Kai", "founded")
local before = owner.economy
f.store.fail = true
f:act(owner, "deposit 500", "error")
f:act(owner, "store water 1", "error")
assert(owner.economy == before)
assert(owner.mail.state.firm.bank == 0 and owner.mail.state.firm.stock.water.count == 0)
f.store.fail = false
f:act(owner, "deposit 500", "paid")
owner.economy.pocket, owner.economy.pack = {bread = 1}, {bread = 1}
f:act(owner, "store bread 2", "moved")
assert(not next(owner.economy.pocket) and not next(owner.economy.pack))
f:act(owner, "hire " .. runner.number .. " sell 150", "sent")
f.store.fail = true
f:act(runner, "accept 1", "error")
assert(not runner.mail.state.job and runner.mail.state.orders[1].id == "1")
f.store.fail = false
f:act(runner, "accept 1", "signed")
f:act(owner, "sell " .. buyer.number .. " bread 2 499 1", "sent")
f:act(buyer, "accept 2", "accepted")

-- The first piece would fit. Refuse the whole stack, including the courier's wage.
buyer.economy.pocket = {water = 3, apple = 1}
local oldBuyer, oldRunner = Record.encode(buyer.economy), Record.encode(runner.economy)
f:act(runner, "deliver 2", "full")
local function unchanged()
    local firm = f.store.data.firms[identity(owner)]
    assert(firm.bank == 500 and firm.stock.bread == 2 and f.service.orders.list["2"])
    assert(Record.encode(buyer.economy) == oldBuyer and Record.encode(runner.economy) == oldRunner)
end
unchanged()
buyer.economy.pocket = {}
buyer.economy.bank = 19
oldBuyer = Record.encode(buyer.economy)
f:act(runner, "deliver 2", "funds")
unchanged()
buyer.economy.bank, runner.economy.bank = Money.bank, Money.limit
oldBuyer, oldRunner = Record.encode(buyer.economy), Record.encode(runner.economy)
f:act(runner, "deliver 2", "limit")
unchanged()
runner.economy.bank = Money.bank
oldRunner = Record.encode(runner.economy)
f.store.fail = true
f:act(runner, "deliver 2", "error")
unchanged()
f.store.fail = false
local attempts = f.store.attempts
f.store.unreadable = true
assert(not f:act(runner, "deliver 2", "unavailable"))
assert(f.store.attempts == attempts)
unchanged()
f.store.unreadable = false
f:act(runner, "view", "ready")
f:act(runner, "deliver 2", "delivered")
assert(buyer.economy.pocket.bread == 2 and runner.economy.bank == Money.bank + 150)
assert(owner.mail.state.firm.bank == 849 and owner.mail.state.firm.stock.bread.count == 0)

-- A malformed archive is never treated as a missing or empty registry.
local data = f.store.data
attempts = f.store.attempts
for _, bad in ipairs({{}, false, 2, {version = 1, sequence = 2, firms = {key = true}}}) do
    f.store.data = bad
    assert(not f:act(owner, "view", "unavailable"))
end
f.store.data = data
data.firms[identity(owner)].stock.bread = -1
f:act(owner, "found Doppel", "unavailable", "1-1-0")
assert(f.store.attempts == attempts)
