-- The mail app on phone and tablet, from the first address to an answer.
local test = require("tests.device_client")
local client, me, guest, peer, sim = test.client, test.me, test.guest, test.peer, test.sim
local hud, step, click = client.hud, test.step, test.button
local mail = client.session.inbox.mail
local function press(code, capture) step({key = code}, capture) end
local function type(text) step({chars = {text:byte(1, -1)}}) end
local function wait() sim.tick = sim.tick + 1200 end

-- The app leaves a short time between two questions to the server.
local function load(capture)
    for _ = 1, 3 do
        hud:sheet("mail").askedAt = nil
        step()
    end
    step(nil, capture)
end

hud.notifications = true
step()
press(string.byte("I"))
step({wheel = -1}, "mail-startbildschirm")
if hud.pages > 1 then click("page 2") end
click("mail", "mail-neu")
type("Kutter.7")
step(nil, "mail-adresse")
press(key.enter)
step(nil, "mail-leer")
assert(mail.address == "kutter.7" and hud.app == "mail")

-- Two mails arrive, one of them while the app is open.
test.remote("mail claim gewitter-am-see")
local text = "Hallo,\n\nder Kutter läuft am Montag um acht aus. Bring eine warme Jacke mit und sag Mo Bescheid, falls du schon am Sonntag auf der Insel bist.\n\n"
    .. ("Wir fahren zuerst zum Nordkap und danach an der Küste entlang bis zum Silbersee. "):rep(12) .. "\n\nBis dann\nMira"
test.remote("mail send kutter.7\tAusfahrt am Montag und was du dafür alles einpacken solltest\n" .. text)
wait()
test.remote("mail send kutter.7\tFundsache\nDein Schlüssel liegt im Café.")
assert(mail.unread == 2)
step(nil, "mail-eingang")
load("mail-eingang")
local first = mail.answers["list in"][2].id
click("@open " .. first)
load("mail-lesen")
assert(mail.unread == 1)
for _ = 1, 40 do step({wheel = -1}) end
step(nil, "mail-ende")

-- The answer knows its reader. Enter begins a new line, and closing the phone keeps the draft.
click("@reply")
type("Bin dabei.")
press(key.enter)
press(key.enter)
type("Gruss, Jo")
step(nil, "mail-antwort")
local draft = hud:sheet("mail").drafts[first]
assert(draft.body.value == "Bin dabei.\n\nGruss, Jo" and draft.to.value == "gewitter-am-see@packetrow.klint")
local function continue()
    press(string.byte("I"))
    -- A fresh notice of the app opens it at once.
    if hud.app == "home" then
        if hud.pages > 1 then click("page 2") end
        click("mail")
    end
    load()
    click("@open " .. first)
    load("mail-fortsetzen")
    click("@reply")
end
press(key.escape)
continue()
local service = client.world.exchange
service.mail.outbox.database = {failed = true}
click("@send", "mail-speicherfehler")
step(nil, "mail-speicherfehler")
assert(hud.banner.failed and not mail.pending and draft.body.value ~= "" and hud:sheet("mail").page.draft == draft)

-- On its way a draft is locked, and letters are no shortcuts either. Without an answer it is free again, and it even
-- outlasts a lost connection.
service.mail.outbox.database = {confirm = function() end}
click("@send")
local written = draft.body.value
step({key = string.byte("T"), chars = {84}}, "mail-unterwegs")
press(key.enter)
assert(mail.pending == draft and draft.body.value == written and hud.device == "phone" and hud.app == "mail")
draft.at = draft.at - 10
step(nil, "mail-ohne-antwort")
assert(not mail.pending and hud.banner.failed)
hud:reset()
continue()
assert(hud:sheet("mail").page.draft == draft and draft.body.value == written)
service.mail.outbox.database, service.mail.outbox.pending = nil, {}
wait()
click("@send")
step(nil, "mail-gesendet")
assert(not hud:sheet("mail").drafts[first] and hud:sheet("mail").page.name == "letter" and peer.mail.unread == 1)
click("@block")
load("mail-blockiert")
click("back")
click("@tab 2")
load("mail-ausgang")
click("@tab 3")
load("mail-konto")
click("@allow gewitter-am-see")
load()
assert(#mail.answers.blocks == 0)

-- The same on the tablet, and on a small window.
click("@tab 1")
press(string.byte("T"))
click("page 2")
click("mail")
load("mail-tablet")
click("@open " .. first)
load("mail-tablet-lesen")
click("@ask")
click("@delete")
load()
assert(#mail.answers["list in"] == 1)
click("@new")
type("x")
press(key.tab)
type("Ohne Adresse")
step(nil, "mail-tablet-schreiben")
window.resize(560, 420)
step()
step(nil, "mail-klein")
click("@ask")
click("@discard")
assert(not hud:sheet("mail").drafts.new)
print("PASS mail | address, inbox, reading, answer, draft, failure, block, delete, tablet, small screen")
