-- The police has a private car towed, keeps it or gives it free, and its owner pays at the counter of Hookline Recovery.
local Fixture = require("tests.economy.fixture")
local lock = require("tests.steer")
local shift = require("tests.shift")
local Condition = require("games.linden.replication.condition")
local Chassis = require("games.linden.vehicles.chassis")
local Dealers = require("games.linden.ownership.dealers")
local Drive = require("games.linden.vehicles.drive")
local Fleet = require("games.linden.admin.fleet")
local Garages = require("games.linden.ownership.garages")
local Impound = require("games.linden.ownership.impound")
local Road = require("games.linden.ownership.road")
local Service = require("games.linden.ownership.service")
local Sites = require("games.linden.klint.motors.sites")
local Transfer = require("games.linden.berth.transfer")
local Lots = require("games.linden.berth.lots")
local Tuning = require("games.linden.vehicles.tuning")
local models = require("games.linden.vehicles.catalog")

local yardSite
for _, site in ipairs(Sites) do if site.kind == "recovery" then yardSite = site end end

local game = Fixture.new()
local world = game.sim.world
local deeds = world.deeds
local chief, chiefs = game:join(1, "Mira")
local officer, officers = game:join(2, "Emil")
local anna, annas = game:join(3, "Anna")
local ben, bens = game:join(4, "Ben")
shift(chief, 5)
shift(officer, 2)
game.sim.service.records.units:update()

local function issue(kind) return deeds:issue("Anna:0", kind, Tuning.stock, Condition.new, "osttor") end
local function bring(deed, garage) Road.bring(world, deed, assert(Road.room(world, garage, deed.kind))) end
local function approach(player, spot) player.x, player.z = spot.x, spot.z end
local deed = issue(2)
deeds:grant(deed, "Ben:0")
bring(deed, Garages.osttor)
local car = deed.car

local function yard(player, files)
    game:send(player, "file yard")
    return files.files.answers.yard
end

local function refused(player, message, reason)
    game.sent = {}
    game:send(player, "file " .. message)
    local answer = game.sent[#game.sent]
    assert(answer and answer[1] == player.id and answer[2] == "file refused\n" .. reason, message)
end

-- Steer from a bay through the right gate to the street. The rear ones first have to pass the corner of the house.
local function leave(own, number)
    own.driver = 99
    local route = {{23, -5.5}, {17.5, 0}, {16, 8}}
    if number > 2 then table.insert(route, 1, {27.5, -11}) end
    for _, spot in ipairs(route) do
        local x, z = Sites.point(yardSite, spot[1], spot[2])
        for i = 1, 1201 do
            assert(i < 1201, number .. " gets stuck")
            local cx, cz = Chassis.point(own, 0, own.spec.axle)
            local dx, dz = x - cx, z - cz
            if dx*dx + dz*dz < 2.5^2 then break end
            local steer = math.atan(4*own.spec.axle*(dx*math.cos(own.yaw) - dz*math.sin(own.yaw))/(dx*dx + dz*dz))/lock(own)
            Drive.step(world.vehicles, own, {right = math.max(-1, math.min(1, steer)),
                forward = own.speed < 1.8 and 1 or own.speed > 2.1 and -1 or 0}, 1/60)
        end
    end
    assert(own.damage == 0, number .. " hits something")
end

-- Only the police in uniform close to an empty, standing car may have it towed.
game.sent = {}
game:send(anna, "file tow parken 0 " .. deed.plate)
assert(#game.sent == 0 and deed.car)
approach(officer, {x = car.x + 40, z = car.z})
assert(#yard(officer, officers).near == 0)
refused(officer, "tow parken 0 " .. deed.plate, "away")
approach(officer, {x = car.x + 3, z = car.z})
refused(officer, "tow laune 0 " .. deed.plate, "invalid")
refused(officer, "tow parken 2 " .. deed.plate, "invalid")
refused(officer, "tow parken 0 XX 1", "invalid")
shift(officer, 1)
refused(officer, "tow parken 0 " .. deed.plate, "rights")
shift(officer, 2)
car.riders = {ben}
refused(officer, "tow parken 0 " .. deed.plate, "occupied")
car.riders, car.speed = {}, 3
refused(officer, "tow parken 0 " .. deed.plate, "occupied")
car.speed = 0
local near = yard(officer, officers)
assert(#near.near == 1 and near.near[1].plate == deed.plate and near.near[1].meters == "3" and #near.held == 0)
assert(near.near[1].number == anna.number and near.near[1].owner == anna.characterName)

-- It leaves the street for the yard, and everybody with a key hears why.
game:send(officer, "file tow flucht 1 " .. deed.plate)
assert(not deed.car and deed.garage == "hookline" and deed.impound.reason == "flucht" and deed.impound.locked)
assert(officers.files.outcome.towed == deed.plate)
assert(annas.alert.title == "Abgeschleppt" and bens.alert.title == "Abgeschleppt")
local entry = annas.cars:find(deed.plate)
assert(entry.impound.fee == 25000 and entry.impound.locked and entry.holders[1].number == ben.number)
local held = yard(chief, chiefs)
assert(#held.near == 0 and held.held[1].locked and held.held[1].reason == "flucht")
refused(officer, "tow parken 0 " .. deed.plate, "away")

-- Nobody gets it past the counter, and a locked one not even for money.
anna.economy.bank = 60000
local order = "redeem 25000 " .. deed.plate
game:action(anna, order, "far")
approach(anna, Impound)
assert(Garages.at(anna) == Impound)
game:send(anna, "cars fetch " .. deed.plate)
assert(annas.cars.reply.reason == annas.cars.reasons.held and not deed.car)
local cents = Transfer.quote(Impound, Lots.civic)
game:action(anna, ("haul civic %d %s"):format(cents, deed.plate), "held")
game:action(anna, order, "locked")
assert(anna.economy.bank == 60000)

-- The lowest rank cannot give it free, the chief can. That only counts once.
shift(officer, 1)
refused(officer, "free " .. deed.plate, "rights")
game:send(chief, "file free " .. deed.plate)
assert(not deed.impound.locked and annas.alert.title == "Von der Polizei freigegeben")
assert(not annas.cars:find(deed.plate).impound.locked)
refused(chief, "free " .. deed.plate, "gone")
refused(chief, "free XX 1", "gone")

-- Each mistake at the counter leaves money and car alone.
game:action(anna, "redeem 100 " .. deed.plate, "changed")
world.deeds.database = {failed = true, write = function() end}
local before = anna.economy.bank
game:action(anna, order, "error")
world.deeds.database = nil
assert(anna.economy.bank == before and deed.impound)
game:action(anna, "redeem 25000 XX 1", "invalid")
approach(chief, Impound)
game:action(chief, order, "rights")
anna.economy.bank = 24999
game:action(anna, order, "funds")
anna.economy.bank = 60000
game.store.failed = true
game:action(anna, order, "error")
game.store.failed = nil
assert(anna.economy.bank == 60000 and deed.impound and not deed.car)

-- With a full yard nobody pays. Anna stands close to her cars there, so none of them makes room.
local blockers = {}
for i = 1, #Impound.bays do
    blockers[i] = issue(2)
    bring(blockers[i], Impound)
end
Service.tell(game.sim.service, anna)
game:action(anna, order, "full")
assert(anna.economy.bank == 60000)
for _, other in ipairs(blockers) do Road.store(world, other, "osttor") end

-- Every bay has room for each model on sale, and its driver gets to the street although the others are full.
for _, dealer in ipairs(Dealers) do
    for _, kind in ipairs(dealer.stock) do
        for i, bay in ipairs(Impound.bays) do assert(Fleet.clear(world, kind, bay), i .. " " .. models[kind].name) end
    end
end
for _, other in ipairs(blockers) do bring(other, Impound) end
for i, other in ipairs(blockers) do
    leave(other.car, i)
    Road.store(world, other, "osttor")
end

-- A borrowed key is enough to pay. The car stands in the yard at once, and its next loss needs a new order.
approach(ben, Impound)
ben.economy.bank = 30000
assert(game:action(ben, order, "paid").bank == 5000)
assert(deed.car and not deed.impound and not bens.cars:find(deed.plate).impound and bens.cars.handover == deed.plate)
game:action(ben, order, "invalid")
Road.store(world, deed, "hookline")
game:send(anna, "cars fetch " .. deed.plate)
assert(deed.car)

-- The log keeps who did it.
local actions = {}
for _, line in ipairs(game.sim.service.records.journal.lists[1]) do actions[#actions + 1] = line.action end
assert(table.concat(actions, " "):match("abgeschleppt") and table.concat(actions, " "):match("freigegeben"))
