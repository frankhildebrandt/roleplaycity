local Bags = require("games.linden.economy.bags")
local Cart = require("games.linden.economy.cart")
local Fixture = require("tests.economy.fixture")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.economy.record")
local f = Fixture.new()
local p = f:join(1, "Mira")
local _, outside = f:join(2, "Nils")

local function reject(data, status)
    local before, stored = assert(Record.encode(p.economy)), f.store:read(p.name)
    f:action(p, data, status or "invalid")
    assert(Record.encode(p.economy) == before and f.store:read(p.name) == stored)
end

local cart = {pack = 1, apple = 3, water = 4, bread = 2}
local order = Cart.order("shop", cart, "bank")
assert(order == "cart shop bank 3905 4321")
reject(order, "far")
f:visit(p, "shop")
for _, command in ipairs({"cart shop cash 0 0000", "cart shop cash 125 100", "cart shop cash 125 10000",
    "cart shop cash 125 100x", "cart shop cash 1125 9000", "cart shop cash 5000 0002", "cart shop debt 125 1000",
    "cart shop cash -125 1000", "cart shop cash 125 1000 ", "cart shop cash 125 1000\n"}) do reject(command) end
reject("cart shop cash 0 1000", "price")
reject("cart shop cash 0125 1000", "price")
reject("cart cafe cash 125 001", "far")
reject("cart shop cash 500 4000", "full")
p.economy.bank = 3904
reject(order, "funds")
p.economy.bank = Money.bank
p.state.floor = 1
reject(order, "far")
p.state.floor, p.state.carry = 0, 1
reject(order, "busy")
p.state.carry, f.store.failed = nil, true
reject(order, "error")
assert(not p.economy.pack)
f.store.failed = false
local revision = p.economy.revision
local e = f:action(p, order, "bought")
assert(e.revision == revision + 1 and e.bank == Money.bank - 3905 and e.cash == Money.cash)
assert(e.pocket.water + e.pack.water == 5 and e.pocket.apple + (e.pack.apple or 0) == 3)
assert((e.pocket.bread or 0) + (e.pack.bread or 0) == 3)
assert(Bags.valid(e.pocket, "pocket") and Bags.valid(e.pack, "pack"))
f:action(p, order, "changed", revision)
reject(order, "owned")
assert(not outside.economy)
local saved = assert(Record.encode(e))
f.sim:leave(1)
p = f:join(3, "Mira")
assert(Record.encode(p.economy) == saved)

-- The final pocket variety must be the apple. Only a clear vertical run can receive the water.
p.economy = Record.new()
p.economy.pocket = {pastry = 1, haze = 1, tide = 1}
p.economy.pack = {water = 1, bread = 1, beer = 1, pastry = 1, haze = 1, spark = 1}
f:visit(p, "shop")
reject("cart shop cash 210 1100", "full")
f:action(p, "drop pack 6 pack 10", "moved")
e = f:action(p, Cart.order("shop", {water = 1, apple = 1}, "cash"), "bought")
assert(e.pack.water == 2 and e.pocket.apple == 1 and not e.pocket.water)
reject("cart shop cash 1000 8000", "full")
f:visit(p, "gaengeviertel")
reject("cart gaengeviertel bank 1400 100", "invalid")
f:action(p, "cart gaengeviertel cash 1400 100", "bought")
f:visit(p, "motel")
f:action(p, "cart motel cash 1500 1", "bought")
reject("cart motel cash 1500 1", "owned")
assert(p.economy.locker and not next(p.economy.locker))

-- The four prices match the board in the dining room. All four boxes fit in an empty pocket.
p.economy = Record.new()
p.economy.hunger, p.economy.pocket = 6000, {}
local pizzas = {moewenrot = 1, sturmflut = 1, deichgruen = 1, leuchtfeuer = 1}
local takeout = Cart.order("pizzeria", pizzas, "cash")
assert(takeout == "cart pizzeria cash 4600 1111")
reject(takeout, "far")
f:visit(p, "pizzeria")
reject("cart pizzeria cash 950 0001", "price")
e = f:action(p, takeout, "bought")
assert(e.cash == Money.cash-4600 and Bags.load(e.pocket) == 1885)
for id in pairs(pizzas) do assert(e.pocket[id] == 1) end
reject("cart pizzeria cash 950 1000", "full")
e = f:action(p, "use pocket leuchtfeuer", "used")
assert(e.hunger == 2400 and not e.pocket.leuchtfeuer and e.pocket.moewenrot == 1)
local restored = assert(Record.decode(Record.encode(e)))
assert(restored.pocket.sturmflut == 1 and restored.pocket.deichgruen == 1)

-- Every pull knob dispenses its own stack. Only a paid order at the selected cabinet persists.
p.economy = Record.new()
p.x, p.z = 91.4, 13096.5
local brands = {smokeslate=1, smokeruby=1, smokemist=1, smokecrown=1, smokecut=1, smokespindle=1}
local packs = Cart.order("smokeduty", brands, "bank")
assert(packs == "cart smokeduty bank 4800 111111")
reject(packs, "full")
p.economy.pack = {}
p.economy.bank = 4799
reject(packs, "funds")
p.economy.bank = Money.bank
reject("cart smokeduty bank 1 111111", "price")
reject("cart smokehall bank 4800 111111", "far")
f.store.failed = true
reject(packs, "error")
f.store.failed = false
local before = p.economy.revision
e = f:action(p, packs, "bought")
assert(e.bank == Money.bank - 4800 and e.cash == Money.cash)
f:action(p, packs, "changed", before)
f.sim:leave(p.id)
p = f:join(4, "Mira")
assert(p.economy.bank == Money.bank - 4800)
for id in pairs(brands) do
    assert((p.economy.pocket[id] or 0) + (p.economy.pack[id] or 0) == 1, id)
end
p.x, p.z = 92.4, 13096.5
reject(packs, "far")
