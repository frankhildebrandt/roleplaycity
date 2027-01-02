-- What a death leaves of a flat, a garage and a container: the contracts, the keys, the things in the cupboards and on the
-- shelves, and the car behind the door.
local Bags = require("games.linden.economy.bags")
local Boxes = require("games.linden.tenancy.boxes")
local Characters = require("games.linden.character.service")
local Condition = require("games.linden.replication.condition")
local Containers = require("games.linden.tenancy.containers")
local Garages = require("games.linden.ownership.garages")
local Holdings = require("tests.holdings")
local Leases = require("games.linden.klint.homes.leases")
local Lineage = require("games.linden.character.lineage")
local Record = require("games.linden.economy.record")
local Scene = require("tests.fate.scene")
local Shelter = require("games.linden.ownership.shelter")
local Stock = require("games.linden.klint.homes.stock")
Stock.all()
local Tuning = require("games.linden.vehicles.tuning")
local flat, other = Stock.units["slate-mason-6/2a"], Stock.units["slate-mason-6/2b"]
local s = Scene.new()
local f, sim = s.f, s.sim
local leases, tenancy, firearms = sim.world.leases, sim.service.tenancy, sim.service.police.firearms
local garage, container = Boxes[1].units[1], Containers[1].units[1]

local function cupboard() return tenancy.cupboards:of("Emil", flat.id, "kitchen1") end

-- Emil and Nora each rent a flat and have a key to the other one. A salve and a pistol lie in the cupboard of Emil.
local function furnish(emil)
    local own = leases:sign(Lineage.figure(emil), flat, clock.unix())
    local hers = leases:of("Nora:0", other.id) or leases:sign("Nora:0", other, clock.unix())
    leases:grant(own, "Nora:0")
    leases:grant(hers, own.tenant)
    local entry = cupboard()
    local draft, bag, pistol = Record.copy(emil.economy), Bags.copy(entry.bag), Bags.article("pistol")
    emil.economy = Record.copy(draft)
    assert(not Bags.stow(emil.economy.pocket, pistol))
    local arms = firearms:entries(emil, emil.economy)
    bag.slots[1], bag.slots[2] = {id = "salve", count = 2}, pistol
    assert(not tenancy.cupboards:book(emil, draft, entry, bag))
    firearms:hand(emil, arms, bag)
    tenancy:tell(emil)
    tenancy:tell(s.helper)
    return hers, f.store:read("&Emil"), arms[pistol]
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
    assert(not leases.units[flat.id] and not leases.tenants[Lineage.figure(player)] and not next(hers.keys))
    assert(leases:of("Nora:0", other.id) == hers, "The flat of somebody else stays")
    assert(#tenancy.cupboards:waiting("Emil") == 0 and not next(cupboard().bag.slots))
    local phone = f.inbox[1].homes
    assert(#phone:contracts() == 1 and phone.keys[other.id].mine and #phone.keys[other.id].holders == 0 and phone.city[flat.id] ~= "locked")
end

local q = s.patient
local hers, _, pistol = furnish(q)
local number, place = q.number, cupboard().bag.key
assert(f.inbox[1].homes.keys[other.id].holders[1] == q.number and f.inbox[1].homes.city[flat.id] ~= "open")
-- Emil also rents a garage with his car behind the door and a container. Things lie on the shelves of both.
local deeds = sim.world.deeds
for _, unit in ipairs({garage, container}) do
    leases:grant(leases:sign("Emil:0", unit, clock.unix()), "Nora:0")
    local entry = tenancy.cupboards:of("Emil", unit.id, unit.category .. "2")
    local bag = Bags.copy(entry.bag)
    bag.slots[1] = {id = "salve", count = 1}
    assert(not tenancy.cupboards:book(q, Record.copy(q.economy), entry, bag))
end
require("games.linden.tenancy.shutters").follow(sim.world, garage)
local deed = deeds:issue("Emil:0", 1, Tuning.stock, Condition.new, garage.id)
deeds:grant(deed, "Nora:0")
Shelter.update(sim.service)
assert(deed.garage == garage.id and not sim.world.open[garage.door])
local estate, kept = f.store:read("&Emil"), nil
local archive = f.store.archive
function f.store:archive(name, label)
    if name == "&Emil" and label:match("^dead%-%d+$") then kept = self:read(name) end
    return archive(self, name, label)
end
s:shoot(q)
s:consent(q)
assert(q.dead and not leases.tenants["Emil:0"])
-- The garage opens, and its car waits at the closest car park. It still belongs to the dead, and nobody has a key.
Shelter.update(sim.service)
assert(not leases.units[garage.id] and not leases.units[container.id] and sim.world.open[garage.door])
assert(deeds.plates[deed.plate] == deed and deed.owner == "Emil:0" and not next(deed.keys) and not deed.car)
assert(Garages[deed.garage].place == "Lindenholm" and deed.garage ~= garage.id)
-- Everything that lay in all of the places is kept in one file of the dead.
assert(not f.store:read("&Emil") and estate:find(garage.id .. " garage2", 1, true) and estate:find(container.id .. " container2", 1, true))
assert(kept == estate, "The things of the dead are lost")
bereaved(hers, q)
sim.tick = sim.tick + 10
assert(Characters.request(sim, q, "depart") == "departed")
q = register(sim.players[2], "start")
assert(Lineage.figure(q) == "Emil:1")
bereaved(hers, q)
assert(firearms.bySerial[pistol.serial] == pistol and pistol.owner == number and pistol.bag == place)
assert(pistol.state == firearms.laid and #firearms:of(q.number) == 0, "The weapon still belongs to the dead")

-- Starting over keeps the flat and the things, also after a death.
local _, things, second = furnish(q)
q = register(q, "reset")
assert(Lineage.figure(q) == "Emil:2" and leases:of("Emil:2", flat.id) and not leases.tenants["Emil:1"])
assert(f.store:read("&Emil") == things and next(cupboard().bag.slots))
assert(firearms.bySerial[second.serial] == second and not second.owner and pistol.owner == number)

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
