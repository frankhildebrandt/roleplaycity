local Kit = require("tests.luggage")
local Fixture = require("tests.economy.fixture")
local Money = require("games.linden.economy.money")
local Assistance = require("games.linden.vehicles.assistance")
local Counter = require("games.linden.vehicles.counter")
local Chassis = require("games.linden.vehicles.chassis")
local Power = require("games.linden.vehicles.power")
local Stations = require("games.linden.island.stations")
local f = Fixture.new()
local world, fleet = f.sim.world, f.sim.world.vehicles
local player, inbox = f:join(1, "Nora")

local function mount(kind)
    if player.state.car then assert(fleet:leave(player)) end
    for _, car in ipairs(fleet.list) do
        if car.kind == kind then
            player.x, player.z = Chassis.point(car, -car.spec.halfWidth-0.47, car.spec.seatZ)
            assert(fleet:use(player) and player.state.car == car.id)
            return car
        end
    end
    error("Unknown vehicle model " .. kind)
end

local function park(car, lane, index)
    local spot = Stations.list[index or 1].bays[lane]
    car.x, car.z, car.yaw = spot.x, spot.z, spot.yaw
    car.y = world:height(car.x, car.z)
    player.x, player.z = Chassis.point(car, car.spec.seatX, car.spec.seatZ)
end

local function command(car, kind, price, payment)
    return ("service %d %s %d %s"):format(car.id, kind, price, payment or "bank")
end

-- Payment is bound to the stopped driver, live bay, amount and account revision.
local function forecourt()
    f:action(player, "bind 3 water", "bound")
    local car = mount(1)
    f:action(player, "quick 3", "busy", inbox.keyRevision)
    assert(Kit.count(player.economy.pocket, "water") == 1)
    assert(not Assistance.prompt(car))
    assert(Assistance.offer(car).detail:find("Luftlinie"))
    car.energy = 0.6
    local purchase = command(car, "fuel", 3010, "cash")
    f:action(player, purchase, "changed")
    park(car, "electric")
    f:action(player, purchase, "changed")
    assert(Assistance.offer(car).desc:find("Zapfsäule"))
    park(car, "fuel")
    assert(Assistance.prompt(car):find("Tanken"))
    assert(Assistance.offer(car).price == 3010)
    f:action(player, "service 99 fuel 3010 cash", "busy")
    f:action(player, command(car, "fuel", 0), "changed")
    f:action(player, command(car, "fuel", 3010, "other"), "invalid")
    car.speed = 0.01
    f:action(player, purchase, "busy")
    car.speed, f.store.failed = 0, true
    f:action(player, purchase, "error")
    assert(car.energy == 0.6 and player.economy.cash == Money.cash)
    f.store.failed = false
    local revision = player.economy.revision
    f:action(player, purchase, "serviced")
    assert(inbox.keyRevision == player.economy.revision and inbox.keyRevision ~= revision)
    assert(inbox.economy.state.quick[3] == "water" and Kit.count(inbox.economy.state.pocket, "water") == 1)
    f:action(player, purchase, "changed", revision)
    assert(car.energy == 1 and player.economy.cash == Money.cash-3010 and player.economy.bank == Money.bank)
    assert(not Assistance.offer(car).action)
    car.energy = 0.99999
    assert(not Assistance.offer(car).action)
    car.dents, car.damage = 345, 0.4
    park(car, "service")
    local offer = Assistance.offer(car)
    assert(offer.action == "repair" and offer.price > 0)
    car.plate, world.deeds.database = "LH AB 12", {failed = true, write = function() end}
    revision = player.economy.revision
    f:action(player, command(car, "repair", offer.price), "error")
    assert(car.damage == 0.4 and player.economy.revision == revision, "Nobody pays for what a restart would forget")
    car.plate, world.deeds.database = nil, nil
    f:action(player, command(car, "repair", offer.price), "serviced")
    assert(car.dents == 0 and car.damage == 0 and player.economy.bank == Money.bank-offer.price)
end

-- A disabled vehicle cannot be healed by leaving, remounting or requesting a routine repair.
local function roadside()
    local car = mount(4)
    car.energy, car.dents, car.damage = 0, 65535, 1
    assert(fleet:use(player))
    assert(mount(4) == car and car.damage == 1 and car.dents == 65535)
    local beforeX, beforeZ = car.x, car.z
    assert(fleet:step(player, {forward=1}, 0.5) and car.x == beforeX and car.z == beforeZ and car.speed == 0)
    local offer = Assistance.offer(car)
    assert(offer.action == "help" and offer.price > 8500 and offer.desc:find("Diesel"))
    local cmd = command(car, "help", offer.price)
    f:action(player, cmd, "changed", player.economy.revision+1)
    local bank, cash = player.economy.bank, player.economy.cash
    player.economy.cash = 0
    f:action(player, command(car, "help", offer.price, "cash"), "funds")
    player.economy.cash, f.store.failed = cash, true
    f:action(player, cmd, "error")
    assert(car.damage == 1 and car.dents == 65535 and car.energy == 0 and player.economy.bank == bank)
    f.store.failed = false
    f:action(player, cmd, "serviced")
    assert(car.damage == 0 and car.dents == 0 and car.energy == 0.15 and player.economy.bank == bank-offer.price)
    assert(fleet:step(player, {forward=1}, 0.5) and car.speed > 0)
    assert(fleet:step(player, nil, 1) and car.speed == 0)
    car.energy, car.damage, car.dents = 0, 0.6, 9
    local fuelOnly = Assistance.offer(car).price
    assert(fuelOnly == 8500 + math.floor(Power.spec(car).capacity * 0.15 * Stations.prices.diesel + 0.5))
    f:action(player, command(car, "help", fuelOnly), "serviced")
    assert(car.damage == 0.6 and car.dents == 9 and car.energy == 0.15)
end

-- A changed price requires another explicit confirmation, even when the new price is lower.
local function battery()
    local car = mount(3)
    park(car, "electric", 7)
    car.energy = 0
    local sent
    local counter = Counter.open({send=function(_, value) sent = value end}, inbox, car)
    assert(sent == "econ view")
    f:send(player, sent)
    counter:sync(inbox)
    assert(counter.offer.action == "electric" and counter.offer.desc:find("kWh"))
    local price = counter.offer.price
    assert(price == Power.spec(car).capacity * 49)
    counter:press("cash", inbox)
    local cash = player.economy.cash
    counter:press("buy", inbox)
    assert(counter.waiting and sent:find("cash"))
    car.energy = 0.5
    f:send(player, sent)
    counter:sync(inbox)
    assert(not counter.done and counter.note and player.economy.cash == cash)
    counter:press("buy", inbox)
    f:send(player, sent)
    counter:sync(inbox)
    assert(counter.done and car.energy == 1 and player.economy.cash == cash - counter.offer.price)
    assert(not Assistance.offer(mount(12)).action)
end

forecourt()
roadside()
battery()
require("tests.rental_fuel")
print("PASS maintenance | pump, service, flat battery, field rescue, re-entry, stale prices and rollback")
