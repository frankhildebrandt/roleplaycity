local Game = require("games.linden")
local Money = require("games.linden.economy.money")
local Fixture = require("tests.economy.fixture")
local Profiles = require("engine.profiles")
local directory = os.tmpname()
os.remove(directory)
assert(os.ensureDirectory(directory))
local f = Fixture.new(Profiles.new(directory))
local a, one = f:join(1, "Mira")
local b, two = f:join(2, "Emil")
local other, third = f:join(3, "Nora")
a.x, a.z, b.x, b.z = 0, 5, 1, 5
local give = "give " .. b.number .. " 105"
local wire = "wire " .. b.number .. " 200"
f:action(a, give, "contact")
f:action(a, "give " .. a.number .. " 1", "contact")
f:send(a, "offer 2")
f:send(b, "agree " .. a.number)
assert(one.contacts[b.number] and two.contacts[a.number])
f:action(a, wire, "far")
a.z, b.z = -1.35, 1.35
a.x, b.x = 0, 0
f:action(a, give, "near")
a.z, b.z = 1, 8
f:action(a, give, "near")
a.z, b.z, b.x = 5, 5, 1
b.state.floor = 1
f:action(a, give, "near")
b.state.floor = 0
f:action(a, "give " .. b.number .. " 0", "invalid")
f:action(a, "give " .. b.number .. " 100000000", "invalid")
f:action(a, "give " .. b.number .. " " .. (Money.cash+1), "funds")
local previous = a.economy.revision
local replace = os.replace
os.replace = function() return false end
f:action(a, give, "error")
os.replace = replace
assert(a.economy.cash == Money.cash and b.economy.cash == Money.cash and not two.credit)
assert(a.economy.revision == previous)
f.sent = {}
f:action(a, give, "paid")
assert(#f.sent == 2 and f.sent[1][1] == b.id and f.sent[1][2] == "econ credit cash 105 " .. a.number)
assert(f.sent[2][1] == a.id and two.credit.amount == 105 and two.credit.kind == "cash")
assert(not two.economy and not third.credit and not third.economy)
f:action(a, give, "changed", previous)
assert(a.economy.cash == Money.cash - 105 and b.economy.cash == Money.cash + 105)
f:visit(a, "shop")
f:action(a, wire, "paid")
assert(a.economy.bank == Money.bank - 200 and b.economy.bank == Money.bank + 200)
assert(two.credit.kind == "bank" and two.credit.amount == 200 and not third.credit)

-- Read both committed profiles without an orderly flush. Neither payment may replay after reconnecting.
local reboot = Fixture.new(Profiles.new(directory))
local left = reboot:join(1, a.name)
local right = reboot:join(2, b.name)
assert(left.economy.bank == a.economy.bank and right.economy.bank == b.economy.bank)
assert(left.economy.cash == a.economy.cash and right.economy.cash == b.economy.cash)
reboot:action(left, wire, "changed", previous + 1)

local save = Game.profile.encode(other)
f.sim:leave(b.id)
local replacement = f:join(b.id, "Ria")
assert(replacement.number ~= b.number)
f:action(a, wire, "contact")
assert(replacement.economy.cash == Money.cash and replacement.economy.bank == Money.bank)
assert(Game.profile.encode(other) == save)
assert(f.sim:flush())
for _, name in ipairs({a.name, b.name, other.name, replacement.name}) do assert(os.remove(f.store:path(name))) end
os.remove(directory)
