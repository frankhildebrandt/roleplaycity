local Layout = require("games.linden.map.layout")
local test = require("tests.device_client")
local client, me, guest = test.client, test.me, test.guest
local hud, session, voice = client.hud, client.session, client.voice
local inbox, step, click = session.inbox, test.step, test.button
local config = require("games.linden.devices.config")
assert(hud.notifications == config.notifications)
hud.notifications = true
local v, p, t = string.byte("V"), string.byte("P"), string.byte("T")
local function press(code, capture) step({key = code}, capture) end

step()
step(nil, "spiel")
assert(not hud.device and not hud.peekBox)
client.editor.failure = clock.now() - 0.5
step()
assert(hud.peekBox and hud.alert.icon == "editor")
client.editor.failure = nil
hud.alert.at = clock.now() - 10
press(p, "telefon")
click("contacts", "kontakte")
click("near", "umgebung")
click("offer 2", "angebot")
assert(inbox.offered and test.peer.invite)
click("cancel")
press(key.escape)
test.remote("offer 1")
inbox.alert.at = clock.now() - 0.6
step(nil, "hinweis")
assert(hud.peekBox and not hud.device)
step({x = hud.peekBox.x + 120, y = hud.peekBox.y + 46}, "anfrage")
assert(hud.app == "contacts")
click("agree " .. guest.number, "telefonbuch")
click("thread " .. guest.number)
local contact = assert(inbox.contacts[guest.number])
step({chars = {80, 84, 86, 32, 220, 223}, key = p, hold = v})
assert(contact.draft == "PTV Üß" and not voice.mic and hud.app == "thread")
press(key.backspace)
assert(contact.draft == "PTV Ü")
contact.draft = "Grüße aus dem Café!"
me.credits, me.refill = 0, test.sim.tick + 30
press(key.enter, "sendefehler")
assert(not contact.pending and contact.draft == "Grüße aus dem Café!" and not next(contact.history))
click("send")
assert(contact.draft == "" and #contact.history == 1 and not hud.banner)
click("pin")
guest.x, guest.z = 1303, -2412
session.players = {me}
test.remote("text " .. me.number .. " Bin schon am See. Kommst du mit ins Seehaus?")
test.remote("pin " .. me.number)
step(nil, "chat")
assert(inbox:unread() == 0 and #contact.history == 4)
click("mark 4", "treffpunkt")
assert(hud.device == "tablet" and hud.map.pin and hud.map.pin.x == 1303)
local go = Layout.new(hud.map, me).go
local frame = hud.frame
step({x = frame.x + frame.scale * go.cx, y = frame.y + frame.scale * (hud.map.top + go.cy)})
assert(session.last == "app device 0" and not hud.device and me.z < -2300 and me.z ~= guest.z)
press(key.tab, "ankunft")
assert(hud.map.pin and hud.map.zoom == 24)
click("clear")
assert(not hud.map.pin and not hud.meeting)
press(key.tab)
assert(not hud.device)
press(t, "tablet")
click("help", "handbuch")
click("home")
click("audio", "ton")
click("notifications")
assert(not hud.notifications)
click("close")
test.remote("call " .. me.number)
inbox.alert.at = clock.now() - 0.75
step(nil, "lautlos")
assert(not hud.device and not hud.peekBox)
press(key.f2, "anruf")
local token = assert(inbox.call.key)
click("pick " .. token, "leitung")
assert(inbox.line == token and me.state.device == 3)
step({hold = v})
assert(voice.mic and session.destination == token)
click("mute")
assert(voice.muted and not voice.mic)
click("mute")
click("close")
step({hold = v}, "telefonat")
assert(not hud.device and me.state.device == 3 and voice.mic)
test.remote("hang " .. token)
step({hold = v})
assert(not voice.mic and not inbox.line and not me.state.device)
step({hold = v})
assert(not voice.mic and session.destination == token)
step()
step({hold = v})
assert(voice.mic and session.destination == "room")
step({hold = v, blur = true})
step({hold = v})
assert(not voice.mic)
step()
assert(test.stats.opens == test.stats.closes)
window.resize(560, 420)
press(p, "klein")
click("messages")
click("thread " .. guest.number, "chat-klein")
test.remote("text " .. me.number .. " " .. string.rep("W", 180))
step({wheel = 1}, "verlauf")
assert(hud.scroll > 0)
click("latest")
test.remote("pin " .. me.number)
local mark = "mark " .. #contact.history
test.remote("pin " .. me.number)
step({wheel = 1})
local pin = test.area(mark)
assert(pin.y + pin.h < test.area("latest").y)
test.remote("text " .. me.number .. " Bin unterwegs!")
step()
assert(test.area(mark).y == pin.y)
click("latest")
assert(hud.scroll == 0)
press(key.f4)
click("map", "karte-klein")
step({x = 0, y = 0})
assert(not hud.device)
press(p)
click("audio")
click("notifications")
click("close")
test.remote("call " .. me.number)
inbox.alert.at = clock.now() - 0.5
step(nil, "klingeln")
assert(hud.peekBox)
inbox.alert.at = clock.now() - 8
step()
assert(not hud.peekBox and inbox.call)
press(p)
click("hang " .. inbox.call.key)
assert(not inbox.call and not client.quit)
press(key.escape)

-- An ordinary Lua app can offer local actions on either device without changing engine input.
local apps = require("games.linden.devices.apps")
apps.screens.test = {
    title = "Treff", icon = "contacts", color = 0x236b79,
    control = function(view, ui, dt)
        assert(view.me == me and ui == hud and dt >= 0)
        return true
    end,
    draw = function(ui, view)
        ui:button("@hello", "Grüße aus " .. view.location, 28, 107, ui.w - 56, 48)
    end,
    press = function(action, view, ui)
        assert(action == "hello" and view.me == me)
        ui.dispatch("wave")
        ui:dismiss()
    end,
}
for _, device in ipairs({"phone", "tablet"}) do
    local initial = #apps[device]
    local capacity = device == "phone" and 8 or 12
    while #apps[device] < capacity do table.insert(apps[device], "help") end
    table.insert(apps[device], "test")
    press(device == "phone" and p or t)
    click("page 2")
    click("test")
    for _, letter in ipairs({"P", "T", "H", "V"}) do
        step({key = string.byte(letter), hold = v})
        assert(hud.app == "test" and not voice.mic)
    end
    me.state.wave = 0
    click("@hello")
    assert(not hud.device and me.state.wave == 2)
    while #apps[device] > initial do table.remove(apps[device]) end
end
apps.screens.test = nil
print("PASS devices | contact, draft, chat, pin, travel, call, focus, mute, notification, small screen")
