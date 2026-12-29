local Fixture = require("tests.business.fixture")
local Money = require("games.linden.economy.money")
local f = Fixture.new()
local owner, runner = f:join(1, "Mira"), f:join(2, "Emil")
local supplier, buyer = f:join(3, "Jo"), f:join(4, "Bo")
local stranger = f:join(5, "Max")
local untouched = stranger.mail.state
for _, person in ipairs({runner, supplier, buyer}) do f:connect(owner, person) end

-- One signed contract, one supplier, one paying customer. Both handovers require stock.
local state = f:act(owner, "found Miras Küstenkorb", "founded")
assert(state.firm.name == "Miras Küstenkorb" and state.firm.bank == 0)
local ticket = state.ticket
f:act(owner, "deposit 5000", "paid")
f:act(owner, "deposit 5000", "changed", ticket)
assert(owner.economy.bank == Money.bank - 5000 and owner.mail.state.firm.bank == 5000)
f:act(owner, "hire " .. runner.number .. " sell 150", "sent")
assert(not runner.mail.state.job and runner.notice and not next(owner.mail.state.firm.staff))
local job = runner.mail.state.orders[1]
assert(job.subject == "sell" and job.amount == 150 and job.side == "peer")
f:act(runner, "accept " .. job.id, "signed")
assert(runner.mail.state.job.role == "sell" and not runner.mail.state.firm)
assert(owner.mail.state.firm.staff[1].wage == 150)
f:act(owner, "buy " .. supplier.number .. " bread 1 270 0", "sent")
local order = supplier.mail.state.orders[1]
assert(order.amount == 270 and order.subject == "bread" and not order.accepted)
f:act(supplier, "accept " .. order.id, "accepted")
assert(supplier.economy.pocket.bread == 1 and owner.mail.state.firm.held == 270)
state = f:act(owner, "deliver " .. order.id, "delivered")
assert(state.firm.stock.bread.count == 1 and state.firm.bank == 4730 and state.firm.held == 0)
assert(supplier.economy.bank == Money.bank + 270 and not supplier.economy.pocket.bread)

f:act(owner, "sell " .. buyer.number .. " bread 1 625 1", "sent")
order = buyer.mail.state.orders[1]
assert(order.worker == runner.characterName and order.side == "peer" and not buyer.mail.state.firm)
assert(runner.mail.state.orders[1].side == "worker")
f:act(owner, "take bread 1", "stock")
f:act(owner, "withdraw 4600", "funds")
f:act(owner, "sell " .. supplier.number .. " bread 1 625 0", "stock")
f:act(runner, "deliver " .. order.id, "denied")
f:act(buyer, "accept " .. order.id, "accepted")
f:act(owner, "deliver " .. order.id, "denied")
ticket = runner.mail.state.ticket
f:act(runner, "deliver " .. order.id, "delivered")
f:act(runner, "deliver " .. order.id, "changed", ticket)
f:act(runner, "deliver " .. order.id, "denied")
assert(f.store.last[runner.name] and f.store.last[buyer.name] and not f.store.last[owner.name])
assert(buyer.economy.pocket.bread == 2 and buyer.economy.bank == Money.bank - 625)
assert(runner.economy.bank == Money.bank + 150 and owner.mail.state.firm.bank == 5205)
assert(owner.mail.state.firm.stock.bread.count == 0 and not next(owner.mail.state.orders))

f:act(owner, "bill " .. buyer.number .. " 290 Tisch decken", "sent")
local invoice = buyer.mail.state.orders[1]
assert(invoice.subject == "Tisch decken" and buyer.economy.bank == Money.bank - 625)
f:act(buyer, "accept " .. invoice.id, "settled")
f:act(buyer, "accept " .. invoice.id, "denied")
state = f:act(owner, "withdraw 5495", "paid")
assert(state.firm.bank == 0 and owner.economy.bank == Money.bank + 495)
assert(buyer.economy.bank + runner.economy.bank + owner.economy.bank + supplier.economy.bank == 4 * Money.bank)
assert(stranger.mail.state == untouched)

-- Fresh slots and phone numbers retain the business but never receive a pending payment.
local restart = Fixture.new(f.store)
local worker = restart:join(1, "Emil")
local employer = restart:join(3, "Mira")
assert(worker.mail.state.job.wage == 150 and worker.economy.bank == Money.bank + 150)
assert(employer.mail.state.firm.staff[1].online and employer.economy.bank == Money.bank + 495)
assert(restart:join(2, "Bo").economy.pocket.bread == 2)
