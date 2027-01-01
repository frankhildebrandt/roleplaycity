-- Park a private car with E, get it back from the machine and look at the pages of the phone on the way.
local Lots = require("games.linden.berth.lots")
local Roster = require("games.linden.jobs.roster")
local Road = require("games.linden.ownership.road")
local Tuning = require("games.linden.vehicles.tuning")
local Condition = require("games.linden.replication.condition")
local test = require("tests.device_client")
local client, me, sim = test.client, test.me, test.sim
local hud, inbox, step, click = client.hud, client.session.inbox, test.step, test.button
local world, lot = sim.world, Lots.suedhafen

local function stand(player, x, z)
    player.x, player.z = x, z
    sim.interest:update(player)
    world.occupants:update(player)
end

local function press(letter, capture) step({key = type(letter) == "string" and string.byte(letter) or letter}, capture) end

local function choose(id, capture)
    local box = assert(hud.counter.buttons[id], id)
    step({x = box.x + box.w/2, y = box.y + box.h/2})
    step(nil, capture)
end

me.created = true
local owner = Roster.figure(me)
local function issue(kind, garage) return world.deeds:issue(owner, kind, Tuning.stock, Condition.new, garage) end
local deed = issue(3, "osttor")
for i, garage in ipairs({"baudi", "nordkap", "suedhafen", "pilot", "osttor"}) do issue(i, garage) end
local other = {deed = issue(2, "baudi")}
other.plate = other.deed.plate
Road.bring(world, deed, assert(Road.room(world, lot, 3)))
local car = deed.car
stand(me, car.x + 1.6, car.z + 1)
step(nil, "berth-buchten")
me.state.car, me.state.seat, me.state.sitting, car.driver, car.riders = car.id, 1, true, me.id, {me}
step()
step(nil, "berth-einparken")
press("E")
step(nil, "berth-eingeparkt")
assert(not deed.car and deed.garage == lot.id and not me.state.car)

-- The machine lists the cars that wait here first and brings the chosen one into a bay.
stand(me, lot.x, lot.z)
step(nil, "berth-automat-hinweis")
press("E")
step(nil, "berth-automat")
assert(hud.counter and #hud.counter:list() == 7)
choose(deed.plate)
step(nil, "berth-geholt")
assert(deed.car and not hud.counter)
press("E")
step(nil, "berth-automat-danach")
press(key.escape)
step()
assert(not hud.counter)

-- Order a car from elsewhere at the machine.
local Transfer = require("games.linden.berth.transfer")
me.economy.bank = 500000
local away
press("E")
step()
for _, entry in ipairs(hud.counter:list()) do if entry.garage == "nordkap" then away = entry end end
for _ = 1, 3 do step({wheel = -1}) end
choose(away.plate)
step(nil, "berth-bestellen")
assert(hud.counter.order and hud.counter.order:account().bank == 500000)
choose("back")
assert(not hud.counter.order)
choose(away.plate)
choose("pay")
step(nil, "berth-bestellt")
assert(not hud.counter.order and world.deeds.plates[away.plate].garage == lot.id)
assert(me.economy.bank == 500000 - Transfer.quote(Lots.nordkap, lot))
press(key.escape)
step()

press("I")
click("page 2")
click("cars", "berth-app")
click("@car " .. other.plate, "berth-geparkt")
click("@haul", "berth-wohin")
click("@bring civic", "berth-pruefen")
me.economy.bank = 100
click("back")
click("@bring civic")
click("@pay", "berth-zu-wenig")
me.economy.bank = 500000
click("back")
click("@bring civic")
step()
click("@pay")
step(nil, "berth-unterwegs")
assert(other.deed.garage == "civic" and other.deed.arrives)
click("back")
click("@tab 2", "berth-plaetze")
click("@lot baudi")
step(nil, "berth-platz-karte")
assert(hud.app == "map" and hud.map.pin.name == "Baudi")
press(key.escape)

window.resize(900, 560)
stand(me, lot.x, lot.z)
press("E")
step(nil, "berth-automat-klein")
press(key.escape)
