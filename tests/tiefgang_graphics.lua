-- check3d tiefgang. A mechanic works on the car of a guest: tablet, drawing board, history and the whole log.
local test = require("tests.device_client")
local Chassis = require("games.linden.vehicles.chassis")
local Menu = require("games.linden.vehicles.workshop.menu")
local client, me, guest, step, click = test.client, test.me, test.guest, test.step, test.button
local hud, inbox = client.hud, client.session.inbox
local shop, fleet = client.world.exchange.garage, client.world.vehicles
local car, t = fleet.list[21], string.byte("T")

-- The page asks at most twice a second, so give the pause a moment between the steps.
local now, real = clock.now(), clock.now
clock.now = function() return now end
local function settle(capture)
    for i = 1, 4 do
        now = now + 0.6
        step(nil, i == 4 and capture or nil)
    end
end

local function has(id)
    for _, box in ipairs(hud.frame.areas) do if box.id == id then return true end end
    return false
end

local function build(field, value)
    for _, box in ipairs(hud.preview.layout.items) do
        local action = box.action
        if action == field or type(action) == "table" and (action.tab == value and field == "tab"
            or action.field == field and action.value == value) then
            step({x = box.x + box.w / 2, y = box.y + box.h / 2})
            return
        end
    end
    error("Missing " .. field .. " " .. tostring(value))
end

step({key = t})
assert(not has("tuning"), "The app belongs to the workshop and the server team")
step({key = key.escape})
hud:tune(car, inbox)
assert(not hud.preview)
test.shift(me, 14)
shop:update()
step({key = t}, "umbau-start")
click("tuning")
settle("umbau-leer")

me.x, me.z = Chassis.point(car, -car.spec.halfWidth - 0.6, 0)
guest.x, guest.z = Chassis.point(car, -car.spec.halfWidth - 0.47, car.spec.seatZ)
assert(fleet:use(guest) and car.driver == guest.id)
car.damage, car.dents, car.energy = 0.34, 5, 0.22
settle("umbau-naehe")
click("@car 21")
settle("umbau-wagen-leer")
click("@fuel 100")
settle()
click("@repair")
settle()
assert(car.energy == 1 and car.damage == 0 and #inbox.garage.answers["car 21 999999999"].rows == 2)

-- The drawing board opens from the tablet, works on a copy and returns with the changed car.
click("@build")
assert(hud.preview)
step(nil, "umbau-brett")
for tab = 1, #hud.preview.tabs do
    build("tab", tab)
    step(nil, "umbau-brett-" .. tab)
    for _, box in ipairs(hud.preview.layout.items) do
        assert(Menu.hit(hud.preview, box.x + box.w / 2, box.y + box.h / 2) == box.action, "Buttons overlap on tab " .. tab)
    end
end
hud.preview:choose("paint", 24)
hud.preview:choose("spoiler", 5)
hud.preview:choose("motor", 2)
hud.preview:choose("power", 35)
hud.preview:choose("height", -20)
build("next")
step(nil, "umbau-pruefen")
build("next")
step(nil, "umbau-eingebaut")
assert(car.fit.power == 35 and car.fit.spoiler == 5 and hud.preview.note)
build("back")
assert(not hud.preview)

step({key = t})
if hud.app ~= "tuning" then click("tuning") end
settle("umbau-wagen")
assert(#inbox.garage.answers["car 21 999999999"].rows == 3)
click("@entry 3")
settle("umbau-eintrag")
click("back")
click("back")
for i = 1, 90 do
    shop.logbook:add({name = i % 3 == 0 and "Mira Möwe" or "Tara West", account = "Tara", role = i % 5 == 0 and "admin" or "tuner",
        car = i % 40 + 1, kind = fleet.list[i % 40 + 1].kind, driver = "", action = "fuel", before = tostring(i), after = "100"})
end
click("@tab 2")
settle("umbau-protokoll")
click("@older " .. inbox.garage.answers["all 999999999"].rows[50].id)
settle("umbau-protokoll-alt")
click("@newest")
step({chars = {string.byte("mira", 1, -1)}})
step({key = key.enter})
settle("umbau-suche")
assert(#inbox.garage.answers["all 999999999 mira"].rows == 33, "Thirty changes by Mira and three with Mira at the wheel")

-- A mechanic of a lower grade loses the log at once, and the end of the shift closes the app.
test.shift(me, 12)
shop:update()
settle()
assert(not has("@tab 2") and has("@car 21"))
window.resize(560, 420)
settle("umbau-klein")
click("@car 21")
settle("umbau-klein-wagen")
click("@build")
for tab = 1, #hud.preview.tabs do
    build("tab", tab)
    step(nil, "umbau-klein-" .. tab)
end
test.shift(me)
shop:update()
step()
assert(not hud.preview)
step({key = t})
assert(not has("tuning"))
clock.now = real
print("PASS tiefgang | rights, tablet, fuel, repair, drawing board, history, log, search and small screen")
