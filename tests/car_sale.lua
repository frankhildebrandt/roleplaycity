-- Selling a private car to a contact: who may, what both sides see, and that money, owner and keys change together or not
-- at all, also if the server dies in between.
local Fixture = require("tests.economy.fixture")
local Condition = require("games.linden.replication.condition")
local Garages = require("games.linden.ownership.garages")
local Ledger = require("games.linden.economy.ledger")
local Locks = require("games.linden.vehicles.locks")
local Money = require("games.linden.economy.money")
local Road = require("games.linden.ownership.road")
local Sale = require("games.linden.ownership.sale")
local Tuning = require("games.linden.vehicles.tuning")
local models = require("games.linden.vehicles.catalog")
local shift = require("tests.shift")

local game = Fixture.new()
local sim = game.sim
local world, deeds = sim.world, sim.world.deeds
local anna, annas = game:join(1, "Anna")
local ben, bens = game:join(2, "Ben")
local carla, carlas = game:join(3, "Carla")
local chief, chiefs = game:join(4, "Mira")
shift(chief, 5)
sim.service.records.units:update()

local function stand(player, x, z)
    player.x, player.z = x, z
    sim.interest:update(player)
    world.occupants:update(player)
end

local function gather()
    local place = Garages.osttor
    for i, player in ipairs({anna, ben, carla}) do stand(player, place.x + 0.5 * i, place.z) end
end

local function befriend(f, a, b)
    f:send(a, "offer " .. b.id)
    f:send(b, "agree " .. a.phone.number)
    assert(a.phone.contacts[b.phone.number] and b.phone.contacts[a.phone.number])
end

gather()
befriend(game, anna, ben)
befriend(game, anna, carla)

-- A tuned, damaged car with two borrowed keys.
local fit = Tuning.decode(models[2], Tuning.stock)
fit.paint, fit.motor = 24, 2
local code = Tuning.encode(fit)
local deed = deeds:issue("Anna:0", 2, code, Condition.sample({energy = 0.5, damage = 0.12, dents = 3}), "osttor")
local plate, cents = deed.plate, 320000
deeds:grant(deed, "Carla:0")
for _, player in ipairs({anna, ben, carla}) do require("games.linden.ownership.service").tell(sim.service, player) end

local function offer(player, buyer, amount, reason)
    local inbox = game.inbox[player.id]
    inbox.cars.reply = nil
    game:send(player, ("deal offer %s %s %s"):format(buyer.phone.number, amount, plate))
    local reply = inbox.cars.reply
    assert((reply and reply.reason) == (reason and assert(inbox.cars.reasons[reason])), tostring(reply and reply.reason))
end

-- Agree to the offer on the screen, to the last one that was there, or to the one with the given id.
local seen
local function accept(player, expected, id)
    local bid = game.inbox[player.id].cars.bid
    seen = id or bid and bid.id or seen
    return game:action(player, "deal " .. seen, expected)
end

local function balances() return anna.economy.bank + ben.economy.bank + carla.economy.bank end

-- Only the owner sells, only a car that stands around unused, and only to a contact within reach.
offer(ben, anna, cents, "rights")
offer(carla, anna, cents, "rights")
offer(anna, ben, "0100", "invalid")
offer(anna, ben, Money.limit + 1, "invalid")
game:send(anna, "deal offer 1")
game:send(anna, "deal steal 1 2 3")
game:send(anna, "deal")
stand(ben, anna.x + 20, anna.z)
offer(anna, ben, cents, "near")
gather()
offer(anna, chief, cents, "contact")
deeds:impound(deed, "parken", false)
offer(anna, ben, cents, "held")
deeds:impound(deed, "flucht", true)
offer(anna, ben, cents, "held")
deeds:impound(deed)
deeds:move(deed, "civic", clock.unix() + 300)
offer(anna, ben, cents, "transit")
deeds:move(deed, "osttor")
Road.bring(world, deed, assert(Road.room(world, Garages.osttor, 2)))
local car = deed.car
car.riders = {[2] = carla}
offer(anna, ben, cents, "driven")
car.riders, car.speed = {}, 2
offer(anna, ben, cents, "driven")
car.speed = 0
assert(not ben.bid and not anna.deal)

-- The buyer sees the car before agreeing. Nobody makes or gets a second offer meanwhile.
offer(anna, ben, cents)
local bid = assert(bens.cars.bid)
assert(bid.plate == plate and bid.cents == cents and bid.spec == models[2] and bid.code == code and not bid.garage)
assert(math.abs(bid.state.damage - 0.12) < 0.001 and math.abs(bid.state.energy - 0.5) < 0.001)
assert(bens.alert.app == "cars" and annas.cars.sale.name == anna.phone.contacts[ben.phone.number].name and not carlas.cars.bid)
offer(anna, carla, cents, "pending")
accept(carla, "gone", bid.id)
accept(ben, "gone", bid.id + 1)

-- The same car for the same price again, but without its motor: agreeing to the first offer does not buy the second one.
game:send(anna, "deal cancel")
Tuning.apply(car, Tuning.stock)
offer(anna, ben, cents)
accept(ben, "gone", bid.id)
assert(ben.bid and bens.cars.bid.code == Tuning.stock)
game:send(anna, "deal cancel")
Tuning.apply(car, code)
offer(anna, ben, cents)

-- Both sides see the name from their own contacts, and a number without a name.
game:send(anna, "deal cancel")
game:send(anna, ("save %s Nachbar"):format(ben.phone.number))
game:send(ben, "forget " .. anna.phone.number)
offer(anna, ben, cents)
assert(annas.cars.sale.name == "Nachbar" and bens.cars.bid.name == anna.number and bens.alert.title == anna.number)

-- Withdrawn, declined, run out, gone or unconscious: both sides hear why, and the old offer no longer counts.
local function ended(reason, act)
    if not ben.bid then offer(anna, ben, cents) end
    act()
    assert(not anna.deal and not ben.bid and not annas.cars.sale and not bens.cars.bid, reason)
    accept(ben, "gone")
end
ended("cancelled", function() game:send(anna, "deal cancel") end)
ended("declined", function() game:send(ben, "deal decline") end)
ended("timeout", function()
    sim.tick = math.ceil((sim.tick + Sale.patience) / 30) * 30
    sim.service:update()
end)
ended("faint", function() sim.service:interrupt(ben) end)
for _, player in ipairs({anna, ben}) do
    ended("cuffs", function()
        player.state.cuffs = 1
        sim.tick = math.ceil((sim.tick + 1) / 30) * 30
        sim.service:update()
        player.state.cuffs = nil
    end)
end
ended("cuffs at the payment", function()
    anna.state.cuffs = 1
    accept(ben, "gone")
    anna.state.cuffs = nil
end)
-- The offer is over in time even if nobody has looked at it since. The contact still has to be there as well.
ended("late", function()
    sim.tick = anna.deal.expires - 30
    accept(ben, "gone")
end)
ended("contact deleted", function()
    game:send(anna, "forget " .. ben.phone.number)
    accept(ben, "gone")
end)
offer(anna, ben, cents, "contact")
game:send(anna, ("save %s Nachbar"):format(ben.phone.number))
for _, pair in ipairs({{anna, ben}, {ben, anna}}) do
    local blocker, other = pair[1], pair[2].phone.number
    ended("contact blocked", function()
        game:send(blocker, ("block %s 1"):format(other))
        accept(ben, "gone")
    end)
    offer(anna, ben, cents, "contact")
    game:send(blocker, ("block %s 0"):format(other))
end
game:send(ben, "forget " .. anna.phone.number)
-- Somebody drives the car away. A bump on the spot does not count.
offer(anna, ben, cents)
car.x = car.x + Sale.nudge - 1
sim.service:update()
assert(ben.bid and bens.cars.bid)
ended("driven away", function()
    car.x = car.x + 2
    accept(ben, "gone")
end)
car.x = car.x - Sale.nudge - 1
ended("damage", function()
    car.damage = 0.3
    accept(ben, "gone")
    car.damage = 0.12
end)
ended("parts", function()
    Tuning.apply(car, Tuning.stock)
    accept(ben, "gone")
    Tuning.apply(car, code)
end)

-- Whatever goes wrong at the payment leaves money, owner and keys alone.
offer(anna, ben, cents)
ben.economy.bank, anna.economy.bank = cents - 1, 1000
local before = balances()
local function unchanged()
    assert(balances() == before and deed.owner == "Anna:0" and deed.keys["Carla:0"] and #deeds.history:of(plate) == 0)
    assert(Locks.holds(car, anna) and not Locks.holds(car, ben))
end
accept(ben, "funds")
unchanged()
ben.economy.bank, before = cents * 2, before + cents + 1
anna.economy.bank, before = Money.limit - cents + 1, before - 1000 + Money.limit - cents + 1
accept(ben, "limit")
unchanged()
anna.economy.bank, before = 1000, before - (Money.limit - cents + 1) + 1000
stand(ben, anna.x + 20, anna.z)
accept(ben, "near")
gather()
car.riders = {[1] = anna}
accept(ben, "driven")
car.riders = {}
deeds:move(deed, "civic", clock.unix() + 300)
accept(ben, "transit")
deeds:move(deed, "osttor")
game.store.failed = true
accept(ben, "error")
game.store.failed = nil
unchanged()
deeds.database = {failed = true, write = function() end}
accept(ben, "error")
deeds.database = nil
unchanged()
assert(#sim.service.slips.list == 0)

-- While the database has not heard of the car yet, nobody can sell it on.
game:send(anna, "deal cancel")
deed.job = {}
offer(anna, ben, cents, "wait")
deed.job = nil
offer(anna, ben, cents)

sim.service.garage.logbook:add({name = "Mira", account = "Mira", role = "Werkstatt", car = car.id, kind = car.kind, driver = "",
                                action = "fit", before = Tuning.stock, after = code, plate = plate})
-- Anna takes her offer back and asks Carla instead. Both agree in the same moment, and Carla even twice.
game:send(anna, "deal cancel")
offer(anna, carla, cents)
carla.economy.bank = cents * 2
before = balances()
game:action(anna, "view", "ready")
game:action(carla, "view", "ready")
accept(ben, "gone")
Ledger.expect(carlas, "0 deal")
accept(carla, "paid")
accept(carla, "gone")
assert(balances() == before and carla.economy.bank == cents and anna.economy.bank == 1000 + cents)
assert(deed.owner == "Carla:0" and not next(deed.keys) and #deeds.history:of(plate) == 1)
assert(Locks.holds(car, carla) and not Locks.holds(car, anna) and not Locks.holds(car, ben))
assert(not annas.cars:find(plate) and carlas.cars:find(plate).mine and #carlas.cars:find(plate).holders == 0)
assert(carlas.cars:awaited(world.vehicles) == car and not annas.cars.sale and annas.alert.title == "Wagen übergeben")
assert(not anna.deal and not carla.bid and #sim.service.slips.list == 0)

-- Plate, parts and damage stay with the car, and the statement of both accounts tells what happened.
assert(deed.plate == plate and car.plate == plate and car.code == code and car.fit.motor == 2)
assert(math.abs(car.damage - 0.12) < 0.001 and car.dents == 3)
assert(annas.ledger[1].amount == cents and carlas.ledger[1].amount == -cents and carlas.ledger[1].text == "Autokauf")
offer(anna, ben, cents, "rights")

assert(sim.service.garage.logbook:of(car, 5)[1], "The workshop forgot the car")

-- A present costs nothing, also with an empty account. Ben had a key from the former owner, which ends as well.
deeds:grant(deed, "Anna:0")
befriend(game, carla, ben)
ben.economy.bank = 0
Road.store(world, deed, "suedhafen")
-- Whoever has a key takes the car out or parks it elsewhere: it no longer stands where Ben saw it.
for _, act in ipairs({
    function() Road.bring(world, deed, assert(Road.room(world, Garages.suedhafen, 2))) end,
    function() Road.store(world, deed, "suedhafen") end,
    function() deeds:move(deed, "westhafen") end,
}) do
    offer(carla, ben, "0")
    act()
    accept(ben, "gone")
    assert(not carla.deal and not ben.bid and deed.owner == "Carla:0" and bens.alert.detail:find("wie gezeigt"))
end
deeds:move(deed, "suedhafen")

-- From here on only the police may hear the real names.
game:send(carla, ("save %s Bruder"):format(ben.phone.number))
game:send(ben, ("save %s Schwester"):format(carla.phone.number))
game.sent = {}
offer(carla, ben, "0")
assert(bens.cars.bid.name == "Schwester" and bens.alert.title == "Schwester")
assert(bens.cars.bid.cents == 0 and bens.cars.bid.garage == "suedhafen" and bens.alert.detail:find("geschenkt"))
accept(ben, "paid")
local heard = 0
for _, entry in ipairs(game.sent) do
    local other = entry[1] == ben.id and carla or entry[1] == carla.id and ben
    if other then
        heard = heard + 1
        assert(not entry[2]:find(other.characterName, 1, true) and not entry[2]:find(other.name, 1, true), entry[2])
    end
end
assert(heard >= 4 and carlas.alert.detail == plate .. " gehört jetzt Bruder")
assert(ben.economy.bank == 0 and carla.economy.bank == cents and deed.owner == "Ben:0" and not next(deed.keys))
assert(bens.cars:find(plate).garage == "suedhafen" and deed.garage == "suedhafen")

-- The police sees the owner of today and when the car changed hands, the latest time first.
game:send(chief, "file cars " .. plate:lower())
local entry = chiefs.files.answers.cars.rows[1]
assert(entry.plate == plate and entry.name == ben.characterName and entry.number == ben.number and entry.role == "owner")
assert(entry.sales == 2)
game:send(chief, "file keepers " .. plate)
local changes = chiefs.files.answers.keepers.rows
assert(#changes == 2 and changes[1].from == carla.characterName and changes[1].to == ben.characterName)
assert(changes[2].from == anna.characterName and math.abs(changes[2].at - clock.unix()) < 60)
game.sent = {}
game:send(anna, "file keepers " .. plate)
assert(#game.sent == 0, "Only the police reads the register")

-- Two people offer something at once, and one person buys while selling.
local other = deeds:issue("Anna:0", 1, Tuning.stock, Condition.new, "osttor")
offer(ben, carla, 500)
game:send(anna, ("deal offer %s 700 %s"):format(carla.phone.number, other.plate))
assert(annas.cars.reply.reason == annas.cars.reasons.pending and carlas.cars.bid.plate == plate)
game:send(anna, ("deal offer %s 700 %s"):format(ben.phone.number, other.plate))
assert(bens.cars.bid.plate == other.plate and bens.cars.sale.plate == plate)
game:send(ben, "deal decline")
assert(not bens.cars.bid and bens.cars.sale and not annas.cars.sale and carla.bid)

-- Somebody who leaves takes the offer along.
sim:leave(ben.id)
assert(not carla.bid and not carlas.cars.bid and deed.owner == "Ben:0")

require("tests.car_sale_crash")(require("tests.car_sale_store"))
