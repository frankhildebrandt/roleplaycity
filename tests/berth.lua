-- Park a private car in the bays of Berth and get it back from the machine, at every car park of both islands.
local Fixture = require("tests.economy.fixture")
local Lots = require("games.linden.berth.lots")
local Garages = require("games.linden.ownership.garages")
local Dealers = require("games.linden.ownership.dealers")
local Decks = require("games.linden.klint.parking.decks")
local Sites = require("games.linden.klint.parking.sites")
local Chassis = require("games.linden.vehicles.chassis")
local lock = require("tests.steer")
local Drive = require("games.linden.vehicles.drive")
local Fleet = require("games.linden.admin.fleet")
local Road = require("games.linden.ownership.road")
local Condition = require("games.linden.replication.condition")
local Tuning = require("games.linden.vehicles.tuning")

local game = Fixture.new()
local sim = game.sim
local world, fleet, deeds = sim.world, sim.world.vehicles, sim.world.deeds
local anna, annas = game:join(1, "Anna")
local ben = game:join(2, "Ben")

local function stand(player, x, z)
    player.x, player.z = x, z
    sim.interest:update(player)
    world.occupants:update(player)
end

local function ask(player, message, reason)
    local inbox = game.inbox[player.id]
    inbox.cars.reply = nil
    game:send(player, message)
    local reply = inbox.cars.reply
    assert((reply and reply.reason) == (reason and inbox.cars.reasons[reason]), message .. ": " .. tostring(reply and reply.reason))
end

local deed = deeds:issue("Anna:0", 2, Tuning.stock, Condition.new, "osttor")

-- Put the car of the test somewhere with Anna at the wheel, as if she had driven there.
local function seat(x, y, z, yaw)
    if deed.car then Road.store(world, deed, deed.garage) end
    Road.bring(world, deed, {id = assert(Fleet.available(fleet, nil, 2)), pose = {x = x, z = z, yaw = yaw}})
    local car = deed.car
    car.y = y
    stand(anna, x + 1.6, z)
    anna.state.car, anna.state.seat, anna.state.sitting, car.driver, car.riders = car.id, 1, true, anna.id, {anna}
    anna.standing = {x = x + 1.6, z = z, yaw = 0, floor = Decks.layer(x, y, z) or 0}
    return car
end

-- Leave the bay forwards into the aisle for a few metres.
local function leave(lot, car, bay)
    car.driver = anna.id
    for _ = 1, 150 do Drive.step(fleet, car, {right = 0, forward = car.speed < 2 and 1 or 0}, 1/60) end
    local away = math.sqrt((car.x - bay.x)^2 + (car.z - bay.z)^2)
    assert(away > 2.5 and car.damage == 0, ("%s: %.1f m from the bay"):format(lot.id, away))
    car.driver = nil
end

local count = 0
for _, lot in ipairs(Lots) do
    local m = lot.machine
    assert(world:blocked(m.x, m.z, 0.1) and not world:blocked(lot.x, lot.z, sim.game.radius), lot.id .. " machine")
    stand(anna, lot.x, lot.z)
    assert(Garages.at(anna) == lot, lot.id)
    for i, bay in ipairs(lot.bays) do
        count = count + 1
        local y = bay.level == 0 and world:height(bay.x, bay.z) or 0.045 + bay.level * Decks.pitch
        local place, fits = Garages.bay({x = bay.x, y = y, z = bay.z, yaw = bay.yaw + math.pi})
        assert(place == lot and fits, lot.id .. " " .. i)
        local _, crooked = Garages.bay({x = bay.x, y = y, z = bay.z, yaw = bay.yaw + 0.6})
        assert(not crooked)
    end
    -- The first free bay at street level lets a car out.
    local room = assert(Road.room(world, lot, 2), lot.id)
    Road.bring(world, deed, room)
    leave(lot, deed.car, room.pose)
    Road.store(world, deed, lot.id)
end
assert(count == 24 + 3*4 + 191 + 20)
assert(not Garages.bay({x = 0, y = 0, z = 0, yaw = 0}))

-- Turn from the lane into every painted bay at the coast and stop with E at hand.
local function enter(lot, bay)
    local site = lot.paint.site
    local u = Sites.localPoint(site, bay.x, bay.z)
    local x, z = Sites.point(site, u - 13, -9.5)
    local car = fleet:add(900, 2, {x = x, y = world:height(x, z), z = z}, site.yaw - math.pi/2)
    car.driver = anna.id
    for _, spot in ipairs({{u - 5, -9.5}, {u - 1, -6}, {u, -2}, {u, 4}}) do
        for i = 1, 1201 do
            assert(i < 1201, lot.id .. " approach")
            local cu, cv = Sites.localPoint(site, Chassis.point(car, 0, car.spec.axle))
            local _, nose = Sites.localPoint(site, car.x, car.z)
            local du, dv = spot[1] - cu, spot[2] - cv
            if du*du + dv*dv < 3^2 or nose > -0.2 then break end
            local dx, dz = du*site.c + dv*site.s, dv*site.c - du*site.s
            local steer = math.atan(4*car.spec.axle*(dx*math.cos(car.yaw) - dz*math.sin(car.yaw))/(dx*dx + dz*dz))/lock(car)
            Drive.step(fleet, car, {right = math.max(-1, math.min(1, steer)),
                forward = car.speed < 1.8 and 1 or car.speed > 2.1 and -1 or 0}, 1/60)
        end
    end
    for _ = 1, 120 do Drive.step(fleet, car, {right = 0, forward = car.speed > 0.05 and -1 or 0}, 1/60) end
    local place, fits = Garages.bay(car)
    local cu, cv = Sites.localPoint(site, car.x, car.z)
    assert(place == lot and fits and car.damage == 0, ("%s %.2f %.2f %.2f"):format(lot.id, cu - u, cv, car.damage))
    fleet.list[900] = nil
end

for _, id in ipairs({"suedhafen", "westhafen", "nordkap"}) do
    for _, bay in ipairs(Lots[id].bays) do enter(Lots[id], bay) end
end

-- Parking needs a driver, a standstill and a bay. Passengers get out as well, on any deck.
local pilot = Lots.pilot
local upper
for _, bay in ipairs(pilot.bays) do if bay.level == 2 then upper = bay break end end
local top = 0.045 + 2*Decks.pitch
local car = seat(upper.x, top, upper.z, upper.yaw)
anna.keys = {[deed.plate] = true}
car.speed = 1
ask(anna, "cars park " .. deed.plate, "stand")
car.speed = 0
ask(ben, "cars park " .. deed.plate, "rights")
car.z = car.z + 4
ask(anna, "cars park " .. deed.plate, "bay")
car.z = upper.z
car.energy = 0.5
ask(anna, "cars park " .. deed.plate)
assert(not deed.car and deed.garage == "pilot" and not fleet.list[car.id] and not next(deeds.road))
assert(not anna.state.car and not anna.state.sitting and anna.state.floor == 2)
assert(annas.cars:find(deed.plate).garage == "pilot" and annas.alert.title == "Eingeparkt" and annas.alert.app == "cars")
ask(anna, "cars park " .. deed.plate, "stand")

-- The machine only brings cars that wait in its own car park, at street level and with their state.
anna.state.floor = 0
stand(anna, Lots.civic.x, Lots.civic.z)
ask(anna, "cars fetch " .. deed.plate, "far")
stand(anna, pilot.x, pilot.z)
anna.state.floor = 1
ask(anna, "cars fetch " .. deed.plate, "far")
anna.state.floor = 0
game:send(anna, "cars fetch " .. deed.plate)
car = assert(deed.car)
assert(annas.cars.handover == deed.plate and math.abs(car.energy - 0.5) < 0.01)
assert(Decks.layer(car.x, car.y, car.z) == 0 and Garages.bay(car) == pilot)

-- Full bays give back the cars that nobody looks after, and they then wait in this car park.
local south = Lots.suedhafen
Road.store(world, deed, "osttor")
local others = {}
for i = 1, #south.bays do
    others[i] = deeds:issue("Ben:0", 1, Tuning.stock, Condition.new, "osttor")
    Road.bring(world, others[i], assert(Road.room(world, south, 1)))
end
stand(ben, south.x, south.z)
ben.keys = {}
for _, other in ipairs(others) do ben.keys[other.plate] = true end
assert(select(2, Road.room(world, south, 1)) == "full")
stand(ben, south.x + 200, south.z)
assert(Road.room(world, south, 1))
for _, other in ipairs(others) do assert(not other.car and other.garage == "suedhafen") end

-- No place of a dealer and no street counts as a car park.
for _, dealer in ipairs(Dealers) do
    for _, bay in ipairs(dealer.bays) do assert(not Garages.bay({x = bay.x, y = 0, z = bay.z, yaw = bay.yaw}), dealer.id) end
end
