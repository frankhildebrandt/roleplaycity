local Calculator = require("games.linden.devices.calculator")
local Clock = require("games.linden.devices.clock")
local Phonebook = require("games.linden.social.phonebook")
local Weather = require("games.linden.devices.weather")
local test = require("tests.device_client")
local client, me, guest, peer = test.client, test.me, test.guest, test.peer
local hud, inbox, step, click = client.hud, client.session.inbox, test.step, test.button
local p, t = string.byte("P"), string.byte("T")
local function press(code, capture) step({key = code}, capture) end
local function type(text) step({chars = {text:byte(1, -1)}}) end
local function app(name, capture)
    if hud.app ~= "home" then click("home") end
    click("page 2")
    click(name)
    step(nil, capture)
end

local Environment = require("games.linden.environment")
local shower = {kind = 2, born = 0, stop = 900, x = -2000, z = 0, vx = 5, vz = 0, radius = 900, power = 1}
local climate = Environment.preview(16, 400, nil, nil, 0)
climate.base, climate.cells = climate.weather, {shower}
client.world.environment = climate
hud.notifications = true
step()
press(p, "app-start")
assert(hud.pages == 2)
step({wheel = -1}, "app-raster")
assert(hud.page == 2)
step({wheel = 1})
assert(hud.page == 1)

-- Two figures get to know each other over a dialled number.
click("calls")
click("@tab 2")
type("12a4")
assert(hud:sheet("calls").number.value == "124")
for _ = 1, 3 do press(key.backspace) end
type(guest.number)
step(nil, "app-tasten")
click("@write")
assert(hud.app == "thread" and hud.number == guest.number and inbox.contacts[guest.number].stranger)
type("Hallo!")
press(key.enter)
assert(peer.contacts[me.number].history[1].text == "Hallo!" and peer.contacts[me.number].stranger)
test.remote("text " .. me.number .. " Wer schreibt da?")
click("contact " .. guest.number, "app-fremd")
click("@name")
type("Mira West")
press(key.enter)
assert(inbox.contacts[guest.number].name == "Mira West")
step(nil, "app-kontakt")
click("back")
assert(hud.app == "thread")
test.remote("card " .. me.number .. " " .. me.number)
test.remote("save " .. me.number .. " Frank")
click("contact " .. guest.number)
click("@share")
click("back")
click("@block")
assert(inbox.contacts[guest.number].blocked)
click("@block")
click("dial")
step()
assert(hud.app == "call" and inbox.call.state == "outgoing")
test.remote("pick " .. peer.call.key)
test.remote("speaker 1")
step(nil, "app-lautsprecher")
assert(inbox.call.public)
test.remote("hang " .. peer.call.key)
step()
test.remote("call " .. me.number)
test.remote("hang " .. peer.call.key)
click("home", "app-hinweise")
assert(inbox.missed == 1)
click("notices", "app-mitteilungen")
assert(inbox.fresh == 0)
click("home")
click("calls")
click("@tab 1", "app-anrufe")
assert(#inbox.calls == 2 and inbox.calls[1].missed and inbox.calls[2].out and inbox.missed == 0)

app("weather", "app-wetter")
assert(Weather.look(climate, 0, 0, 0) == "Gewitter" and Weather.look(climate, 0, 12400, 0) == "Klar")
assert(Weather.describe({1, 1, 0.4, 1, 1}, 0) == "Gewitter" and Weather.describe({1, 1, 0.4, 1, 1}, 1) == "Schnee")
assert(Weather.describe({0.17, 0, 0.035, 0, 0}, 0, true) == "Sternenklar")

-- The alarm follows the clock of the island, the timer the clock on the wall.
app("clock", "app-wecker")
click("@hour 1")
click("@minute -1")
assert(hud.memory:get("alarm") == "475")
click("@arm")
click("close")
climate.stamp = 474 * 60 + 5
step()
assert(not hud.tone)
climate.stamp = 475 * 60 + 5
step()
assert(hud.tone.name == "wecker" and inbox.alert.detail == "Es ist 07:55")
local rung = hud.tone
step()
assert(hud.tone == rung)
press(p)
press(key.escape)
press(p)
app("clock")
click("@tab 2")
click("@take 3")
click("@run")
hud:sheet("clock").ends = clock.now() - 0.1
step(nil, "app-timer")
assert(hud.tone ~= rung and not hud:sheet("clock").ends)
click("@tab 3")
click("@toggle")
hud:sheet("clock").since = clock.now() - 83
click("@toggle", "app-stoppuhr")
click("@clear")
assert(not hud:sheet("clock").spent)

app("calculator")
step({chars = {("12,5*4"):byte(1, -1)}})
press(key.enter, "app-rechner")
local state = hud:sheet("calculator")
assert(state.entry == "50")
local function calculate(keys)
    Calculator.enter(state, "C")
    for label in keys:gmatch(".") do Calculator.enter(state, label) end
    return state.entry
end
assert(calculate("0,1+0,2=") == "0,3" and calculate("7/0=") == "Fehler" and calculate("7/0=5") == "5")
assert(calculate("2+3x4=") == "20" and calculate("9-10=") == "-1" and calculate("50%") == "0,5" and calculate("12<<<") == "0")

app("notes")
click("@note 1")
type("Boot streichen, Farbe bei Korn & Koje holen")
step(nil, "app-notiz")
click("back", "app-notizen")
assert(hud.memory:note(1) == "Boot streichen, Farbe bei Korn & Koje holen")
click("@note 1")
type("!")
press(key.escape)
assert(hud.memory:note(1):sub(-1) == "!" and not hud.device)
press(p)
app("notes")
click("@note 1")
click("@ask")
click("@erase")
assert(hud.memory:note(1) == "")

app("news")
click("@new")
type("Wer hat am Kai einen roten Schal verloren?")
step(nil, "app-schreiben")
click("@publish")
assert(#inbox.boards.news.list == 1 and not inbox.boards.news.writing)
test.sim.tick = test.sim.tick + 3000
test.remote("board news")
test.remote("write news Heute Abend spielt die Band im Anker. Kommt alle vorbei, der erste Tee geht aufs Haus!")
test.remote("like 1 1")
step()
click("@like 2")
step(nil, "app-post")
assert(inbox.boards.news.list[1].liked and inbox.boards.news.list[2].count == 1)
click("@reply 2")
assert(inbox.boards.news.writing.value == "@Mira ")
click("@cancel")
click("@delete 1")
assert(#inbox.boards.news.list == 1)

test.sim.tick = test.sim.tick + 3000
test.remote("write ads Altes Ruderboot, zwei Riemen, 300 EUR")
app("ads", "app-anzeigen")
click("@write 3")
assert(hud.app == "thread" and hud.number == guest.number)

test.sim.tick = test.sim.tick + 3000
app("rescue")
step(nil, "app-hotlines")
assert(#inbox.lines == 3 and hud.app == "rescue")
click("@to 1")
type("Einbruch bei Korn & Koje")
step(nil, "app-notruf")
click("@send")
assert(not inbox.alarm or not inbox.alarm.pending)
test.shift(me, 1)
app("rescue", "app-anmelden")
click("@desk 1")
assert(inbox.hotline)
test.remote("alarm 1 Prügelei vor dem Anker, zwei Leute, einer liegt am Boden und rührt sich nicht mehr")
app("rescue", "app-einsatz")
assert(#inbox.cases == 2)
click("@take " .. inbox.cases[1].id)
assert(inbox.cases[1].helper == "Frank")
click("@map " .. inbox.cases[1].id)
assert(hud.app == "map" and hud.map.pin.name == "Hotline Mira")
press(key.escape)
test.shift(me)
client.world.exchange.hotline:update()
assert(not inbox.hotline and #inbox.cases == 0)

inbox:receive("econ state ready - " .. require("games.linden.economy.record").encode(require("games.linden.economy.record").new()))
press(p)
app("bank", "app-bank")
click("@choose")
click("@to " .. guest.number)
hud:sheet("bank").waiting = nil
type("12,50")
step(nil, "app-betrag")
click("@review", "app-pruefen")
click("@pay")
assert(client.session.last:match("^app econ %d+ wire " .. guest.number .. " 1250$"))
local sent = client.session.last
click("@pay")
assert(client.session.last == sent, "A pending transfer must not be sent twice")
click("back")

app("look", "app-anzeige")
click("@wall streets")
click("@dark")
click("@ring")
assert(hud.memory:get("wall") == "streets" and hud.memory:get("ring") == "kai" and hud.tone.name == "ringkai")
step(nil, "app-dunkel")
click("home", "app-stadtplan")
click("contacts", "app-kontakte-dunkel")
click("thread " .. guest.number, "app-chat-dunkel")
press(key.escape)
press(t, "app-tablet")
step({wheel = -1}, "app-tablet-raster")
for _, wall in ipairs({"evening", "night", "mist", "shore"}) do
    hud.memory:set("wall", wall)
    step({wheel = 1}, "app-" .. wall)
end
click("page 2")
click("news", "app-tablet-post")
press(key.escape)

-- The camera needs a free view, so the phone is put away first.
press(p)
click("page 2")
click("camera")
assert(not hud.device and (not client.photos or client.photos.mode == "finder"))

-- Every app also fits the smallest window.
if client.photos then client.photos:close(client) end
window.resize(560, 420)
for _, device in ipairs({"phone", "tablet"}) do
    press(device == "phone" and p or t)
    for _, name in ipairs(require("games.linden.devices.apps")[device]) do
        if name ~= "camera" and name ~= "editor" then
            hud.device = device
            hud:show(name, client.style.view(client))
            step(nil, device == "phone" and "app-klein-" .. name or nil)
        end
    end
    press(key.escape)
end
print("PASS apps | keypad, contact, log, clock, notes, calculator, boards, emergency, bank, look, camera, small screen")
