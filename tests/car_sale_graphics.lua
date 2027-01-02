-- check3d car_sale. Sell a car with the phone, buy a tuned one from somebody else, and look it up with the police.
local Lots = require("games.linden.berth.lots")
local Road = require("games.linden.ownership.road")
local Tuning = require("games.linden.vehicles.tuning")
local Condition = require("games.linden.replication.condition")
local Ownership = require("games.linden.ownership.service")
local models = require("games.linden.vehicles.catalog")
local test = require("tests.device_client")
local client, me, guest, sim = test.client, test.me, test.guest, test.sim
local hud, inbox, step, click = client.hud, client.session.inbox, test.step, test.button
local deeds, service = sim.world.deeds, sim.world.exchange

local function press(letter, capture) step({key = type(letter) == "string" and string.byte(letter) or letter}, capture) end
local function write(text) step({chars = {text:byte(1, -1)}}) end
local function has(id)
    for _, box in ipairs(hud.frame.areas) do if box.id == id then return true end end
    return false
end

me.created, guest.created = true, true
me.characterName, guest.characterName = "Frank Winter", "Mira Albrecht"
local lot = Lots.suedhafen
for i, player in ipairs({me, guest}) do
    player.x, player.z = lot.x + 0.7 * i, lot.z + 2
    sim.interest:update(player)
    sim.world.occupants:update(player)
end
service:receive(me, "offer 2")
test.remote("agree " .. me.phone.number)
me.economy.bank, guest.economy.bank = 500000, 500000

local own = deeds:issue("Frank:0", 3, Tuning.stock, Condition.sample({energy = 0.8, damage = 0}), "suedhafen")
local fit = Tuning.decode(models[2], Tuning.stock)
for key, value in pairs({paint = 24, accent = 3, rim = 4, wrap = 2, motor = 2, chip = 1, charger = 1, exhaust = 1, gearbox = 1,
                         brakes = 2, tyres = 1, strut = 1, spoiler = 2, kit = 1, glow = 4, pulse = 1}) do fit[key] = value end
local code = Tuning.encode(fit)
assert(Tuning.decode(models[2], code))
local tuned = deeds:issue("Mira:0", 2, code, Condition.sample({energy = 0.35, damage = 0.12, dents = 5}), "suedhafen")
for _, player in ipairs({me, guest}) do Ownership.tell(service, player) end

-- The seller: choose a person, type a price, wait and change the mind.
press("I")
click("home")
click("page 2")
click("cars")
click("@car " .. own.plate, "verkauf-wagen")
click("@sell", "verkauf-wem")
click("@to " .. guest.phone.number, "verkauf-preis-leer")
write("3200,50")
step(nil, "verkauf-preis")
press(key.enter)
step(nil, "verkauf-wartet")
assert(guest.bid.cents == 320050 and inbox.cars.sale.plate == own.plate)
click("@withdraw")
step(nil, "verkauf-zurueck")
assert(not guest.bid and has("@sell"))
click("@sell")
click("@to " .. guest.phone.number)
write("0")
step(nil, "verkauf-geschenk")
click("@offer")
test.remote("deal decline")
step(nil, "verkauf-abgelehnt")
press(key.escape)

-- The buyer: the phone opens the offer right away, with every part of the car.
local sell = ("deal offer %s 950000 %s"):format(me.phone.number, tuned.plate)
test.remote(sell)
step(nil, "kauf-hinweis")
press("I")
step()
step(nil, "kauf-angebot")
assert(hud.app == "cars" and has("@pay") and has("@decline"))
step({wheel = -4})
step(nil, "kauf-umbauten")
click("@pay")
step(nil, "kauf-zu-teuer")
assert(tuned.owner == "Mira:0" and me.economy.bank == 500000)
click("back")
step(nil, "kauf-leiste")
click("@bid")
click("@decline")
step(nil, "kauf-abgelehnt")
assert(not me.bid and not inbox.cars.bid)
click("@car " .. own.plate)
click("@sell")
click("@to " .. guest.phone.number)
test.remote((sell:gsub("950000", "320000")))
step()
click("banner")
step()
step(nil, "kauf-bezahlbar")
click("@pay")
step()
step(nil, "kauf-fertig")
assert(tuned.owner == "Frank:0" and me.economy.bank == 180000 and guest.economy.bank == 820000)
press(key.escape)

-- A car on the road shows the way after the sale, and the tablet has the same pages.
local third = deeds:issue("Mira:0", 1, Tuning.stock, Condition.new, "suedhafen")
Road.bring(sim.world, third, assert(Road.room(sim.world, lot, 1)))
test.remote(("deal offer %s 0 %s"):format(me.phone.number, third.plate))
press("T")
click("page 2")
click("cars")
step()
step(nil, "kauf-tablet")
click("@pay")
step()
press(key.escape)
step(nil, "kauf-weg")
assert(third.owner == "Frank:0" and inbox.cars.handover == third.plate)
test.remote(("deal offer %s 0 %s"):format(me.phone.number, third.plate))
assert(not me.bid, "Only the owner sells")
window.resize(900, 560)
local fourth = deeds:issue("Mira:0", 2, code, Condition.sample({energy = 0, damage = 0, dents = 5}), "suedhafen")
test.remote(("deal offer %s 120000 %s"):format(me.phone.number, fourth.plate))
press("I")
step()
step(nil, "kauf-klein")
click("@decline")
press(key.escape)

-- The police finds the change in the register.
window.resize(1280, 800)
local now = clock.now()
clock.now = function() return now end
local function settle(capture)
    for i = 1, 4 do
        now = now + 0.6
        step(nil, i == 4 and capture or nil)
    end
end
deeds:sell({id = 99, plate = tuned.plate, seller = "Frank:0", buyer = "Mira:0", sellerName = "Frank Winter", buyerName = "Mira Albrecht",
            at = clock.unix()})
test.shift(me, 5)
service.records.units:update()
press("T")
click("files")
settle()
for i = 1, 14 do
    if hud.frame and has("@go " .. i) and not has("@kind cars") then
        click("@go " .. i)
        settle()
    end
end
click("@search")
write(tuned.plate)
settle("register-halter")
click("@keepers " .. tuned.plate)
settle("register-wechsel")
assert(#inbox.files.answers.keepers.rows == 2)
click("back")
settle()
assert(has("@keepers " .. tuned.plate))
