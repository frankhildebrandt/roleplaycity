-- Towed cars in the app and at a machine of Berth, then pay for one at the counter of Hookline Recovery and walk to it.
local Impound = require("games.linden.ownership.impound")
local Lots = require("games.linden.berth.lots")
local Roster = require("games.linden.jobs.roster")
local Tuning = require("games.linden.vehicles.tuning")
local Condition = require("games.linden.replication.condition")
local Service = require("games.linden.ownership.service")
local test = require("tests.device_client")
local client, me, sim = test.client, test.me, test.sim
local hud, step, click = client.hud, test.step, test.button
local world = sim.world

local function stand(x, z)
    me.x, me.z = x, z
    sim.interest:update(me)
    world.occupants:update(me)
end

local function press(code, capture) step({key = type(code) == "string" and string.byte(code) or code}, capture) end

local function choose(id, capture)
    local box = assert(hud.counter.buttons[id], id)
    step({x = box.x + box.w/2, y = box.y + box.h/2})
    step(nil, capture)
end

me.created = true
me.economy.bank = 5000
local function issue(kind, garage, reason, locked)
    local deed = world.deeds:issue(Roster.figure(me), kind, Tuning.stock, Condition.new, garage)
    if reason then world.deeds:impound(deed, reason, locked) end
    return deed
end

stand(Impound.x, Impound.z)
step(nil, "hookline-hinweis")
press("E")
step(nil, "hookline-leer")
press(key.escape)
local towed, kept = issue(3, Impound.id, "verlassen"), issue(16, Impound.id, "flucht", true)
local ready = issue(1, Impound.id)
issue(5, "baudi")
Service.tell(world.exchange, me)

-- The app tells where the cars are and why.
press("I")
click("page 2")
click("cars", "hookline-app")
click("@car " .. kept.plate, "hookline-app-gesperrt")
click("back")
click("@car " .. towed.plate, "hookline-app-wagen")
click("@map", "hookline-app-karte")
assert(hud.app == "map")
press(key.escape)

stand(Lots.suedhafen.x, Lots.suedhafen.z)
press("E")
step(nil, "hookline-am-automaten")
assert(#hud.counter:list() == 4 and not hud.counter.buttons[towed.plate])
press(key.escape)

-- The counter keeps locked cars, refuses without money and hands one over after the payment.
stand(Impound.x, Impound.z)
press("E")
step(nil, "hookline-tresen")
assert(#hud.counter:list() == 3 and not hud.counter.buttons[kept.plate] and hud.counter.buttons[ready.plate])
choose(towed.plate, "hookline-pruefen")
choose("pay", "hookline-zu-wenig")
assert(towed.impound)
me.economy.bank = 60000
choose("back")
choose(towed.plate)
choose("pay")
step(nil, "hookline-geholt")
assert(towed.car and not towed.impound and not hud.counter and me.economy.bank == 54000)

window.resize(900, 560)
press("E")
step(nil, "hookline-klein")
press(key.escape)
print("PASS impound | app, machine, counter, payment, small screen")
