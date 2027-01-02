local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Cart = require("games.linden.economy.cart")
local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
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
assert(order == "cart shop bank 3905 43210")
reject(order, "far")
f:visit(p, "shop")
for _, command in ipairs({"cart shop cash 0 00000", "cart shop cash 125 1000", "cart shop cash 125 100000",
    "cart shop cash 125 1000x", "cart shop cash 1125 90000", "cart shop debt 125 10000",
    "cart shop cash -125 10000", "cart shop cash 125 10000 ", "cart shop cash 125 10000\n"}) do reject(command) end
reject("cart shop cash 0 10000", "price")
reject("cart shop cash 0125 10000", "price")
reject("cart cafe cash 125 001", "far")
p.economy.bank = 3904
reject(order, "funds")
p.economy.bank = Money.bank
p.state.floor = 1
reject(order, "far")
p.state.floor, p.state.carry = 0, 1
reject(order, "busy")
p.state.carry, f.store.failed = nil, true
reject(order, "error")
assert(not Kit.worn(p.economy, "back"))
f.store.failed = false
local revision = p.economy.revision
local e = f:action(p, order, "bought")
assert(e.revision == revision + 1 and e.bank == Money.bank - 3905 and e.cash == Money.cash)
local pack = Kit.worn(e, "back")
assert(Kit.count(e.pocket, "water") + Kit.count(pack, "water") == 5)
assert(Kit.count(e.pocket, "apple") + Kit.count(pack, "apple") == 3)
assert(Kit.count(e.pocket, "bread") + Kit.count(pack, "bread") == 3 and not Carried.fault(e))
f:action(p, order, "changed", revision)
assert(not outside.economy)
local saved = assert(Record.encode(e))
f.sim:leave(1)
p = f:join(3, "Mira")
assert(Record.encode(p.economy) == saved)

-- A second pack goes into a free hand, a third one into the other. The fourth finds no place.
p.economy = Record.new()
p.economy.pocket = Kit.fill("pocket", {apple = 32})
f:visit(p, "shop")
reject("cart shop cash 85 01000", "full")
p.economy.cash = 20000
e = f:action(p, Cart.order("shop", {pack = 3, water = 2}, "cash"), "bought")
assert(Kit.worn(e, "left").id == "pack" and Kit.worn(e, "right").id == "pack")
assert(Kit.count(Kit.worn(e, "back"), "water") == 2 and not next(Kit.worn(e, "left").slots))
reject("cart shop cash 2500 00010", "full")
f:visit(p, "gaengeviertel")
reject("cart gaengeviertel bank 1400 1000", "invalid")
f:action(p, "cart gaengeviertel cash 1400 1000", "bought")
f:visit(p, "motel")
f:action(p, "cart motel cash 1500 1", "bought")
reject("cart motel cash 1500 1", "owned")
assert(p.economy.locker and not next(p.economy.locker.slots))

-- What ties somebody up is not for the own use and stays in the pocket.
p.economy = Record.new()
p.economy.pocket = Kit.fill("pocket", {rope = 1, ziptie = 2})
for _, id in ipairs({"rope", "ziptie"}) do reject("use " .. Kit.at(p.economy.pocket, id), "tie") end

-- The four prices match the board in the dining room. All four boxes fit in an empty pocket.
p.economy = Record.new()
p.economy.hunger, p.economy.pocket = 6000, Bags.new("pocket")
local pizzas = {moewenrot = 1, sturmflut = 1, deichgruen = 1, leuchtfeuer = 1}
local takeout = Cart.order("pizzeria", pizzas, "cash")
assert(takeout == "cart pizzeria cash 4600 11110")
reject(takeout, "far")
f:visit(p, "pizzeria")
reject("cart pizzeria cash 950 00010", "price")
e = f:action(p, takeout, "bought")
assert(e.cash == Money.cash-4600 and Bags.load(e.pocket) == 1885)
for id in pairs(pizzas) do assert(Kit.count(e.pocket, id) == 1) end
e = f:action(p, "use " .. Kit.at(e.pocket, "leuchtfeuer"), "used")
assert(e.hunger == 2400 and Kit.count(e.pocket, "leuchtfeuer") == 0 and Kit.count(e.pocket, "moewenrot") == 1)
local restored = assert(Record.decode(Record.encode(e)))
assert(Kit.count(restored.pocket, "sturmflut") == 1 and Kit.count(restored.pocket, "deichgruen") == 1)

-- Every pull knob dispenses its own stack. Only a paid order at the selected cabinet persists.
p.economy = Record.new()
p.x, p.z = 91.4, 13096.5
local brands = {smokeslate=1, smokeruby=1, smokemist=1, smokecrown=1, smokecut=1, smokespindle=1}
local packs = Cart.order("smokeduty", brands, "bank")
assert(packs == "cart smokeduty bank 4800 111111")
p.economy.pocket = Kit.fill("pocket", {apple = 31})
reject(packs, "full")
Kit.pack(p.economy)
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
    assert(Kit.count(p.economy.pocket, id) + Kit.count(Kit.worn(p.economy, "back"), id) == 1, id)
end
p.x, p.z = 92.4, 13096.5
reject(packs, "far")
