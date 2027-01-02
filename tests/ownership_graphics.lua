-- Buy a car at the counter, find it outside, pass its key on with the phone and look at all pages on the way.
local Dealers = require("games.linden.ownership.dealers")
local test = require("tests.device_client")
local client, me, guest, sim = test.client, test.me, test.guest, test.sim
local hud, inbox, step, click = client.hud, client.session.inbox, test.step, test.button
local world, dealer = sim.world, Dealers.osttor

local function stand(player, x, z)
    player.x, player.z = x, z
    sim.interest:update(player)
    world.occupants:update(player)
end

local function press(letter, capture) step({key = type(letter) == "string" and string.byte(letter) or letter}, capture) end

-- Click on a part of the counter by its action.
local function choose(wanted, capture)
    for _, area in ipairs(hud.preview.layout.items) do
        local action = area.action
        if action == wanted or type(action) == "table" and type(wanted) == "table" and action[next(wanted)] == select(2, next(wanted)) then
            step({x = area.cx or area.x + area.w / 2, y = area.cy or area.y + area.h / 2})
            return step(nil, capture)
        end
    end
    error("Missing part of the counter")
end

me.created, me.economy.bank = true, 5000000
stand(me, dealer.x, dealer.z)
step(nil, "autokauf-tresen")
press("E")
step(nil, "autokauf-modelle")
assert(hud.preview and hud.preview.account.bank == 5000000)
choose({kind = 7})
choose({tab = 2})
choose({paint = 24}, "autokauf-lack")
choose({tab = 3}, "autokauf-leer")
choose({tab = 1})
choose("next", "autokauf-pruefen")
choose("back")
choose("next")
choose("next", "autokauf-fertig")
local bought = assert(inbox.cars.list[1])
assert(bought.kind == 7 and me.economy.bank == 5000000 - Dealers.price(dealer, 7))
choose("close")
assert(not hud.preview and not hud.device)
stand(me, dealer.x, dealer.z + 20)
step(nil, "autokauf-hinweis")
local car = world.vehicles.list[bought.car]
assert(car.plate == bought.plate and car.fit.paint == 24)
stand(me, car.x - 3, car.z + 3)
step(nil, "autokauf-uebergabe")

-- The phone names the place of the car and passes its key on.
press("I")
click("page 2", "berth-raster")
click("cars", "berth-liste")
click("@car " .. bought.plate, "berth-wagen")
click("@lend", "berth-niemand")
click("back")
stand(guest, me.x - 1, me.z)
test.remote("offer 1")
client.session:action("app agree " .. guest.number)
click("home")
click("page 2")
click("cars")
click("@car " .. bought.plate)
click("@lend", "berth-weitergeben")
click("@to " .. guest.number)
step(nil, "berth-schluessel")
client.session:action("app forget " .. guest.number)
step(nil, "berth-nummer")
assert(bought.plate == test.peer.cars.list[1].plate and #inbox.cars.list[1].holders == 1)
click("@recall " .. guest.number)
click("@recall " .. guest.number)
step()
assert(#test.peer.cars.list == 0 and #inbox.cars.list[1].holders == 0)
click("@map")
step(nil, "berth-karte")
assert(hud.app == "map" and hud.map.pin.name == bought.plate)
press(key.escape)

-- Small windows keep every part of the counter inside.
window.resize(900, 560)
stand(me, dealer.x, dealer.z)
press("E")
step(nil, "autokauf-klein")
choose({tab = 2}, "autokauf-klein-lack")
press(key.escape)
assert(not hud.preview)
