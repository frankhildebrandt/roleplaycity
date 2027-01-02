-- check3d files. Two people on duty work with the tablet, a third one pays the fine.
local test = require("tests.device_client")
local Money = require("games.linden.economy.record")
local Kit = require("tests.luggage")
local Condition = require("games.linden.replication.condition")
local Fleet = require("games.linden.admin.fleet")
local Road = require("games.linden.ownership.road")
local Tuning = require("games.linden.vehicles.tuning")
local client, me, guest, peer = test.client, test.me, test.guest, test.peer
local hud, inbox, step, click = client.hud, client.session.inbox, test.step, test.button
local p, t = string.byte("I"), string.byte("T")
local records = client.world.exchange.records
local function press(code, capture) step({key = code}, capture) end
-- Type letters of Latin-1, given as UTF-8.
local function type(text)
    local chars = {}
    for letter in text:gmatch("[%z\1-\127\194-\195][\128-\191]*") do
        local first, second = letter:byte(1, 2)
        chars[#chars + 1] = second and (first - 192) * 64 + second - 128 or first
    end
    step({chars = chars})
end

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

press(t)
assert(not has("files"), "Civilians must not see the files")
press(key.escape)
test.shift(me, 5)
test.shift(guest, 1)
records.units:update()
press(t, "akten-start")
click("files")
settle("akten-lage-leer")
assert(#inbox.files.units == 2 and #hud.app == 5)
click("@status 3")
assert(guest.unit.state == 1 and me.unit.state == 3)

-- A notice, a report about the guest and a case that belongs to it.
local function write(title, ...)
    click("@focus 1")
    type(title)
    for _, value in ipairs({...}) do
        press(key.tab)
        type(value)
    end
end
click("@new")
write("Neue Funkkanäle ab heute", "Die Streife nutzt Kanal 2, die Leitstelle bleibt auf 1. Bitte die Geräte im Spind tauschen.")
click("@save")
settle()
assert(records.store.records[1].title == "Neue Funkkanäle ab heute" and inbox.files.pages[2].name == "record")
click("@go 5")
settle("akten-berichte-leer")
click("@new")
click("@form 2")
write("Handtaschenraub am Kai", "Raub, Widerstand", "Die Person lief über die Brücke und wurde am Lindenkai gestellt.", "Eine rote Handtasche")
click("@add subject")
settle("akten-auswahl")
click("@search")
type("mira")
settle()
click("@person " .. guest.number)
click("@add people")
settle()
click("@person " .. me.number)
click("@plate")
type("rr 897")
click("@tag 1")
click("@tag 8")
step(nil, "akten-entwurf")

-- The draft survives putting the tablet away and a look at another section.
press(key.escape)
press(t)
click("files")
click("@go 1")
click("@draft")
click("@save")
settle("akten-bericht")
local report = records.store.records[2]
assert(report.subject == guest.number and report.plate == "RR 897" and report.tags == "Diebstahl,Flucht" and not inbox.files.draft)
assert(#report.values == 3 and report.values[3] == "Eine rote Handtasche" and inbox.files.pages[2].id == 2)

-- Somebody else saves first. The own text only replaces it after another tap.
click("@edit")
click("@focus 1")
type(" zwei")
local Wire = require("games.linden.records.wire")
report.writer = guest.number
test.remote("file save " .. Wire.row(2, 1, "festnahme", 0, guest.number, "", "", "", "") .. "\nRaub\nkurz\n\n")
click("@save")
settle("akten-konflikt")
assert(report.title == "Raub" and inbox.files.draft.revision == 2 and inbox.files.draft.over)
click("@save")
settle()
assert(report.title == "Handtaschenraub am Kai zwei" and report.revision == 3)

click("@go 6")
settle()
click("@new")
write("Serie rund um die Brücke", "Drei Fälle in einer Woche, immer zwischen acht und zehn Uhr abends.")
click("@add links")
settle()
click("@read 2")
click("@private")
click("@save")
settle("akten-fall")
click("@read 2")
settle()
assert(inbox.files.pages[#inbox.files.pages].id == 2 and inbox.files.answers.record.back[1].name == "Serie rund um die Brücke")
click("@go 7")
settle()
click("@new")
write("Mira gesucht", "Raub am Kai", "Lindenkai, rote Jacke")
click("@add subject")
settle()
click("@person " .. guest.number)
click("@save")
settle()
assert(peer.alert.title == "Neue Fahndung")

-- The person with a note, marks and a fine.
click("@go 3")
settle("akten-personen")
click("@person " .. guest.number)
settle()
click("@note")
click("@mark 3")
click("@text")
type("Kennt jeden Winkel am Hafen. Zu zweit hingehen.")
step(nil, "akten-notiz")
click("@save")
settle()
click("@ticket")
for _ = 1, 2 do click("@more beleidigung") end
click("@more parken")
click("@less parken")
click("@discount 25")
step({wheel = -3})
click("@more raub")
step(nil, "akten-bussgeld")
click("@issue")
settle("akten-person")
local bill = records.tickets.list[1]
assert(bill.person == guest.number and bill.cents == 127500 and #peer.bills == 1 and bill.offences == "raub:1,beleidigung:2")
click("@go 8")
settle("akten-haft")
click("@release 1")
assert(not bill.released)
click("@release 1")
settle()
assert(bill.released)

-- The registers, the licences and the evidence room.
local police = client.world.exchange.police
guest.economy.pocket = Kit.fill("pocket", {pistol = 1})
police.firearms:follow(guest)
local left = {serial = "TV-00000", good = "pistol", state = police.firearms.laid, at = clock.unix(), bag = "left"}
table.insert(police.firearms.list, left)
police.exhibits:add({kind = "item", good = "knife", person = guest.number, origin = "Mira", officer = "Frank"})
police.exhibits:add({kind = "casing", amount = 3, serial = "TV-00001", origin = "Lindenkai", officer = "Frank"})
click("@go 10")
settle("akten-fahrzeuge")
assert(#inbox.files.answers.cars.rows > 0)
click("@kind arms")
settle("akten-waffen")
assert(#inbox.files.answers.arms.rows == 2)
click("@person " .. guest.number)
settle()
click("@licence arms 1")
click("@licence arms 1")
settle("akten-person-papiere")
assert(police.licences:valid(guest.number, "arms") and peer.alert.detail:find("Waffenschein"))
click("@go 11")
settle("akten-asservate")
click("@open 2")
settle()
click("@text")
type("Drei Hülsen neben dem Kiosk")
click("@save")
settle("akten-asservat")
assert(police.exhibits.byID[2].label == "Drei Hülsen neben dem Kiosk")
click("@destroy")
assert(police.exhibits.byID[2])
click("@destroy")
settle()
assert(not police.exhibits.byID[2] and has("back"))

-- A car close by goes to the yard of Hookline, and the police gives it free again.
local world = test.sim.world
local function issue(kind, dx, dz)
    local deed = world.deeds:issue(require("games.linden.jobs.roster").figure(guest), kind, Tuning.stock, Condition.new, "osttor")
    Road.bring(world, deed, {id = Fleet.available(world.vehicles, nil, kind), pose = {x = me.x + dx, z = me.z + dz, yaw = 0}})
    return deed
end
local taken, other = issue(2, 6, 4), issue(5, -7, 9)
click("@go 12")
settle("akten-hof-leer")
assert(#inbox.files.answers.yard.near == 2)
click("@tow " .. taken.plate)
settle("akten-auftrag-leer")
click("@order")
assert(taken.car)
click("@reason verkehr")
click("@lock")
step(nil, "akten-auftrag")
click("@order")
settle("akten-hof")
assert(taken.impound.locked and inbox.files.pages[#inbox.files.pages].name == "yard" and peer.alert.title == "Abgeschleppt")
click("@free " .. taken.plate)
assert(taken.impound.locked)
click("@free " .. taken.plate)
settle("akten-hof-frei")
assert(not taken.impound.locked)
click("@tow " .. other.plate)
settle()
click("@reason parken")
click("@order")
settle()
assert(other.impound and not other.impound.locked)

test.remote("file chat Bin gleich am Kai, braucht ihr noch jemanden?")
assert(inbox.files.unread == 1)
click("@go 13")
settle()
type("Ja, komm zur Brücke.")
press(key.enter)
settle("akten-chat")
assert(#inbox.files.answers.chat == 2 and not inbox.files.unread)
click("@go 14")
settle("akten-protokoll")
test.remote("alarm 1 Prügelei vor dem Anker")
click("@go 2")
settle("akten-anmelden")
click("@desk 1")
settle("akten-einsaetze")
click("@take 1")
assert(me.unit.state == 2)
click("@go 1")
settle("akten-lage")
click("@read 1")
settle()
click("back")
assert(hud.app == "files" and #inbox.files.pages == 1)

-- Command reads the call list of a person. A change elsewhere must not read it again, a new visit does.
local function looks()
    local count = 0
    for _, entry in ipairs(records.journal.lists[1]) do
        if entry.action == "Anrufliste gelesen" then count = count + 1 end
    end
    return count
end
client.world.exchange.history:keep(guest.number, me.number, true, false, 83)
client.world.exchange.history:keep(guest.number, "5550199", false, true, -1)
click("@go 3")
settle()
click("@person " .. guest.number)
settle()
click("@calls")
settle("akten-anrufe")
assert(#inbox.files.answers.calls.rows == 2 and looks() == 1)
inbox:receive("file changed")
settle()
assert(looks() == 1)
click("back")
click("@calls")
settle()
assert(looks() == 2)
click("back")
click("back")

-- The clinic sees its own sections, and the end of the shift closes everything.
hud.memory:set("dark", "1")
test.shift(me, 9)
records.units:update()
settle("akten-klinik")
assert(has("@go 4") and not has("@go 7") and not has("@go 9"))
click("@go 4")
settle()
click("@new")
step(nil, "akten-behandlung")
click("@discard")
click("@discard")
test.shift(me)
records.units:update()
step()
assert(hud.app == "home" and not has("files") and not inbox.files.units)
press(key.escape)

-- A fine on the own phone needs two taps.
hud.memory:set("dark", "0")
me.economy = Money.new()
records.tickets:issue(me.number, {tempo = 2}, 0, "Mira", guest.number)
records:bills(me)
inbox:receive("econ state ready - " .. Money.encode(me.economy) .. " -")
press(p)
click("page 2")
click("bank")
settle()
hud:sheet("bank").waiting = nil
click("@fine 2", "akten-rechnung")
click("@fine 2")
assert(client.session.last:match("^app econ %d+ fine 2$"))
press(key.escape)

-- Every page also fits the smallest window.
test.shift(me, 3)
records.units:update()
window.resize(560, 420)
press(t)
click("files")
for i = 1, 14 do
    if has("@go " .. i) then
        click("@go " .. i)
        settle("akten-klein-" .. i)
    end
end
clock.now = real
print("PASS files | notices, reports, conflict, cases, warrants, people, fines, custody, registers, exhibits, towing, chat, log, clinic, small screen")
