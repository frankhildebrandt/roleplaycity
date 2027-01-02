-- Buying, fetching and lending private cars, from the counter of a dealer to the lock of the car.
local Fixture = require("tests.economy.fixture")
local Dealers = require("games.linden.ownership.dealers")
local Garages = require("games.linden.ownership.garages")
local Registration = require("games.linden.vehicles.registration")
local Locks = require("games.linden.vehicles.locks")
local Roster = require("games.linden.jobs.roster")
local models = require("games.linden.vehicles.catalog")

local game = Fixture.new()
local sim = game.sim
local world, fleet = sim.world, sim.world.vehicles
local anna, annas = game:join(1, "Anna")
local ben, bens = game:join(2, "Ben")
local dealer = Dealers.osttor

local function rich(player, cents) player.economy.bank = cents end

local function stand(player, place)
    player.x, player.z = place.x, place.z
    sim.interest:update(player)
    world.occupants:update(player)
end

local function refused(player, message, reason)
    local inbox = game.inbox[player.id]
    inbox.cars.reply = nil
    game:send(player, message)
    local reply = assert(inbox.cars.reply, message)
    assert(reply.reason == (reason and inbox.cars.reasons[reason]), message .. ": " .. tostring(reply.reason))
end

-- Every dealer is reachable on foot, has a price for its whole stock and a free bay for each model.
local Fleet = require("games.linden.admin.fleet")
for _, place in ipairs(Dealers) do
    assert(not world:blocked(place.x, place.z, sim.game.radius), place.id)
    stand(anna, place)
    assert(Garages.at(anna) == place, place.id)
    for _, kind in ipairs(place.stock) do
        assert(Dealers.price(place, kind) > 0)
        for i, bay in ipairs(place.bays) do assert(Fleet.clear(world, kind, bay), place.id .. " " .. i .. " " .. models[kind].name) end
    end
end

-- No money leaves the account unless the car really arrives.
local kind, price = 1, Dealers.price(dealer, 1)
local order = ("car osttor %d 33 %d"):format(kind, price)
rich(anna, price * 20)
anna.x = dealer.x + 30
game:action(anna, order, "far")
stand(anna, dealer)
game:action(anna, ("car osttor %d 33 %d"):format(kind, price - 1), "changed")
game:action(anna, "car osttor 16 33 100", "invalid")
game:action(anna, "car osttor 1 999 " .. price, "invalid")
rich(anna, price - 1)
game:action(anna, order, "funds")
rich(anna, price * 20)
game.store.failed = true
game:action(anna, order, "error")
game.store.failed = nil
-- A restart would forget a car that the database has never heard of.
world.deeds.database = {failed = true, write = function() end}
game:action(anna, order, "error")
world.deeds.database = nil
assert(anna.economy.bank == price * 20 and not next(world.deeds.plates) and not next(world.deeds.road))

game:action(anna, "view", "ready")
require("games.linden.economy.ledger").expect(annas, anna.economy.revision .. " " .. order)
local state = game:action(anna, order, "delivered")
assert(state.bank == price * 19 and annas.ledger[1].text == "Autokauf" and annas.ledger[1].amount == -price)
local entry = annas.cars.list[1]
local car = fleet.list[entry.car]
assert(#annas.cars.list == 1 and entry.mine and entry.plate == car.plate and car.fit.paint == 33)
assert(annas.cars:awaited(fleet) == car and annas.cars.keys[car.plate] and Registration.valid(car.plate))
assert(#car.plate <= Registration.longest and Registration.read(car) == car.plate)

-- Only a key opens the car, and taking the wheel never passes it on.
assert(Locks.holds(car, anna) and not Locks.holds(car, ben))
local function beside(player)
    local door = require("games.linden.vehicles.seating").door(car, 1)
    local x, z = require("games.linden.vehicles.chassis").point(car, door.x + 0.5 * door.side, door.z)
    stand(player, {x = x, z = z})
end
beside(ben)
assert(not fleet:nearest(ben), "A stranger must not take the wheel")
beside(anna)
local near, seat = fleet:nearest(anna)
assert(near == car and seat == 1)

-- Keys change hands in person, between contacts.
local number = ben.phone.number
refused(anna, "cars lend " .. number .. " " .. car.plate, "contact")
game:send(anna, "offer 2")
game:send(ben, "agree " .. anna.phone.number)
ben.x = anna.x + 20
refused(anna, "cars lend " .. number .. " " .. car.plate, "near")
stand(anna, dealer)
stand(ben, {x = dealer.x + 1, z = dealer.z})
refused(ben, "cars lend " .. anna.phone.number .. " " .. car.plate, "rights")
refused(ben, "cars fetch " .. car.plate, "rights")
refused(anna, "cars lend " .. number .. " " .. car.plate)
assert(Locks.holds(car, ben) and bens.cars.keys[car.plate] and not bens.cars.list[1].mine and #bens.cars.list[1].holders == 0)
assert(annas.cars.list[1].holders[1] == number and bens.alert.app == "cars")

-- The owner hears the number of whoever has a key, never the real name. What the phone shows comes from the own contacts.
local Phonebook = require("games.linden.social.phonebook")
game:send(anna, ("save %s Nachbar"):format(number))
assert(Phonebook.person(annas, annas.cars.list[1].holders[1]).name == "Nachbar")
game:send(anna, "forget " .. number)
game.sent = {}
require("games.linden.ownership.service").tell(sim.service, anna)
assert(#game.sent == 1 and game.sent[1][2]:find("\t" .. number, 1, true))
for _, name in ipairs({ben.characterName, ben.name}) do assert(not game.sent[1][2]:find(name, 1, true), game.sent[1][2]) end
assert(Phonebook.person(annas, number).name == number and Phonebook.person({contacts = {}}, number).name == number)
game:send(anna, ("save %s Nachbar"):format(number))
refused(ben, "cars fetch " .. car.plate, "out")
refused(anna, "cars recall " .. number .. " " .. car.plate)
assert(not Locks.holds(car, ben) and #bens.cars.list == 0 and #annas.cars.list[1].holders == 0)
refused(anna, "cars recall " .. number .. " " .. car.plate, "gone")
refused(anna, "cars lend " .. number .. " " .. car.plate)

-- The end of the server writes down what a car on the road is like.
local energetic, held = car.energy, world.deeds.road[car]
car.energy = car.energy * 0.9
local stale = held.condition
sim.service:flush()
assert(held.condition ~= stale)
car.energy = energetic
sim.service:flush()

-- A car that nobody looks after makes room for the next customer and keeps its state.
local Tuning = require("games.linden.vehicles.tuning")
car.energy = car.energy * 0.5
local energy = car.energy
local fit = Tuning.decode(car.spec, car.code)
fit.height = -20
Tuning.apply(car, Tuning.encode(fit))
local first = car.plate
for _ = 2, #dealer.bays do game:action(anna, order, "delivered") end
game:action(anna, order, "full")
assert(#annas.cars.list == #dealer.bays)
stand(anna, Dealers.blackwater)
stand(ben, Dealers.blackwater)
rich(ben, price * 5)
local away = game:join(3, "Carla")
rich(away, price * 5)
stand(away, dealer)
game:action(away, order, "delivered")
assert(not annas.cars:find(first).car and not world.deeds.plates[first].car and fleet.list[car.id] ~= car)
refused(anna, "cars fetch " .. first, "far")
stand(ben, dealer)
refused(ben, "cars fetch " .. first)
car = fleet.list[bens.cars:find(first).car]
assert(car.plate == first and math.abs(car.energy - energy) < 0.01 and car.fit.height == -20 and car.fit.paint == 33)
assert(bens.cars.handover == first and annas.cars:find(first).car == car.id)

-- A damaged message changes nothing.
for _, text in ipairs({"cars", "cars fetch", "cars fetch XX 1", "cars lend 1 " .. first, "cars steal " .. first}) do
    game:send(anna, text)
end

-- A used car shows its past.
stand(anna, Dealers.chain)
local cheap = Dealers.price(Dealers.chain, 1)
assert(cheap < price)
rich(anna, cheap)
game:action(anna, "car chain 1 2 " .. cheap, "delivered")
local used = fleet.list[annas.cars:find(annas.cars.handover).car]
assert(used.dirt > 0 and used.energy < car.energy)

-- A new figure keeps the cars of its account but not the borrowed keys.
local deeds = world.deeds
local before, after = Roster.figure(anna), "Anna:1"
local owned = #annas.cars.list
deeds:inherit(before, after)
assert(#deeds:of(before) == 0 and #deeds:of(after) == owned)
deeds:inherit(Roster.figure(ben), "Ben:1")
assert(#deeds:of("Ben:1") == 0)

-- The plates reach every client, and a number that returns to the pool loses its plate.
local Replication = require("games.linden.replication.plates")
local sender = {fleet = fleet, plates = {}}
local changes, all = Replication.diff(sender, true)
assert(#changes == 1 and changes[1] == all[1] and not Replication.diff(sender, false)[1])
local copy = {cars = {}}
for id, real in pairs(fleet.list) do copy.cars[id] = {id = id, temporary = real.temporary} end
assert(Replication.receive(copy, all[1]))
for id, real in pairs(fleet.list) do assert(copy.cars[id].plate == real.plate) end
car.plate = nil
Replication.receive(copy, Replication.diff(sender, false)[1])
assert(not copy.cars[car.id].plate)
