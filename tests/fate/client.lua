-- The own client: messages, the decision on the ground, the screen after the death and the tab of the project leadership.
local Aid = require("games.linden.aid.prompt")
local Game = require("games.linden")
local Hud = require("games.linden.hud")
local Input = require("tests.admin.input")
local Office = require("games.linden.fate.office")
local time, now = clock.now, 50
clock.now = function() return now end

-- Everything stays readable and inside the window, also after it has been made smaller to fit.
local function watch(ui)
    local font = ui.hud.fonts.bold
    function font.draw(_, text, x, y, size)
        assert(size >= 9.5 and x >= -1 and x + font:width(text, size) <= ui.width + 1 and y >= 0 and y + size <= ui.height + 1,
            ("%s at %d, %d with %.1f"):format(text, x, y, size))
        ui.labels[text], ui.labels[#ui.labels + 1] = true, text
    end
end

-- All texts of the last frame in their order, without the breaks between lines.
local function joined(ui) return (table.concat(ui.labels, " "):gsub(" +", " ")) end

local function shown(ui, ...)
    for _, text in ipairs({...}) do
        if not ui.labels[text] then error(text .. " is missing in: " .. joined(ui), 2) end
    end
end

local function says(ui, text) return joined(ui):find(text, 1, true) ~= nil end

local ui = Input.new()
watch(ui)

-- Somebody unconscious only has the notice and the keys of Hud:revive. Returns what one frame has sent.
local inbox, sent = Game.inbox.new(), {}
local lying = Hud.new(ui.hud.fonts, function(message) sent[#sent + 1] = message end)
local function frame(event)
    ui.event, ui.labels, sent = event or {}, {}, {}
    local taken = lying:revive(inbox)
    lying:notice(inbox)
    assert(#sent < 2)
    return sent[1], taken
end
local function press(code) return frame({key = code}) end

inbox:receive("fate flag 1")
assert(inbox.permadeath and inbox.notices[1].title == "Permadeath-Flag gesetzt")
inbox:receive("fate flag 0")
assert(not inbox.permadeath and inbox.notices[1].title == "Permadeath-Flag entfernt")
inbox:receive("fate nonsense 1")
inbox:receive("fate refused nonsense")
assert(inbox.verdict.text == "Nicht verfügbar." and not inbox.verdict.done)
inbox:receive("fate done flagged")
assert(inbox.verdict.text == "Flag gesetzt." and inbox.verdict.done)
inbox.verdict = nil

-- The countdown of somebody doomed offers no way to get up alone. The end of the flag brings back the usual one.
inbox:receive("econ sleep 600 doomed")
frame()
shown(ui, "Bewusstlos · Ohne Hilfe stirbt deine Figur in 10:00 min", "X   Figur sterben lassen")
now = now + 599
assert(not press(string.byte("E")) and not press(key.enter))
assert(Aid.asleep(inbox, now) == "Bewusstlos · Ohne Hilfe stirbt deine Figur in 0:01 min")
inbox:receive("aid from defi")
assert(Aid.asleep(inbox, now) == "Bewusstlos · Jemand hilft dir")
inbox:receive("aid stop over")
inbox:receive("econ sleep 480 0")
assert(Aid.asleep(inbox, now):find("Selbst aufstehen", 1, true) and press(string.byte("E")) == "app aid rise")

-- The question opens with X, and everybody lives on unless they say otherwise.
local function open()
    local message, taken = press(string.byte("X"))
    assert(message == "app fate end ask" and taken and inbox.ending.row == 1)
    shown(ui, "Figur sterben lassen?", "Weiterleben", "Figur sterben lassen")
    assert(not ui.labels["X   Figur sterben lassen"])
end
open()
assert(not press(key.enter) and inbox.ending, "An answer within the pause counts")
now = now + 1.3
for _, code in ipairs({string.byte("E"), string.byte("X"), key.space, key.tab}) do
    local message, taken = press(code)
    assert(not message and taken and inbox.ending, "Another key does something while the question is open")
end
assert(press(key.enter) == "app fate end no" and not inbox.ending)
open()
local message, taken = press(key.escape)
assert(message == "app fate end no" and taken and not inbox.ending, "Escape must not ask whether to leave the game")
message, taken = press(key.escape)
assert(not message and not taken)

-- Every arrow changes the answer. It is sent once, and a failure asks again from the start.
open()
for _, arrow in ipairs({"up", "down", "left", "right"}) do
    press(key[arrow])
    assert(inbox.ending.row == 2)
    press(key[arrow])
    assert(inbox.ending.row == 1)
end
press(key.right)
assert(not press(key.enter))
now = now + 1.3
assert(press(key.enter) == "app fate end yes" and not press(key.enter))
inbox:receive("fate failed")
frame()
assert(sent[1] == "app fate end ask", "The server needs a new question after a failure")
assert(says(ui, "Das hat nicht geklappt.") and inbox.ending.row == 1 and not press(key.enter))

-- With the mouse a button answers at once after the pause.
local function click(areas, i) return frame({x = areas[i].cx, y = areas[i].cy}) end
assert(not click(inbox.ending.areas, 2) and inbox.ending.row == 2)
now = now + 1.3
assert(click(inbox.ending.areas, 2) == "app fate end yes")
inbox:receive("fate failed")
frame()
now = now + 1.3
assert(click(inbox.ending.areas, 1) == "app fate end no")
open()
inbox:receive("econ wake")
assert(not inbox.ending and not inbox.doomed and not inbox.paused)

-- After the death nothing but the way to the next figure is left, and only after a moment.
inbox:receive("econ sleep 20 doomed")
open()
shown(ui, "Bewusstlos · Ohne Hilfe stirbt deine Figur in 0:20 min")
inbox:receive("aid from defi")
frame()
shown(ui, "Bewusstlos · Jemand hilft dir")
inbox:receive("fate dead")
assert(not inbox.ending and not inbox.aid)
frame()
shown(ui, "Deine Figur ist verstorben", "Neue Figur anlegen")
for _, code in ipairs({key.enter, string.byte("E"), string.byte("X")}) do
    message, taken = press(code)
    assert(not message and taken)
end
message, taken = press(key.escape)
assert(not message and not taken, "Escape asks whether to leave the game")
now = now + 3
assert(press(key.enter) == "depart" and not press(key.enter))
now = now + 3
assert(click(inbox.dead.areas, 1) == "depart", "Nobody can ask again after a lost answer")

-- The tab of the project leadership talks to a real office.
local f, me = ui.f, ui.me
local emil, emma = f:join(2, "Emil"), f:join(3, "Emma")
for i, name in ipairs({"Ida", "Jan", "Kim", "Lea", "Mia"}) do f:join(3 + i, name) end
local admin, last, count, held = ui.hud.dispatch, nil, 0, false
ui.hud.dispatch = function(data)
    if data:sub(1, 9) ~= "app fate " then return admin(data) end
    last, count = data, count + 1
    if not held then f:send(me, data:sub(5)) end
end
ui:key(key.f5)
-- The answer arrives after the frame that has asked, so look again.
local function act(event)
    ui:step(event)
    ui:step()
end
local function pressed(code) act({key = code}) end
local function clicked(area) act({x = area.cx, y = area.cy}) end
local function pick() return ui.menu.figures end

ui:tab(6)
ui:step()
assert(ui.menu.tab == 6 and last == "app fate find ")
shown(ui, "Figuren", "Name, Nummer oder Konto", "Emil West", "8 gefunden  ·  Pfeile wählen, Enter öffnet")

-- The search asks once after the last letter. Enter does not open what the old search has found.
local before = count
act({text = {("e"):byte(), ("m"):byte()}})
act({text = {("i"):byte()}})
assert(count == before)
now = now + 0.4
ui:step()
ui:step()
assert(last == "app fate find emi" and count == before + 1)
shown(ui, "emi", "Emil West", "1 gefunden  ·  Pfeile wählen, Enter öffnet")
assert(not ui.labels["Emma West"])
ui:key(key.backspace)
pressed(key.enter)
assert(pick().page == "list" and last == "app fate find em")
shown(ui, "Emil West", "Emma West")
for _ = 1, 2 do ui:key(key.backspace) end
act({text = {("z"):byte(), ("z"):byte()}})
now = now + 0.4
ui:step()
ui:step()
shown(ui, "Niemand gefunden.")
for _ = 1, 2 do ui:key(key.backspace) end
now = now + 0.4
ui:step()
ui:step()

-- Keys reach every figure and the log behind them, the wheel does the same.
for _ = 1, 7 do pressed(key.down) end
assert(pick().index == 8 and ui.labels["Test West"])
pressed(key.down)
pressed(key.enter)
assert(pick().page == "log" and last == "app fate log 0")
shown(ui, "Noch keine Einträge.")
pressed(key.escape)
assert(ui.menu and pick().page == "list")
act({wheel = -1})
act({wheel = 1})
assert(pick().index == 1)
pressed(key.up)
assert(pick().index == 9)
pressed(key.down)

-- A change takes a reason and two presses.
pressed(key.enter)
assert(pick().page == "person" and pick().person.name == "Emil West")
assert(says(ui, "nur auf Wunsch"))
before = count
pressed(key.enter)
shown(ui, "Schreib eine Begründung dazu.")
act({text = {32, 32}})
pressed(key.enter)
shown(ui, "Schreib eine Begründung dazu.")
act({text = {("J"):byte(), ("a"):byte()}})
shown(ui, ("Noch %d Zeichen"):format(Office.reason - 4))
pressed(key.enter)
shown(ui, "Ja, Flag setzen")
assert(pick().confirm and count == before)
pressed(key.escape)
assert(not pick().confirm and pick().page == "person")
pressed(key.enter)
act({text = {33}})
assert(not pick().confirm, "A new reason needs a new confirmation")
pressed(key.enter)
held = true
pressed(key.enter)
assert(last == "app fate flag " .. emil.number .. " Ja!" and count == before + 1)
shown(ui, "Warte auf den Server ...")
pressed(key.enter)
assert(count == before + 1)
held = false
now = now + 4.1
ui:step()
shown(ui, "Keine Antwort. Bitte erneut versuchen.")
pressed(key.enter)
pressed(key.enter)
ui:step()
assert(f.inbox[2].permadeath and pick().person.state == 1 and pick().reason.value == "")
shown(ui, "Permadeath", "Flag gesetzt.", "Ja!")
assert(says(ui, "Flag gesetzt von Test West"))

-- The longest reason keeps its end. Lift the flag with the mouse.
local long = ("Grund "):rep(25) .. "am Ende"
act({text = {long:byte(1, -1)}})
clicked(ui.layout.next)
clicked(ui.layout.next)
ui:step()
assert(not f.inbox[2].permadeath and pick().person.state == 0)
shown(ui, "Flag entfernt.")
assert(says(ui, "Flag entfernt von Test West") and says(ui, "am Ende"))
clicked(ui.layout.back)
assert(pick().page == "list" and ui.menu)

-- The dead only have a date.
emma.economy.rest, emma.state.ragdoll = 120, true
assert(f.sim.service.fates:die(emma, "consent"))
local function visit(i)
    clicked(ui.layout.rows[i])
    assert(pick().page == "person")
end
act({text = {("e"):byte(), ("m"):byte(), ("m"):byte()}})
now = now + 0.4
ui:step()
ui:step()
visit(2)
shown(ui, "Emma West", "Verstorben", "Der Tod lässt sich nicht zurücknehmen.")
assert(says(ui, "Verstorben am") and not ui.labels["Flag setzen"] and not ui.labels["Begründung"])
before = count
act({text = {("x"):byte()}})
pressed(key.enter)
clicked(ui.layout.next)
assert(count == before and pick().page == "person")
pressed(key.escape)

-- The log shows all about the chosen entry and leads to older ones.
clicked(ui.layout.rows[6])
shown(ui, "Emma West", "Emil West", "Ursache: Entscheidung des Spielers", "Verstorben", "Flag entfernt", "Flag gesetzt", "Pfeile wählen")
pressed(key.down)
assert(says(ui, "am Ende") and ui.labels["Von Test West, Konto Test:"])
clicked(ui.layout.rows[3])
assert(ui.labels["Ja!"] and pick().index == 3)
for i = 1, 20 do
    f.sim.service.fates.register:note({figure = "Ida:0", person = "Ida West", deed = "flagged", cause = "", reason = "Nummer " .. i,
        author = "Test West", account = "Test"})
end
pressed(key.escape)
clicked(ui.layout.rows[6])
shown(ui, "Nummer 20", "Pfeile wählen, Enter zeigt ältere")
before = count
clicked(ui.layout.next)
assert(count == before + 1)
shown(ui, "Emma West", "Ursache: Entscheidung des Spielers")
pressed(key.enter)
assert(count == before + 1, "There is nothing older")

-- Escape goes back one page and then closes the menu. So does the button.
pressed(key.escape)
assert(ui.menu and pick().page == "list")
pressed(key.escape)
assert(not ui.menu)
ui:key(key.f5)
ui:tab(6)
ui:step()
clicked(ui.layout.back)
assert(not ui.menu)

-- The same pages in a large window.
ui.width, ui.height = 1280, 800
ui:key(key.f5)
ui:tab(6)
ui:step()
visit(2)
pressed(key.escape)
clicked(ui.layout.rows[6])
pressed(key.f5)
assert(not ui.menu)
ui:close()
clock.now = time
