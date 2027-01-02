-- Room for things: several contracts at once, a store of its own in every cupboard, and the garages and containers with
-- their doors, shelves and cars.
local Fixture = require("tests.economy.fixture")
local Bags = require("games.linden.economy.bags")
local Boxes = require("games.linden.tenancy.boxes")
local Chassis = require("games.linden.vehicles.chassis")
local Containers = require("games.linden.tenancy.containers")
local Cupboard = require("games.linden.tenancy.cupboard")
local Dealers = require("games.linden.ownership.dealers")
local Fleet = require("games.linden.admin.fleet")
local Game = require("games.linden")
local Garages = require("games.linden.ownership.garages")
local Leases = require("games.linden.klint.homes.leases")
local Record = require("games.linden.economy.record")
local Road = require("games.linden.ownership.road")
local Service = require("games.linden.service")
local Shelter = require("games.linden.ownership.shelter")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local Units = require("games.linden.tenancy.units")
local models = require("games.linden.vehicles.catalog")
local rent = require("games.linden.tenancy.rent").quote
local settle = require("games.linden.tenancy.threshold")
local radius = Game.radius
Stock.all()

local real, ahead = clock.unix, 0
clock.unix = function() return real() + ahead end
local game = Fixture.new()
local sim, world, store = game.sim, game.sim.world, game.store
local service = sim.service.tenancy
local anna, annas = game:join(1, "Anna")
local ben, bens = game:join(2, "Ben")

local function stand(player, x, z, floor)
    player.x, player.z, player.state.floor, player.state.activity = x, z, floor or 0, nil
    sim.interest:update(player)
    world.occupants:update(player)
end

local function use(player) return Game.action(world, player, sim.players, "use") end

local function second()
    service:update()
    Shelter.update(sim.service)
end

local function pay(player, verb, unit, status)
    return game:action(player, ("home %d %s %s"):format(rent(unit), verb, unit.id), status or "paid")
end

local function give(player, id)
    local draft = Record.copy(player.economy)
    assert(not Bags.stow(draft.pocket, Bags.article(id)))
    player.economy = draft
end

local function slotOf(bag, id)
    for slot, thing in pairs(bag.slots) do if thing.id == id then return slot end end
end

-- Look into the store with this number in front of somebody.
local function look(player, number, status)
    return game:action(player, "view cupboard-" .. number, status or "ready").ground
end

local function full(player)
    local state = game.inbox[player.id].economy.state
    return state.revision .. "." .. state.groundRevision
end

local function put(player, number, id, status)
    give(player, id)
    local bag = look(player, number)
    game:action(player, ("drop pocket %d %s 0"):format(slotOf(player.economy.pocket, id), bag.key), status or "moved", full(player))
    return bag.key
end

local function take(player, number, id)
    local bag = look(player, number)
    game:action(player, ("drop %s %d pocket 0"):format(bag.key, slotOf(bag, id)), "moved", full(player))
end

-- Every unit has an id of its own that fits into a message, a name and a price, also those that new houses add.
local seen, count = {}, 0
for _, houses in ipairs({Stock.all(), Units.stores}) do
    for _, b in ipairs(houses) do
        for _, unit in ipairs(b.units) do
            assert(not seen[unit.id] and Units.get(unit.id) == unit, unit.id)
            assert(#unit.id <= 48 and unit.id:match("^[%w/_%-]+$") and #Units.name(unit) > 4 and rent(unit) % 500 == 0, unit.id)
            seen[unit.id], count = true, count + 1
        end
    end
end

-- People reach the door of every container, and only the closed ones are for rent.
local boxes = 0
for _, unit in ipairs(Containers[1].units) do
    stand(anna, unit.x + .6*unit.nx, unit.z)
    assert(not world:blocked(anna.x, anna.z, radius) and Units.at(world, anna) == unit, unit.id)
    local found, place = Cupboard.near(world, anna)
    assert(found == unit and place == "container" and #Cupboard.parts(unit, place) == 4, unit.id)
    stand(anna, unit.x + 1.8*unit.nx, unit.z)
    assert(not Units.at(world, anna), unit.id)
end

-- Everything a dealer sells to drive at home. Trucks and buses are too big.
local sold, known = {}, {}
for _, place in ipairs(Dealers) do
    for _, kind in ipairs(place.stock) do
        if not known[kind] and models[kind].halfLength < 3 then known[kind], sold[#sold + 1] = true, kind end
    end
end

-- A free garage stands open, has room for a car, and its door and its shelves never compete for the same key.
Boxes.each(function(unit)
    boxes = boxes + 1
    assert(world.open[unit.door], unit.id)
    for _, v in ipairs({1, -1, -1.9}) do
        local x, z = Boxes.point(unit, 1.4, v)
        stand(anna, x, z)
        assert(not world:blocked(x, z, radius) and Units.at(world, anna) == unit, unit.id .. " " .. v)
        assert(not Cupboard.near(world, anna), unit.id .. " " .. v)
    end
    stand(anna, Boxes.point(unit, 1.4, -3))
    assert(not world:blocked(anna.x, anna.z, radius), unit.id)
    local found, place = Cupboard.near(world, anna)
    assert(found == unit and place == "garage", unit.id)
    assert(not use(anna))
    stand(anna, 0, 0)
    for _, kind in ipairs(sold) do assert(Fleet.clear(world, kind, unit.bay), unit.id .. " has no room for " .. models[kind].name) end
    assert(Garages[unit.id].name == Units.name(unit), unit.id)
    assert(math.abs(unit.bay.yaw) <= math.pi and math.abs(math.cos(unit.bay.yaw - unit.yaw) + 1) < 1e-9, unit.id)
end)
print(("%d units, %d of them garages and %d containers"):format(count, boxes, #Containers[1].units))

-- Every cupboard of a flat is a store of its own. No two in a flat share a name, and everybody reaches each one.
local fronts, most, stores = 0, 0, {}
for _, b in ipairs(Stock.all()) do
    for _, unit in ipairs(b.units) do
        local places, number = {}, 0
        for floor, plan in pairs(b.plans) do
            for _, front in ipairs(plan and Cupboard.fronts(Storeys.get(world.objects, b, floor)) or {}) do
                if front.unit == unit then assert(not places[front.place], unit.id .. " " .. front.place) places[front.place] = true end
            end
        end
        for place in pairs(places) do
            number = number + 1
            assert(place:match("^%l+%d+$") and Cupboard.has(world.objects, unit, place), unit.id .. " " .. place)
        end
        assert(number > 0 and not Cupboard.has(world.objects, unit, "kitchen9"), unit.id)
        stores[unit] = places
        fronts, most = fronts + number, math.max(most, number)
    end
end
print(("%d cupboards, at most %d in a flat"):format(fronts, most))

-- Stand in front of one place of a flat.
local function front(player, unit, place)
    for floor, plan in pairs(unit.building.plans) do
        for _, item in ipairs(plan and Cupboard.fronts(Storeys.get(world.objects, unit.building, floor)) or {}) do
            if item.unit == unit and item.place == place then
                stand(player, item.x + .45*item.nx, item.z + .45*item.nz, floor)
                local found, name = Cupboard.near(world, player)
                return assert(found == unit and name == place, place)
            end
        end
    end
    error(unit.id .. " has no " .. place)
end

-- One figure rents a flat, a garage and a container. The next one sees what is taken, never by whom.
anna.economy.bank, ben.economy.bank = 50000000, 50000000
local flat
for unit, places in pairs(stores) do
    if places.kitchen1 and places.bed1 and places.bed2 and (not flat or unit.id < flat.id) then flat = unit end
end
local garage, container = Boxes[1].units[1], Containers[1].units[1]
front(anna, flat, "kitchen1")
pay(anna, "rent", flat)
stand(anna, Boxes.point(garage, 0, 1))
pay(anna, "rent", garage)
stand(anna, container.x + container.nx, container.z)
pay(anna, "rent", container)
pay(anna, "rent", garage, "far")
stand(ben, container.x + container.nx, container.z)
pay(ben, "rent", container, "taken")
assert(#annas.homes:contracts() == 3 and bens.homes.city[container.id] == "locked" and #bens.homes:contracts() == 0)
pay(anna, "extend", garage)
assert(world.leases:of("Anna:0", garage.id).ends > world.leases:of("Anna:0", flat.id).ends)
game:action(anna, ("home %d extend %s"):format(rent(garage), garage.id), "early")
game:action(ben, ("home %d extend %s"):format(rent(garage), garage.id), "over")

-- What lies in one cupboard is in no other one, and nobody without a key looks into it.
front(anna, flat, "kitchen1")
local kitchen = put(anna, 1, "salve")
front(anna, flat, "bed1")
assert(not slotOf(look(anna, 1), "salve"))
local bedroom = put(anna, 1, "antibiotic")
front(anna, flat, "bed2")
assert(not next(look(anna, 1).slots) and bedroom ~= kitchen)
game:action(anna, "view " .. kitchen, "gone")
look(anna, 2, "gone")
stand(anna, container.x + container.nx, container.z)
for i = 1, 4 do assert(not next(look(anna, i).slots)) end
look(anna, 5, "gone")
local box = put(anna, 4, "salve")
look(ben, 4, "gone")
game:action(ben, "view " .. box, "gone")
local lines = {}
for line in store:read("&Anna"):gmatch("[^\n]+") do lines[#lines + 1] = line:match("^%S+ %S+") end
assert(#lines == 4 and lines[1] == "cupboards 1")

-- The phone lists the same stores as the server.
local rows = annas.homes:stores(world, anna)
assert(#rows == 4 and rows[4].key == "cupboard-4" and rows[4].name == "Regal 4" and #bens.homes:stores(world, ben) == 0)
local panel, key = Service.at(world, anna, {managed = true, players = sim.players, inbox = annas})
assert(panel == "pockets" and key == "cupboard-1")

-- The door of a garage is its lock. It moves with a key, never onto somebody, and opens to everybody inside.
local lease = world.leases.units[garage.id]
local function at(player, u, v) stand(player, Boxes.point(garage, u, v)) end
assert(not lease.locked and world.open[garage.door], "The door falls onto the new tenant")
at(ben, 0, 1)
assert(use(ben) == false and world.open[garage.door])
at(anna, 0, 1.2)
at(ben, .5, -.2)
assert(use(anna) == false and world.open[garage.door], "The door closes onto somebody")
at(ben, .5, .6)
ben.state.ragdoll = true
assert(use(anna) == false and world.open[garage.door], "The door closes onto somebody on the ground")
ben.state.ragdoll = nil
at(ben, 1.4, -1)
assert(use(anna) and lease.locked and not world.open[garage.door] and bens.homes.city[garage.id] == "locked")
local x, z = Boxes.point(garage, 0, -.18)
assert(world:blocked(x, z, radius))
assert(use(ben) and world.open[garage.door] and not lease.locked, "Somebody is locked in")
assert(use(ben) == false and world.open[garage.door])
assert(use(anna) and lease.locked)
at(ben, 0, 1.2)
assert(use(ben) == false and not world.open[garage.door])
at(ben, 20, 1)
-- Hands in cuffs push the door up from inside, unless an officer with a hand on them holds them back. They never shut it.
at(ben, 1.4, -1)
ben.state.cuffs = 1
assert(use(ben) and not lease.locked, "Somebody in cuffs is locked in")
assert(use(ben) == false and not lease.locked)
ben.state.cuffs = nil
at(ben, 20, 1)
at(anna, 1.4, 1.2)
anna.state.cuffs = 1
assert(use(anna) == false and not lease.locked)
anna.state.cuffs = nil
-- Without a key, or with both hands at a stretcher, E still does what it does everywhere else.
at(ben, 0, 1.2)
assert(service:shutter(ben) == nil and service:shutter(anna, "push") == nil)
at(ben, 20, 1)
assert(use(anna) and lease.locked and service:shutter(anna, "push"))
assert(use(anna) and lease.locked)
-- A car of the public stays outside.
local taxi
for id, item in pairs(world.vehicles.list) do if not item.plate and item.spec.halfLength < 2.6 and (not taxi or id < taxi.id) then taxi = item end end
local tx, tz, tyaw = taxi.x, taxi.z, taxi.yaw
assert(use(anna))
taxi.x, taxi.z = Boxes.point(garage, 0, -3.25)
taxi.yaw = garage.bay.yaw
at(anna, 1.8, 1.4)
assert(use(anna) == false and not lease.locked, "A public car disappears behind the door")
taxi.x, taxi.z, taxi.yaw = tx, tz, tyaw
assert(use(anna) and lease.locked)
anna.state.car = 1
assert(not Game.action(world, anna, sim.players, "use") and lease.locked)
anna.state.car = nil

-- The car behind the door is off the road until the door goes up.
local dealer = Dealers.osttor
stand(anna, dealer.x, dealer.z)
game:action(anna, ("car osttor 1 33 %d"):format(Dealers.price(dealer, 1)), "delivered")
local entry = annas.cars.list[1]
local deed, car = world.deeds.plates[entry.plate], world.vehicles.list[entry.car]
at(anna, 0, 1.2)
assert(use(anna) and world.open[garage.door])
local function park(v)
    local cx, cz = Boxes.point(garage, 0, v)
    car.x, car.z, car.yaw, car.speed = cx, cz, garage.bay.yaw, 0
    car.y = world:height(cx, cz)
end
park(-.5)
at(anna, 1.8, 1.4)
assert(use(anna) == false and world.open[garage.door], "The door closes onto a car")
-- Only the corner of a car that stands askew reaches the threshold.
car.yaw = garage.bay.yaw + math.pi/4
local corner
for side = -1, 1, 2 do
    for fore = -1, 1, 2 do
        local u, v = Boxes.locate(garage, Chassis.point(car, side*car.spec.halfWidth, fore*car.spec.halfLength))
        if not corner or v > corner.v then corner = {u = u, v = v} end
    end
end
local cu, cv = Boxes.locate(garage, car.x, car.z)
car.x, car.z = Boxes.point(garage, cu + .15 - corner.u, cv - .20 - corner.v)
assert(use(anna) == false and world.open[garage.door], "The door closes onto the corner of a car")
park(-3.25)
assert(use(anna) and lease.locked and not deed.car and deed.garage == garage.id and annas.cars.list[1].garage == garage.id)
second()
assert(deed.garage == garage.id)
assert(use(anna) and deed.car and not lease.locked)
car = deed.car
local _, v = Boxes.locate(garage, car.x, car.z)
assert(car.plate == entry.plate and math.abs(v + 3.25) < .2 and annas.cars.list[1].car == car.id)
-- With somebody inside it stays where it is, and nobody drives through the door.
at(ben, 1.5, -3)
assert(use(anna) and lease.locked and deed.car == car and deed.garage == garage.id)
local gate = {spec = car.spec, x = x, z = z, y = car.y, yaw = car.yaw}
assert(require("games.linden.vehicles.collision").blocked(world.vehicles, gate, gate.x, gate.y, gate.z, gate.yaw))
at(ben, 1.5, -1)
assert(use(ben) and deed.car == car)
at(ben, 20, 1)
assert(use(anna) and not deed.car)

-- Whoever was inside leaves the game: the car does not stay on the road behind the door.
assert(use(anna) and deed.car)
at(ben, 1.5, -3)
at(anna, 1.8, 1.4)
assert(use(anna) and deed.car)
second()
assert(deed.car)
at(ben, 20, 1)
second()
assert(lease.locked and not deed.car and deed.garage == garage.id)

-- Two motorbikes stand where they stood before.
local function bike(plate, owner)
    local item = {}
    for field, value in pairs(deed) do item[field] = value end
    item.plate, item.keys, item.owner, item.kind = plate, {}, owner, nil
    for kind, model in ipairs(models) do if model.halfWidth < .5 and model.halfLength < 1.3 then item.kind = item.kind or kind end end
    world.deeds.plates[plate] = item
    return item
end
local function scrap(item)
    if item.car then world.deeds.road[item.car] = nil Fleet.remove(world.vehicles, item.car) end
    world.deeds.plates[item.plate] = nil
end
local his, hers = bike("AA-111", "Ben:0"), bike("ZZ-999", "Anna:0")
world.deeds:move(deed, Dealers.osttor.id)
world.leases:grant(lease, "Ben:0")
assert(use(anna) and hers.car and not his.car, "Somebody else's vehicle comes first")
local function place(item, u)
    local px, pz = Boxes.point(garage, u, -3.5)
    item.car.x, item.car.z, item.car.yaw, item.car.speed = px, pz, garage.bay.yaw, 0
    item.car.y = world:height(px, pz)
end
place(hers, 1)
Road.bring(world, his, {id = assert(Fleet.available(world.vehicles, nil, his.kind)), pose = garage.bay})
place(his, -1)
assert(use(anna) and not his.car and not hers.car)
assert(use(anna) and his.car and hers.car)
for item, u in pairs({[his] = -1, [hers] = 1}) do
    local now = Boxes.locate(garage, item.car.x, item.car.z)
    assert(math.abs(now - u) < .1)
end
scrap(his)
scrap(hers)
assert(use(anna) and lease.locked)
world.deeds:move(deed, garage.id)
world.leases:revoke(lease, "Ben:0")

-- Whoever left the game in a garage that is shut by now comes back in front of it.
at(ben, 0, -3)
assert(settle(sim, ben) and not select(2, Boxes.near(ben)) and not world:blocked(ben.x, ben.z, radius))
at(anna, 0, -3)
assert(not settle(sim, anna))
at(ben, 20, 1)
at(anna, 1.8, 1.4)

-- Berth brings a car from the garage to a car park, and the next time it has to drive back by itself.
local goal = require("games.linden.berth.lots")[1]
local fee = require("games.linden.berth.transfer").quote(Garages[garage.id], goal)
game:action(anna, ("haul %s %d %s"):format(goal.id, fee, deed.plate), "paid")
second()
assert(deed.arrives and deed.garage == goal.id)
world.deeds:move(deed, garage.id)

-- Whoever gets a key to the garage and the car can use both.
world.leases:grant(lease, "Ben:0")
service:tell(ben)
at(ben, 0, 1.2)
assert(use(ben) and deed.car and bens.homes.keys[garage.id] and use(ben) and not deed.car)
at(ben, 1.4, -3)
assert(use(ben) == false and not slotOf(look(ben, 2), "salve"))
put(ben, 2, "salve")
world.leases:revoke(lease, "Ben:0")
look(ben, 2, "gone")
at(ben, 20, 1)

-- After a restart the cars wait behind closed doors.
world.leases:lock(lease, false)
world.open[garage.door] = true
require("games.linden.tenancy.shutters").prepare(world)
assert(lease.locked and not world.open[garage.door] and world.open[Boxes[1].units[2] and Boxes[1].units[2].door or Boxes[2].units[1].door])

-- The contract of the garage ends: its door opens, its car moves to the closest car park for free and its things wait.
local bank = anna.economy.bank
annas.cars.reply, annas.alert = nil, nil
game:send(anna, "homes quit " .. garage.id)
second()
assert(world.open[garage.door] and not world.leases.units[garage.id] and not deed.car)
local lot = Garages[deed.garage]
assert(lot and lot ~= Garages[garage.id] and lot.place == "Lindenholm" and anna.economy.bank == bank)
assert(annas.cars.list[1].garage == lot.id and annas.alert.title == "Berth hat deinen Wagen umgestellt")
second()
assert(#annas.homes.waiting == 1 and annas.homes.waiting[1].name == "Regal 2, " .. Units.name(garage))
assert(#annas.homes:contracts() == 2)

-- The next tenant finds empty shelves, and neither of them loses anything by that.
at(ben, 1.4, -3)
pay(ben, "rent", garage)
assert(not next(look(ben, 1).slots) and not next(look(ben, 2).slots))
put(ben, 2, "antibiotic")
-- The contract ends while the own car stands in the open garage. Whoever rents it next gets the garage without that car.
local left = bike("BB-222", "Ben:0")
local function drive(unit)
    Road.bring(world, left, {id = assert(Fleet.available(world.vehicles, nil, left.kind)), pose = unit.bay})
    left.car.speed = 0
end
drive(garage)
left.car.riders = {ben.id}
game:send(ben, "homes quit " .. garage.id)
second()
assert(left.car and not world.leases.units[garage.id], "The car disappears under somebody")
left.car.riders, bens.alert = nil, nil
second()
assert(not left.car and Garages[left.garage].place == "Lindenholm" and left.garage ~= garage.id, "The car stays in the garage")
assert(bens.alert.title == "Berth hat deinen Wagen umgestellt")
-- A free garage is no trap for cars, and nobody else's car ends up behind the door of a new tenant.
drive(garage)
second()
assert(left.car)
at(ben, 1.5, -3)
at(anna, 1.8, 1.4)
pay(anna, "rent", garage)
second()
assert(left.car and use(anna) and world.leases.units[garage.id].locked)
second()
assert(not left.car and left.garage ~= garage.id, "Somebody else's car is locked in")
assert(use(anna) and not left.car)
scrap(left)
game:send(anna, "homes quit " .. garage.id)
at(ben, 1.4, -3)
pay(ben, "rent", garage)
local function counter(player) stand(player, Cupboard.counter.x, Cupboard.counter.z + 1.4) end

-- Everything that runs out waits at the City Hall, each store for itself.
ahead = Leases.term + 60
second()
assert(not next(world.leases.units) and #annas.homes.waiting == 4 and #bens.homes.waiting == 1)
assert(annas.homes:badge() == 0 and #annas.homes:contracts() == 0)
counter(anna)
counter(ben)
assert(#annas.homes:stores(world, anna) == 4)
look(anna, 5, "gone")
give(anna, "salve")
local first = look(anna, 1)
game:action(anna, ("drop pocket %d %s 0"):format(slotOf(anna.economy.pocket, "salve"), first.key), "counter", full(anna))
for _, row in ipairs({unpack(annas.homes.waiting)}) do
    local bag = game:action(anna, "view " .. row.key, "ready").ground
    local slot, thing = next(bag.slots)
    game:action(ben, "view " .. row.key, "gone")
    game:action(anna, ("drop %s %d pocket 0"):format(bag.key, slot), "moved", full(anna))
    assert(slotOf(anna.economy.pocket, thing.id))
end
assert(#annas.homes.waiting == 0 and store:read("&Anna") == "cupboards 1\n" and #bens.homes.waiting == 1)

-- The list follows as soon as a file that could not be read can be read again.
local read, cupboards = store.read, service.cupboards
cupboards.accounts.Ben = nil
function store:read(name) if name == "&Ben" then return nil, "broken" end return read(self, name) end
service:tell(ben)
assert(#bens.homes.waiting == 0)
store.read = read
cupboards.unreadable.Ben = 0
second()
assert(#bens.homes.waiting == 1)

-- Whoever rents the same place again finds the things there that nobody has collected.
at(ben, 1.4, -3)
pay(ben, "rent", garage)
assert(slotOf(look(ben, 2), "antibiotic") and #bens.homes.waiting == 0)
take(ben, 2, "antibiotic")

-- There is a limit, and it counts only what runs.
for i = 2, Leases.limit do
    local unit = Containers[1].units[i]
    stand(ben, unit.x + unit.nx, unit.z)
    pay(ben, "rent", unit)
end
local unit = Containers[1].units[Leases.limit + 1]
stand(ben, unit.x + unit.nx, unit.z)
pay(ben, "rent", unit, "many")
assert(#bens.homes:contracts() == Leases.limit and not world.leases.units[unit.id])
game:send(ben, "homes quit " .. garage.id)
pay(ben, "rent", unit)

-- A place that an update has taken away keeps its things at the City Hall, too.
local gone = service.cupboards:of("Ben", "old-house/1", "bed1")
gone.bag.slots[1] = Bags.article("salve")
service:tell(ben)
assert(bens.homes.waiting[1].name == "Kleiderschrank" and service.cupboards:waiting("Ben")[1] == gone)
