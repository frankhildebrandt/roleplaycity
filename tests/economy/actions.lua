local Fixture = require("tests.economy.fixture")
local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Money = require("games.linden.economy.money")
local Goods = require("games.linden.economy.goods")
local Record = require("games.linden.economy.record")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
local f = Fixture.new()
local p, inbox = f:join(1, "Nora", true)
f:send(p, "econ view")
assert(not inbox.economy)
assert(Holdings.start(f.sim, p, "start 25 " .. p.state.look .. " Nora Nord") == "saved")
p = f.sim.players[1]
local observer, outside = f:join(2, "Emil")
assert(not inbox.economy and not outside.economy)
local initial = f:action(p, "view", "ready")
assert(initial.cash == Money.cash and initial.bank == Money.bank and Kit.count(initial.pocket, "water") == 1)
local public = Game.state.encode(p.state)
f:action(p, "deposit 1", "far")
f:action(p, "buy pack cash", "far")
f:action(p, "use pocket 30", "missing")
f:action(p, "use " .. Kit.at(p.economy.pocket, "water"), "satisfied")
f:action(p, "drop pocket 1 locker 0", "missing")
f:visit(p, "shop")
p.state.floor = 1
f:action(p, "withdraw 1", "far")
p.state.floor = 0
for _, field in ipairs({"car", "ragdoll", "carry", "climb", "lift", "bed", "activity"}) do
    p.state[field] = 1
    f:action(p, "buy water cash", "busy")
    p.state[field] = nil
end
local before = Record.encode(p.economy)
for _, request in ipairs({"withdraw 0", "withdraw 00", "deposit -5", "deposit 1.5", "deposit 0x10", "deposit nan",
    "withdraw 100000000", "buy water credit", "buy water 0", "buy apple cash 20", "move pocket pack water",
    "drop pocket 1 pocket 0", "drop pocket 1 pocket 1", "drop pocket 1 pocket 33", "drop pocket 0 pocket 3",
    "drop pocket 1 pocket 5 two", "use pocket water", "buy water cash\n", ("x"):rep(300)}) do
    f:action(p, request, "invalid")
    assert(Record.encode(p.economy) == before)
end
f:action(p, "buy haze cash", "unavailable")
f:action(p, "deposit " .. (initial.cash+1), "funds")
local revision = p.economy.revision
local paid = f:action(p, "deposit 101", "paid")
assert(paid.cash == initial.cash - 101 and paid.bank == initial.bank + 101)
f:action(p, "deposit 101", "changed", revision)
f:action(p, "withdraw 101", "paid")
assert(p.economy.cash == initial.cash and p.economy.bank == initial.bank)
local saved = f.store:read(p.name)
f.store.failed = true
f:action(p, "buy pack cash", "error")
assert(not Kit.worn(p.economy, "back") and p.economy.cash == initial.cash and f.store:read(p.name) == saved)
f.store.failed = false
f:action(p, "buy pack cash", "bought")
local pack = Kit.worn(p.economy, "back")
f:action(p, "drop " .. Kit.at(p.economy.pocket, "bread") .. " " .. pack.key .. " 0", "moved")
f:action(p, "buy apple bank", "bought")
assert(Kit.count(Kit.worn(p.economy, "back"), "bread") == 1 and p.economy.bank == initial.bank - Goods.apple.price)
assert(Game.state.encode(p.state) == public and not outside.economy)
assert(not Protocol.snapshot(f.sim, observer):find(Record.encode(p.economy), 1, true))
f:action(p, "work", "invalid")
f:action(p, "salary", "invalid")
f:visit(p, "cafe")
f:action(p, "buy pastry cash", "bought")
f:visit(p, "restaurant")
f:action(p, "buy stew cash", "bought")
f:visit(p, "kneipe")
f:action(p, "buy beer cash", "bought")
f:visit(p, "gaengeviertel")
f:action(p, "buy haze bank", "invalid")
f:action(p, "buy haze cash", "bought")
f:visit(p, "motel")
f:action(p, "drop pocket 1 locker 0", "missing")
f:action(p, "buy locker bank", "bought")
f:action(p, "drop " .. Kit.at(p.economy.pocket, "water") .. " locker 0", "moved")
assert(Kit.count(p.economy.locker, "water") == 1 and Kit.count(p.economy.pocket, "water") == 0)
f:action(p, "use locker 1", "carry")
f:visit(p, "cafe")
f:action(p, "drop locker 1 " .. pack.key .. " 0", "far")
local last = Record.encode(p.economy)
f.sim:leave(p.id)
p, inbox = f:join(3, "Nora")
assert(Record.encode(p.economy) == last)
f:visit(p, "motel")
f:action(p, "drop locker 1 " .. pack.key .. " 0", "moved")
assert(Kit.count(p.economy.locker, "water") == 0 and Kit.count(Kit.worn(p.economy, "back"), "water") == 1)
local balances = p.economy
p.resetGranted = true
assert(Game.characters.request(f.sim, p, "reset 32 " .. Holdings.basic(p.state.look) .. " Lea Hafen") == "reset")
p = f.sim.players[p.id]
assert(not Kit.worn(p.economy, "back") and not p.economy.locker and p.economy.cash == balances.cash)
assert(p.economy.bank == balances.bank and p.economy.online == balances.online)
assert(p.economy.revision > balances.revision)

-- A burst of reads is private and bounded. Neither counters nor balances change a public snapshot.
local snapshot = Protocol.snapshot(f.sim, observer)
f.sent = {}
for _ = 1, 50 do f.sim.service:receive(p, "econ view") end
assert(#f.sent == 6 and f.sent[6][2] == "econ busy")
for _, message in ipairs(f.sent) do assert(message[1] == p.id) end
p.economy.cash, p.economy.bank = 1, 0
p.economy.hunger, p.economy.ticks, p.economy.online = 2579, 15, 789
assert(Protocol.snapshot(f.sim, observer) == snapshot)
f:action(p, "view", "ready")
