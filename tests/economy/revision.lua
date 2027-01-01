local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")

local f = Fixture.new()
local owner, inbox = f:join(1, "Nora")
local sender, second = f:join(2, "Emil")
local _, outside = f:join(3, "Mira")
owner.x, owner.z, sender.x, sender.z = 0, 5, 1, 5
f:send(owner, "offer 2")
f:send(sender, "agree " .. owner.number)
f:action(owner, "bind 3 water", "bound")
local function current()
    assert(inbox.keyRevision == owner.economy.revision)
    assert(not second.keyRevision and not outside.keyRevision and not outside.economy)
end

-- Rejoining restores both the private status chips and the current key assignment.
owner.economy.thirst = math.ceil(Needs.thirst * Needs.warning / 100)
inbox.keyRevision, inbox.conditions = nil, nil
require("games.linden.economy.service").join(f.sim.service, owner)
current()
assert(inbox.conditions.thirst == 1 and not second.conditions and not outside.conditions)
f:action(owner, "quick 3", "used", inbox.keyRevision)
assert(not inbox.conditions and Kit.count(owner.economy.pocket, "water") == 0 and inbox.keyRevision == owner.economy.revision)
f:visit(owner, "shop")
f:action(owner, "buy water cash", "bought")
owner.x, owner.z = 0, 5

-- Receiving money changes the revision without the owner touching the inventory.
local previous, cash = inbox.economy, owner.economy.cash
f:action(sender, "give " .. owner.number .. " 200", "paid")
assert(inbox.economy == previous and owner.economy.cash == cash+200)
current()
owner.economy.online = Money.interval-1
f:advance(1)
assert(inbox.economy == previous and owner.economy.bank == Money.bank+Money.salary)
current()

-- No periodic refresh. Sleep removes access, waking restores only the owner's revision.
f.sent = {}
f:advance(90)
assert(#f.sent == 0)
owner.economy.hunger = Needs.hunger-1
f:advance(1)
assert(inbox.paused and not inbox.keyRevision and not inbox.economy)
f:send(owner, "econ " .. owner.economy.revision .. " quick 3")
assert(not inbox.economy and Kit.count(owner.economy.pocket, "water") == 1)
f:advance(Needs.recovery)
assert(not inbox.paused and not inbox.economy)
current()
f:action(owner, "quick 3", "used", inbox.keyRevision)
assert(Kit.count(owner.economy.pocket, "water") == 0)
current()
for _, packet in ipairs(f.sent) do assert(packet[1] == owner.id) end
