local Holdings = require("tests.holdings")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Money = require("games.linden.economy.money")
local f = Fixture.new()
local p, inbox = f:join(1, "Nora")
local draft, other = f:join(2, "Emil", true)
assert(p.economy.cash == 50000 and p.economy.bank == 500000)
f.sent = {}
f:advance(Money.interval-1)
for _ = 1, 59 do f.sim:step() end
assert(#f.sent == 0 and not inbox.credit and not other.credit)
assert(p.economy.online == Money.interval-1 and p.economy.ticks == 59)
assert(draft.economy.online == 0 and draft.economy.ticks == 0)

-- A reconnect preserves each fraction of a second. Time away never earns a payment.
f.sim:leave(p.id)
f:advance(Money.interval * 2)
p, inbox = f:join(3, "Nora")
assert(p.economy.ticks == 59 and p.economy.bank == Money.bank)
local revision = p.economy.revision
f.sim:step()
assert(p.economy.bank == Money.bank + Money.salary and p.economy.online == 0 and p.economy.ticks == 0)
assert(inbox.credit.kind == "salary" and inbox.credit.amount == Money.salary and not other.credit)
assert(p.economy.revision == revision+1)
local restart = Fixture.new(f.store)
local back = restart:join(1, "Nora")
assert(back.economy.bank == p.economy.bank and back.economy.online == 0)
restart:advance(1)
assert(back.economy.bank == p.economy.bank)

-- Character replacement cannot fetch another initial grant or erase progress towards the next pay.
f:advance(Money.interval-1)
for _ = 1, 7 do f.sim:step() end
p.resetGranted = true
assert(Game.characters.request(f.sim, p, "reset 32 " .. Holdings.basic(p.state.look) .. " Ida Nord") == "reset")
p = f.sim.players[p.id]
assert(p.economy.bank == Money.bank + Money.salary and p.economy.ticks == 7)
assert(p.economy.online == Money.interval-1)
f.store.failed = true
inbox.credit = nil
f:advance(1)
assert(p.economy.online == Money.interval and p.economy.bank == Money.bank + Money.salary and not inbox.credit)
f.store.failed = false
f:advance(1)
assert(p.economy.online == 1 and p.economy.bank == Money.bank + 2 * Money.salary)

-- A full account defers the whole salary, including across a session boundary.
p.economy.bank, p.economy.online, inbox.credit = Money.limit, Money.interval - 1, nil
f:advance(2)
assert(p.economy.bank == Money.limit and p.economy.online == Money.interval + 1 and not inbox.credit)
assert(inbox.alert.title == "Grundgehalt ausstehend")
f.sim:leave(p.id)
p, inbox = f:join(3, "Nora")
f:visit(p, "shop")
f:action(p, "withdraw " .. Money.salary, "paid")
f:advance(1)
assert(p.economy.bank == Money.limit and p.economy.online == 2 and inbox.credit.amount == Money.salary)
f:advance(1)
assert(p.economy.bank == Money.limit and p.economy.online == 3)
