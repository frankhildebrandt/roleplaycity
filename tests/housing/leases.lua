local Fixture = require("tests.housing.fixture")
local Homes = require("games.linden.housing.homes")
local Money = require("games.linden.economy.money")
local Access = require("games.linden.housing.access")
local identity = require("games.linden.life.identity")
local Profiles = require("engine.profiles")
local Archive = require("engine.archive")
local now, previous = 1800000000, clock.unix
clock.unix = function() return now end

local f, flat = Fixture.new(), Homes[1]
local owner, other = f:join(1, "Nora"), f:join(2, "Emil")
f:send(owner, flat, "rent", "far")
f:at(owner, -1.3, .7)
f:send(owner, flat, "rent", "far")
f:at(owner, -.4, -1.15)
f:at(other, .4, -1.15)
owner.state.floor = 1
f:send(owner, flat, "rent", "far")
owner.state.floor = 0
owner.economy.bank = flat.rent-1
f:send(owner, flat, "rent", "funds")
owner.economy.bank = Money.bank
local revision = owner.economy.revision
local write = f.store.writeGroup
f.store.writeGroup = function() return false end
f:send(owner, flat, "rent", "error")
assert(owner.economy.bank == Money.bank and owner.economy.revision == revision)
assert(not f:lease(flat).tenant and not f.store:readRecord("housing/homes"))
f.store.writeGroup = write
f:send(owner, flat, "rent", "rented")
assert(owner.economy.bank == Money.bank-flat.rent and owner.economy.revision == revision+1)
assert(owner.economy.cash == Money.cash and f:lease(flat).expires == now+Homes.duration)
f:send(other, flat, "rent", "changed", 0)
f:send(other, flat, "rent", "taken")
f:send(owner, flat, "rent", "changed", 0)
f:send(owner, Homes[2], "rent", "single")
f:send(other, flat, "extend", "denied")
f:send(other, flat, "quit", "denied")
assert(other.economy.bank == Money.bank and owner.economy.bank == Money.bank-flat.rent)
f:send(owner, flat, "extend", "extended")
f:send(owner, flat, "extend", "changed", 1)
assert(f:lease(flat).expires == now+2*Homes.duration and owner.economy.bank == Money.bank-2*flat.rent)
f:send(owner, flat, "grant " .. other.number, "contact")
Fixture.connect(owner, other)
other.contacts[owner.number] = nil
f:send(owner, flat, "grant " .. other.number, "contact")
Fixture.connect(owner, other)
f:send(owner, flat, "grant " .. other.number, "granted")
f:send(owner, flat, "grant " .. other.number, "duplicate")
local ticket = f:lease(flat).keys[identity(other)].ticket
f:send(other, flat, "revoke " .. ticket, "denied")
f:send(other, flat, "grant " .. owner.number, "denied")
f:send(owner, flat, "set 1 chair", "inside")
f:at(owner, -3.1, -3.05)
f:send(owner, flat, "set 1 chair", "placed")
f:send(owner, flat, "set 2 music", "placed")
f:send(owner, flat, "set 3 lamp", "placed")

-- Reboot straight from the archive and profile bytes, with no clean disconnect or autosave.
local reboot = Fixture.new(f.store)
local tenant, key = reboot:join(3, owner.name), reboot:join(1, other.name)
assert(tenant.economy.bank == owner.economy.bank and tenant.economy.revision == owner.economy.revision)
assert(Access.role(reboot.service, tenant, flat) == "owner" and Access.role(reboot.service, key, flat) == "key")
assert(#reboot.world.dynamic.moved == 4 and reboot:lease(flat).items[2] == "music")
reboot:leave(key)
local reuse = reboot:join(1, "Mira")
assert(Access.role(reboot.service, reuse, flat) == "occupied")
reboot:send(tenant, flat, "revoke 1000", "missing")
reboot:send(tenant, flat, "revoke " .. ticket, "revoked")
key = reboot:join(2, other.name)
assert(Access.role(reboot.service, key, flat) == "occupied")
Fixture.connect(tenant, key)
reboot:send(tenant, flat, "grant " .. key.number, "granted")
reboot:send(tenant, flat, "revoke " .. ticket, "missing")
reboot:leave(key)
key = reboot:join(2, other.name, true)
assert(Access.role(reboot.service, key, flat) == "occupied" and not next(reboot:lease(flat).keys))
reboot:leave(tenant)
local publish = reboot.store.writeGroup
reboot.store.writeGroup = function() return false end
tenant = reboot:join(3, owner.name, true)
assert(Access.role(reboot.service, tenant, flat) == "occupied" and reboot.service.retired[identity(owner)])
reboot.store.writeGroup = publish
reboot:advance(60)
assert(Access.role(reboot.service, tenant, flat) == "free" and #reboot.world.dynamic.moved == 0)
assert(not next(reboot.service.retired) and not Fixture.new(reboot.store):lease(flat).tenant)

-- Simultaneous leases use the four exact posted prices, including the more expensive rear house.
local names = {"Nora", "Emil", "Mira", "Paul"}
local prices = {46500, 64500, 94000, 138000}
local all = Fixture.new()
for i, home in ipairs(Homes) do
    local p = all:join(i, names[i])
    all:at(p, home.door.x*.63, home.door.z)
    all:send(p, home, "rent", "rented")
    assert(p.economy.bank == Money.bank-prices[i] and all:lease(home).tenant == identity(p))
end
now = now+Homes.duration
all:advance(60)
local expired = Fixture.new(all.store)
for i, home in ipairs(Homes) do
    assert(not all:lease(home).tenant and not expired:lease(home).tenant)
    assert(all.sim.players[i].economy.bank == Money.bank-prices[i])
end
clock.unix = previous

-- Both read errors and well-encoded but invalid contracts fail closed without an attempted write.
for _, bad in ipairs({"error", "bytes", "contract"}) do
    local store = Profiles.temporary(8)
    if bad == "error" then store.readRecord = function() return nil, "error" end
    elseif bad == "bytes" then store.readRecord = function() return "broken" end
    else
        local archive = Archive.new({profiles = {store = store}}, "housing")
        assert(archive:write({homes = {backbord = {revision = 2, tenant = "unknown"}}}))
    end
    store.writeGroup = function() error("Unexpected write after a damaged read") end
    local broken = Fixture.new(store)
    local p = broken:join(1, "Nora")
    broken:at(p, -.8, -1)
    broken:send(p, flat, "rent", "error", 0)
    assert(not broken.service.leases and p.economy.bank == Money.bank)
    assert(Access.restricted(broken.service, p, flat))
end
print("PASS housing leases, atomic debit, replay protection, grants, reset, expiry and damaged reads")
