local Fixture = require("tests.housing.fixture")
local Homes = require("games.linden.housing.homes")
local Access = require("games.linden.housing.access")
local Money = require("games.linden.economy.money")
local Archive = require("engine.archive")
local Profiles = require("engine.profiles")
local disk = require("tests.storage").new()
local f, flat = Fixture.new(disk:open()), Homes[1]
local a, b = f:join(1, "Nora"), f:join(2, "Emil")
local cost, start = flat.price, a.economy.bank

f:send(a, flat, "buy", "far")
f:at(a, -.4, -1.15)
f:at(b, .4, -1.15)
f:send(a, Homes[2], "buy", "funds")
local write = f.store.writeGroup
f.store.writeGroup = function() return false end
f:send(a, flat, "buy", "error")
assert(not f:lease(flat).tenant and a.economy.bank == start)
f.store.writeGroup = write
f:send(a, flat, "buy", "bought")
f:send(b, flat, "buy", "changed", 0)
f:send(b, flat, "sell", "denied")
f:send(a, flat, "extend", "invalid")
f:send(a, flat, "quit", "invalid")
f:send(a, Homes[2], "rent", "single")
assert(a.economy.bank == start-cost and b.economy.bank == start)
Fixture.connect(a, b)
f:send(a, flat, "grant " .. b.number, "granted")
f:at(a, -3.1, -3.05)
f:send(a, flat, "set 1 chair", "placed")
f.service:expire(clock.unix() + 100*Homes.duration)
assert(f:lease(flat).paid == cost and not f:lease(flat).expires)

-- Restart directly from disk. A changed asking price must not change the stored refund.
flat.price = cost+999
local reboot = Fixture.new(disk:open())
local guest = reboot:join(1, "Emil")
local owner = reboot:join(2, "Nora")
assert(owner.economy.bank == start-cost and reboot:lease(flat).items[1] == "chair")
assert(Access.role(reboot.service, guest, flat) == "key")
reboot:leave(owner)
reboot.store.writeGroup = function() return false end
owner = reboot:join(2, "Nora", true)
assert(Access.role(reboot.service, guest, flat) == "occupied")
reboot:at(owner, -.4, -1.15)
reboot:send(owner, Homes[2], "rent", "error")
reboot.store.writeGroup = write
reboot:advance(60)
assert(Access.role(reboot.service, owner, flat) == "owner")
assert(Access.role(reboot.service, guest, flat) == "occupied")
assert(not next(reboot:lease(flat).keys) and reboot:lease(flat).items[1] == "chair")

owner.economy.bank = Money.limit
reboot:send(owner, flat, "sell", "ceiling")
owner.economy.bank = start-cost
local revision = owner.economy.revision
reboot.store.writeGroup = function() return false end
reboot:send(owner, flat, "sell", "error")
assert(owner.economy.bank == start-cost and owner.economy.revision == revision)
assert(reboot:lease(flat).paid == cost)
reboot.store.writeGroup = write
local ticket = reboot:lease(flat).revision
reboot:send(owner, flat, "sell", "sold")
reboot:send(owner, flat, "sell", "changed", ticket)
assert(owner.economy.bank == start and owner.economy.revision == revision+1)
local final = Fixture.new(disk:open())
assert(final:join(3, "Nora").economy.bank == start)
assert(not final:lease(flat).tenant and not next(final:lease(flat).items))
flat.price = cost
disk:close({"Nora", "Emil"})

-- No permanent rights from a partial, contradictory or negative contract.
for _, fields in ipairs({{paid = 0}, {paid = -cost}, {paid = cost, expires = 4}, {paid = false}}) do
    local store = Profiles.temporary(2)
    fields.tenant, fields.revision, fields.keys, fields.items = "Nora-0", 1, {}, {}
    local archive = Archive.new({profiles = {store = store}}, "housing")
    assert(archive:write({homes = {backbord = fields}}))
    assert(not Fixture.new(store).service.leases)
end
print("PASS home ownership | purchase, reset, failed transfers, stored refund and resale")
