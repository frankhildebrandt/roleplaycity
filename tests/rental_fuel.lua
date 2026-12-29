local Fixture = require("tests.economy.fixture")
local Tariff = require("games.linden.klint.rental.tariff")
local Locations = require("games.linden.klint.rental.locations")
local Stations = require("games.linden.island.stations")
local Assistance = require("games.linden.vehicles.assistance")
local Collision = require("games.linden.vehicles.collision")
local Counter = require("games.linden.vehicles.counter")
local Chassis = require("games.linden.vehicles.chassis")

local function park(fleet, player, car, bay)
    car.x, car.z, car.yaw = bay.x, bay.z, bay.yaw
    car.y = fleet.world:height(car.x, car.z)
    player.x, player.z = Chassis.point(car, car.spec.seatX, car.spec.seatZ)
    assert(not Collision.blocked(fleet, car, car.x, car.y, car.z, car.yaw))
end

-- Follow the normal rental, driver and receipt paths. Nothing should come out of either account.
local function rental(kind)
    local f = Fixture.new()
    local player, inbox = f:join(1, "Nora")
    local fleet, rate = f.sim.world.vehicles, Tariff.rate(kind)
    player.x, player.z = Locations.desk.x, Locations.desk.z
    f:action(player, ("rent %d %d"):format(kind, rate.deposit+rate.daily), "first")
    local car = assert(player.rental)
    assert(inbox.rental == car.id)
    player.x, player.z = Chassis.point(car, -car.spec.halfWidth-0.47, car.spec.seatZ)
    assert(fleet:use(player) and player.state.car == car.id)
    local bank, cash = player.economy.bank, player.economy.cash
    local pump = kind == 3 and "electric" or "fuel"
    local function command(action, price, method)
        return ("service %d %s %d %s"):format(car.id, action, price, method or "card")
    end

    for _, site in ipairs(Stations.klint) do
        park(fleet, player, car, site.bays[pump])
        car.energy = 0.6
        assert(Stations.nearest(car) == site and Assistance.offer(car).price > 0)
        local free = command(pump, 0)
        f:action(player, command(pump, 0, "bank"), "changed")
        car.keeper = nil
        f:action(player, free, "changed")
        car.keeper, player.rental = player, nil
        f:action(player, free, "changed")
        player.rental = car
        if kind == 2 and site == Stations.ironhook then
            f.store.failed = true
            f:action(player, free, "error")
            f.store.failed = false
        end
        assert(car.energy == 0.6)
        local counter = Counter.open({send=function(_, message) f:send(player, message) end}, inbox, car)
        counter:sync(inbox)
        assert(counter.offer.card and counter.offer.price == 0 and counter.offer.detail:find("Conway"))
        counter:press("cash", inbox)
        counter:press("buy", inbox)
        counter:sync(inbox)
        assert(counter.done and car.energy == 1 and player.economy.lease.kind == kind)
        assert(player.economy.bank == bank and player.economy.cash == cash)
        f:action(player, free, "changed")
    end

    park(fleet, player, car, Stations.list[1].bays.service)
    car.damage = 0.5
    local repair = Assistance.offer(car, car.id)
    assert(repair.action == "repair" and not repair.card and repair.price > 0)
    f:action(player, command("repair", repair.price), "changed")
    car.energy = 0
    local help = Assistance.offer(car, car.id)
    assert(help.action == "help" and not help.card and help.price > 0)
    f:action(player, command("help", help.price), "changed")
    assert(car.energy == 0 and car.damage == 0.5)
end

for kind = 2, 4 do rental(kind) end
print("PASS Conway fuel card | petrol, diesel, charging, driver, rollback, repair and callout")
