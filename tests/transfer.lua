-- Have Berth bring a parked car to another car park: the fee, the time on the way and who may ask for it.
local Fixture = require("tests.economy.fixture")
local Condition = require("games.linden.replication.condition")
local Garages = require("games.linden.ownership.garages")
local Ledger = require("games.linden.economy.ledger")
local Lots = require("games.linden.berth.lots")
local Road = require("games.linden.ownership.road")
local Service = require("games.linden.ownership.service")
local Transfer = require("games.linden.berth.transfer")
local Tuning = require("games.linden.vehicles.tuning")

-- The way back costs the same, a longer way more, and the ferry has its price.
local nearby, far = Transfer.quote(Lots.suedhafen, Lots.baudi), Transfer.quote(Lots.suedhafen, Lots.nordkap)
assert(nearby < far and far == Transfer.quote(Lots.nordkap, Lots.suedhafen))
for _, from in ipairs(Lots) do
    for _, to in ipairs(Lots) do
        local cents, minutes = Transfer.quote(from, to)
        assert(from == to or cents % 500 == 0 and cents >= 1500 and cents <= 15000 and minutes >= 3 and minutes <= 15)
    end
end
assert(Transfer.island(Lots.civic) == "Klint" and Transfer.island(Lots.nordkap) == "Lindenholm")

local game = Fixture.new()
local world = game.sim.world
local deeds, now = world.deeds, 1000000
clock.unix = function() return now end
local anna, annas = game:join(1, "Anna")
local ben, bens = game:join(2, "Ben")
local deed = deeds:issue("Anna:0", 2, Tuning.stock, Condition.new, "osttor")
local cents, minutes = Transfer.quote(Garages.osttor, Lots.civic)
local order = ("haul civic %d %s"):format(cents, deed.plate)
anna.economy.bank = cents * 3

-- Nothing is paid unless the driver really sets off.
game:action(anna, "haul civic 100 " .. deed.plate, "changed")
deeds.database = {failed = true, write = function() end}
local before = anna.economy.bank
game:action(anna, order, "error")
deeds.database = nil
assert(anna.economy.bank == before and deed.garage ~= "civic")
game:action(anna, ("haul osttor %d %s"):format(cents, deed.plate), "invalid")
game:action(anna, ("haul paved %d %s"):format(cents, deed.plate), "invalid")
game:action(anna, ("haul civic %d XX 1"):format(cents), "invalid")
game:action(ben, order, "rights")
Road.bring(world, deed, assert(Road.room(world, Garages.osttor, 2)))
game:action(anna, order, "out")
Road.store(world, deed, "osttor")
anna.economy.bank = cents - 1
game:action(anna, order, "funds")
anna.economy.bank = cents * 3
game.store.failed = true
game:action(anna, order, "error")
game.store.failed = nil
assert(anna.economy.bank == cents * 3 and deed.garage == "osttor" and not deed.arrives)

-- On the way the car belongs to its new garage, but nobody gets it yet.
deeds:grant(deed, "Ben:0")
Ledger.expect(annas, "0 " .. order)
assert(game:action(anna, order, "paid").bank == cents * 2)
local entry = assert(bens.cars:find(deed.plate))
assert(entry.garage == "civic" and bens.cars.minutes(entry) == minutes and annas.ledger[1].text == "Überführung")
game:action(anna, order, "invalid")
game:action(ben, ("haul nordkap %d %s"):format(Transfer.quote(Lots.civic, Lots.nordkap), deed.plate), "transit")
ben.x, ben.z = Lots.civic.x, Lots.civic.z
game:send(ben, "cars fetch " .. deed.plate)
assert(bens.cars.reply.reason == bens.cars.reasons.transit and not deed.car)

-- It arrives on time, and everybody with a key hears about it.
now = now + minutes * 60 - 1
Service.update(game.sim.service)
assert(deed.arrives and not annas.alert)
now = now + 1
game.sim.tick = math.ceil(game.sim.tick / 30) * 30 + 30
game.sim.service:update()
assert(not deed.arrives and not next(deeds.hauls) and not annas.cars:find(deed.plate).arrives)
assert(annas.alert.title == "Wagen angekommen" and bens.alert.title == "Wagen angekommen")
game:send(ben, "cars fetch " .. deed.plate)
assert(deed.car and Garages.bay(deed.car) == Lots.civic)
