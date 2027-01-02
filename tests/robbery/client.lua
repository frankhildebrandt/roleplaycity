-- The screen of a robbery: the rows for everybody in front, the exact requests, the way out of the scene, and a line for
-- every word of the server.
local Gamepad = require("games.linden.gamepad")
local Inbox = require("games.linden.robbery.inbox")
local Layouts = require("games.linden.gamepad.layouts")
local Police = require("games.linden.police.inbox")
local Robbery = require("games.linden.robbery.service")
local Screen = require("tests.robbery.screen")
local Surrender = require("games.linden.robbery.surrender")
local Words = require("games.linden.robbery.words")
local shift = require("tests.shift")
local d = Screen.new()
local s, inbox = d.s, d.inbox
local ben, ida, police = s.ben, s.ida, inbox.police
local Z, F = ("Y"):byte(), ("F"):byte()

-- There is nothing to do with somebody who just stands there, and no hint says so.
d:step()
assert(not d:reads("Z    ·"))
d:press(Z)
assert(not d:menu() and d:reads("Hier ist gerade nichts zu tun."))

-- Raised hands open the menu. Only what is carried can tie, and nobody reads the name of a stranger.
s:surrender(ida)
d:step(nil, 7)
assert(d:reads("Z    ·    Person ergibt sich"))
d:press(Z)
d:step()
assert(d:rows(true) == "Person vor dir | Fesseln mit Kabelbinder | Fesseln mit Seil | Durchsuchen", d:rows(true))
assert(d:reads("SZENE") and d:reads("3 dabei") and not d:reads("Ida") and not d:reads("POLIZEI"))

-- A bystander who is closer hides neither the hint nor the rows, and Tab still turns to them.
d:press(Z)
s:put(s.doctor, ben.x + 0.3, ben.z - 0.7)
d:step()
assert(d:reads("Z    ·    Person ergibt sich"))
d:press(Z)
d:step()
assert(d:menu().person.id == ida.id and d:rows():find("Durchsuchen"))
d:press(key.tab)
assert(d:menu().person.id == s.doctor.id and not d:rows():find("Durchsuchen"))
d:press(Z)
s:put(s.doctor, ben.x + 40, ben.z)
d:step()

-- The list of whoever had this place on the server before is not shown.
police.bags = {id = ida.id, cash = 100, bags = {}}
d:press(Z)
assert(d:pick("Nochmals durchsuchen") == "raid search " .. ida.id and not police.bags)
d:step()
assert(d:rows() == "Zurück")
d:press(F)
d:pick("Zurück")

-- A newcomer stays protected, and the step that began says why it ends.
local newcomers = s.raids.newcomers
function newcomers.protected(_, player) return player == ida end
assert(d:pick("Durchsuchen") == "raid search " .. ida.id and d:menu().page == "loot")
d:step(nil, 0.1)
assert(d:reads("noch geschützt"))
newcomers.protected = function(_, player) return player == ben end
d:pick("Zurück")
d:pick("Fesseln mit Seil")
d:step(nil, 0.1)
assert(d:last() == "raid tie " .. ida.id .. " 2" and d:reads("Du bist noch neu hier"))
newcomers.protected = nil

-- The bar names the step, and lowered hands end it with the reason of the robbery.
assert(d:pick("Fesseln mit Kabelbinder") == "raid tie " .. ida.id .. " 1")
assert(police.task.title == "tie" and d:reads("Person fesseln") and d:reads("F   Abbrechen"))
ida.nextAction = nil
assert(s.sim:action(ida, "cancel"))
d:step(nil, 0.4)
assert(not police.task and d:reads("Die Person hat sich nicht ergeben."))
d:step(nil, 0.1)
assert(d:rows(true) == d:menu().idle)
s:surrender(ida)
d:step(nil, 1)
d:pick("Fesseln mit Kabelbinder")
d:press(F)
assert(d:last() == "police stop" and not police.task)
d:pick("Fesseln mit Kabelbinder")
d:step(nil, 4.5)
assert(ida.state.tie == 1)
d:step()
assert(d:rows(true) == "Person vor dir | Durchsuchen | Fesseln lösen", d:rows(true))

-- The list tells how much of the cash is still possible. Every row takes what it names.
s:change(ida, function(e) e.cash = 81250 end)
d:pick("Durchsuchen")
d:step(nil, 0.1)
assert(d:rows() == "Zurück" and d:reads("Person durchsuchen"))
d:step(nil, 5.5)
assert(d:reads("Durchsuchung  ·  Enter nimmt an dich") and d:reads("Bargeld  ·  812,50 EUR") and d:reads("noch 500,00 EUR"))
assert(d:pick("5 × Hafennebel") == "raid take " .. ida.id .. " pocket haze")
assert(police.task.title == "rob" and d:reads("Sachen nehmen"))
d:step(nil, 3.5)
assert(d:reads("Genommen: 5 × Hafennebel") and not d:rows():find("Hafennebel"))
assert(d:pick("Bargeld  ·  812,50 EUR") == "raid take " .. ida.id .. " cash")
d:step(nil, 3.5)
assert(d:reads("Bargeld  ·  312,50 EUR") and d:reads("noch 0,00 EUR"))
d:pick("Bargeld  ·  312,50 EUR")
d:step(nil, 3.5)
assert(d:reads("Mehr als 500 EUR"))
d:press(key.escape)
assert(d:menu().page == "main" and d:rows():find("Nochmals durchsuchen"))

-- The word of the person ends the menu of the robber as well, and a saved contact has a name.
inbox.contacts["100009"] = {number = "100009", name = "Ida Nord", slot = ida.id, history = {}}
d:step()
assert(d:rows(true):find("^Ida Nord | "))
inbox.contacts["100009"].stranger = true
d:step()
assert(d:rows(true):find("^Person vor dir | "))
inbox.contacts["100009"] = nil
d:pick("Fesseln lösen")
assert(d:last() == "raid cut " .. ida.id and police.task.title == "cut")
s.sim.service:receive(ida, "raid stop")
d:step(nil, 0.1)
assert(d:reads("Die Person hat Stopp gesagt") and not ida.state.tie)
d:press(Z)
s.raids.ledger.list = {}

-- Somebody unconscious can be searched too. Handcuffs leave no room for a tie.
s:faint(ida)
d:step(nil, 7)
assert(d:reads("Z    ·    Bewusstlose Person"))
ida.state.cuffs = 2
d:press(Z)
d:step()
assert(d:rows() == "Sachen nehmen | Nochmals durchsuchen", d:rows())
d:press(Z)
ida.state.cuffs = nil

-- On duty the menu belongs to the police. Without the right to arrest it offers the rows of everybody else.
shift(ben, 1)
inbox.job = {base = 1, rights = ben.rank.rights, doors = {}}
local count = #d.sent
d:press(Z)
d:step()
assert(d:reads("POLIZEIARBEIT") and d:rows():find("Handschellen") and not d:rows():find("Fesseln mit") and #d.sent == count)
d:press(Z)
shift(ben, nil)
ben.state.duty, inbox.job = nil, nil
ida.economy.rest, ida.state.ragdoll = 0, nil
d:step(nil, 1)

-- Now it is the other way round. Raised hands name both ways out, a tie names the work at it.
s:surrender(ben)
d:step(nil, 7)
assert(d:reads("Du ergibst dich") and d:reads("X   ·   Hände runter") and d:reads("Z   ·   Stopp"))
d:press(Z)
assert(d:rows(true):find("^Du ergibst dich | Stopp, Szene beenden"))
d:press(Z)
s:stock(ida, {ziptie = 5})
s:face(ida, ben)
d:raid("tie " .. ben.id .. " 1")
assert(d:reads("Jemand fesselt dich."))
d:step(nil, 4.3)
assert(ben.state.tie == 1 and d:reads("Du bist gefesselt."))
d:step(nil, 7)
assert(Gamepad.stance(ben) == "bound" and Layouts.bound.dpdown == Z and Layouts.asleep.x == Z and Layouts.asleep.y == key.tab)
assert(d:reads("F   ·   Fesseln lösen (30 s)") and d:reads("Z   ·   Stopp") and not d:reads("Handschellen"))

-- Bound hands open no phone and reach no hotline, and the text speaks of a tie. Everybody else can call for help.
d:press("I")
assert(not d.client.hud.device and d:reads("Mit Fesseln geht das nicht."))
d:press(key.tab)
assert(not d.editor.active and d:reads("Mit Fesseln geht das nicht."))
s.f.sent = {}
s.sim.service:receive(ben, "alarm 1 Hilfe")
assert(#s.sim.service.hotline.cases == 0)
s.sim.service:receive(ida, "alarm 1 Jemand ist gefesselt")
assert(#s.sim.service.hotline.cases == 1)

-- F works at the tie and stops again. The menu offers the same, on a chair as well.
d:step(nil, 7)
d:press(F)
assert(d:last() == "raid loose" and police.task.title == "loose" and d:reads("Fesseln lösen"))
d:press(F)
assert(d:last() == "police stop" and not police.task and ben.state.tie)
ben.state.sitting = true
d:press(Z)
assert(d:rows(true) == "Du bist gefesselt | Stopp, Szene beenden | Fesseln lösen (30 s)", d:rows(true))
ben.raidCredits = nil
assert(d:pick("Fesseln lösen (30 s)") == "raid loose" and not d:menu() and police.task)
d:step(nil, 31)
assert(not ben.state.tie and d:reads("Deine Hände sind wieder frei."))
ben.state.sitting = false
s:face(ida, ben)

-- The victim reads what is gone, and the phone keeps it.
s:surrender(ben)
d:step(nil, 1)
ben.economy.cash = 1250
d:raid("search " .. ben.id)
assert(d:reads("Du wirst durchsucht."))
d:step(nil, 5.3)
d:raid("take " .. ben.id .. " cash")
assert(d:reads("Jemand nimmt dir etwas weg."))
d:step(nil, 3.3)
assert(d:reads("Dir wurde weggenommen: Bargeld 12,50 EUR") and inbox.notices[1].title == "Überfall")
assert(inbox.notices[1].detail == "Dir wurde weggenommen: Bargeld 12,50 EUR")

-- "Stopp" ends everything at once, also in the middle of the work at the tie.
d:raid("tie " .. ben.id .. " 1")
d:step(nil, 4.3)
ben.raidCredits = nil
d:press(F)
assert(police.task.title == "loose")
d:press(Z)
assert(ben.state.tie and d:pick("Stopp, Szene beenden") == "raid stop")
d:step(nil, 0.3)
assert(not ben.state.tie and not d:menu() and not inbox.raided and d:reads("Szene beendet."))

-- It also works while unconscious and tied, with the same two keys. A single press sends nothing.
s.raids.ledger.list = {}
s:face(ida, ben)
s:faint(ben)
inbox:receive("econ sleep 600")
d:step(nil, 7)
assert(inbox.paused and not d:reads("Stopp"))
d:raid("tie " .. ben.id .. " 1")
d:step(nil, 4.3)
assert(ben.state.tie and d:reads("Z   ·   Stopp") and d:reads("Bewusstlos") and d:reads("Du bist gefesselt."))
count = #d.sent
d:press(key.enter)
d:press(Z)
assert(#d.sent == count and d:reads("Enter   ·   Stopp, Szene beenden"))
d:press(Z)
d:press(key.enter)
assert(#d.sent == count and not d:reads("Enter   ·"))
d:press(Z)
d:press(string.byte("X"))
assert(d:reads("Figur sterben lassen?") and not d:reads("Stopp"))
d:press(key.escape)
assert(d:last() == "fate end no" and d:reads("Enter   ·   Stopp, Szene beenden") and d:reads("X   Figur sterben lassen"), d:screen())
ben.raidCredits = nil
d:press(key.enter)
d:step(nil, 0.1)
assert(d:last() == "raid stop" and not ben.state.tie and d:reads("Szene beendet.") and not d:reads("Z   ·"))

-- Awake and with free hands "Stopp" still counts for a while, and the screen and the gamepad know it.
ben.economy.rest, ben.state.ragdoll, inbox.paused = 0, nil, nil
inbox:receive("raid told take")
d:step(nil, 7)
assert(d:reads("Überfall") and d:reads("Z   ·   Stopp"), d:screen())
local update, mode = Gamepad.update
function Gamepad.update(stance) mode = stance end
d.client.style.handheld(d.client, 1 / 60)
assert(mode == "bound", mode)
inbox.trade = {id = ida.id, asked = true, ends = clock.now() + 20}
d.client.style.handheld(d.client, 1 / 60)
assert(mode == "asked bound", mode)
inbox.trade, inbox.raided = nil, nil
d.client.style.handheld(d.client, 1 / 60)
assert(mode == "foot", mode)
Gamepad.update = update

-- Nothing overflows in the smallest window.
d.width, d.height = 560, 420
ben.state.cuffs, ben.state.tie = 2, 2
d:step(nil, 1)
ben.economy.rest, ben.state.ragdoll, inbox.paused = 0, nil, nil
d:step(nil, 7)
assert(d:reads("Du bist gefesselt"))
d:press(Z)
assert(#d:menu().buttons == 2)
d:close()

-- Every reason and every word in the code of the server has a line of its own.
local function source(path)
    local file = assert(io.open("games/linden/" .. path .. ".lua"))
    local text = file:read("*a")
    file:close()
    return text
end
local service = source("robbery/service")
local function known(reason) return Words.reasons[reason] or Police.reasons[reason] end
for _, path in ipairs({"robbery/service", "police/people", "handover/transfer"}) do
    local code = source(path)
    for _, pattern in ipairs({'return "(%l+)"', 'return nil, "(%l+)"', 'and "(%l+)"', 'or "(%l+)"'}) do
        for reason in code:gmatch(pattern) do
            assert(known(reason), path .. ": " .. reason)
        end
    end
end
local words, titles = 0, 0
for word in service:gmatch('"told (%l+)"') do
    words = words + 1
    assert(Words.told[word], word)
end
for title in service:gmatch('begin%(%w+, %w*,? ?%w*,? ?"(%l+)"') do
    titles = titles + 1
    assert(Words.titles[title], title)
end
assert(words >= 9 and titles >= 5 and Inbox.scene == Robbery.scene and Surrender.held > 0)
