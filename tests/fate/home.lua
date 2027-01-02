-- What a death leaves of a flat: the contract, the keys and the things in the cupboard.
local Bags = require("games.linden.economy.bags")
local Characters = require("games.linden.character.service")
local Holdings = require("tests.holdings")
local Leases = require("games.linden.klint.homes.leases")
local Lineage = require("games.linden.character.lineage")
local Scene = require("tests.fate.scene")
local Stock = require("games.linden.klint.homes.stock")
Stock.all()
local flat, other = Stock.units["slate-mason-6/2a"], Stock.units["slate-mason-6/2b"]
local s = Scene.new()
local f, sim = s.f, s.sim
local leases, tenancy = sim.world.leases, sim.service.tenancy

-- Emil and Nora each rent a flat and have a key to the other one. Something lies in the cupboard of Emil.
local function furnish(emil)
    local own = leases:sign(Lineage.figure(emil), flat, clock.unix())
    local hers = leases:of("Nora:0") or leases:sign("Nora:0", other, clock.unix())
    leases:grant(own, "Nora:0")
    leases:grant(hers, own.tenant)
    local entry = tenancy.cupboards:of("Emil")
    local draft, bag = require("games.linden.economy.record").copy(emil.economy), Bags.copy(entry.bag)
    bag.slots[1] = {id = "salve", count = 2}
    assert(not tenancy.cupboards:book(emil, draft, entry, bag))
    tenancy:tell(emil)
    tenancy:tell(s.helper)
    return hers, f.store:read("&Emil")
end

local function register(player, action)
    player.resetGranted = action == "reset"
    sim.tick = sim.tick + 10
    local answer = Characters.request(sim, player, ("%s 41 %s Mika Ost"):format(action, Holdings.basic(player.state.look)))
    assert(answer == (action == "reset" and "reset" or "saved"), answer)
    s.patient = sim.players[2]
    return s.patient
end

-- The flat is free at once, no key fits any more, and nobody gets at the things.
local function bereaved(hers, player)
    assert(not leases.units[flat.id] and not leases:of(Lineage.figure(player)) and not next(hers.keys))
    assert(leases:of("Nora:0") == hers, "The flat of somebody else stays")
    assert(not tenancy.cupboards:stored(player) and not next(tenancy.cupboards:of("Emil").bag.slots))
    local phone = f.inbox[1].homes
    assert(phone.own.unit == other and #phone.own.holders == 0 and phone.city[flat.id] ~= "locked")
end

local q = s.patient
local hers = furnish(q)
assert(f.inbox[1].homes.own.holders[1] == q.number and f.inbox[1].homes.city[flat.id] ~= "open")
s:shoot(q)
s:consent(q)
assert(q.dead and not leases.tenants["Emil:0"])
bereaved(hers, q)
sim.tick = sim.tick + 10
assert(Characters.request(sim, q, "depart") == "departed")
q = register(sim.players[2], "start")
assert(Lineage.figure(q) == "Emil:1")
bereaved(hers, q)

-- Starting over keeps the flat and the things, also after a death.
local _, things = furnish(q)
q = register(q, "reset")
assert(Lineage.figure(q) == "Emil:2" and leases:of("Emil:2").unit == flat.id and not leases.tenants["Emil:1"])
assert(f.store:read("&Emil") == things and next(tenancy.cupboards:of("Emil").bag.slots))

-- A reset before the death changes nothing about it: the flat of the dead never passes to the next figure.
s:shoot(q)
s:consent(q)
leases:sign("Emil:2", flat, clock.unix())
sim.tick = sim.tick + 10
assert(Characters.request(sim, q, "depart") == "departed")
q = register(sim.players[2], "start")
assert(q.resetUsed and Lineage.figure(q) == "Emil:3")
bereaved(hers, q)

assert(Leases.account("Emil:0") == "Emil" and Leases.account("Emil:12") == "Emil")
