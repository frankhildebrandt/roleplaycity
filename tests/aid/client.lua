-- Messages, panel, hints and keys of the own client.
local Aid = require("games.linden.aid.inbox")
local Codec = require("games.linden.state")
local Panel = require("games.linden.aid.panel")
local Prompt = require("games.linden.aid.prompt")
local controls = require("games.linden.controls")
local Hurt = require("games.linden.influence.catalog").hurt
local now, pressed, labels, sent = 50, {}, {}, {}
local original, focused, time = input, window.focused, clock.now
clock.now = function() return now end
window.focused = function() return true end
input = setmetatable({
    pressed = function(code) return pressed[code] or false end, down = function() return false end,
    clicked = function() return false end, position = function() return 0, 0 end, mouse = function() return false end,
    wheel = function() return 0 end, delta = function() return 0, 0 end,
}, {__index = original})
local font = {width = function(_, text) return 8 * #text end, draw = function(_, text) labels[text] = true end}
local fonts = {bold = font, body = font, serif = font}

local function press(code)
    pressed = {[type(code) == "string" and string.byte(code) or code] = true}
end

-- Only complete, known messages change anything.
local inbox = {}
for _, message in ipairs({"begin nothing 4", "begin look 9", "begin name 2", "patient 2", "patient 2 1 2 1 0 0 secret 0 0 0 -",
    "patient 2 1 2 1 0 0 - 0 0 0 name:ok", "patient 2 1 2 1 0 0 - 0 0 0 treat:maybe", "stop nonsense", "done look"}) do
    Aid.receive(inbox, message)
    assert(not next(inbox), message)
end
Aid.receive(inbox, "begin bandage 6")
assert(inbox.aid.measure.id == "bandage" and not inbox.aid.patient)

-- The hint shows the progress, the result and then whom to help next.
local world = {height = function() return 0 end, trace = function() return 1 end}
local me = {id = 1, x = 0, z = 0, yaw = 0, state = {}}
local patient = {id = 2, x = 0, z = -1.2, yaw = 0, state = {ragdoll = true}}
local view = {me = me, inbox = inbox, world = world, players = {me, patient}}
local function hint(expected)
    labels = {}
    local shown = Prompt.draw(view, fonts)
    assert(shown == (expected and true or nil) and (not expected or labels[expected]), expected)
end
hint("Du legst einen Verband an          F   ·   Abbrechen")
Aid.receive(inbox, "done bandage")
hint("Verband angelegt")
now = now + 4
hint("F   ·   Erste Hilfe")
patient.state = {}
hint()
patient.state = {influence = Hurt.index}
hint("F   ·   Erste Hilfe")
patient.z = 1.2
hint()
patient.z = -3
hint()
patient.z, patient.state.car = -1, 4
hint()
patient.state = {influence = 1}
hint()
me.state.duty = 7
hint("F   ·   Erste Hilfe")
me.state.carry = 3
hint()
me.state.carry, me.state.duty, patient.state = nil, nil, {ragdoll = true}
Aid.receive(inbox, "from stanch")
hint("Jemand stillt deine Blutung")
Aid.receive(inbox, "stop over")
assert(not inbox.aid and not inbox.aidNote)

-- F examines, and ends what is under way.
local camera = {yaw = 0, orbit = function() end}
local function keys()
    sent = {}
    press("F")
    controls(camera, 1 / 60, function(action) sent[#sent+1] = action end, me, inbox, view)
    pressed = {}
    return sent[1]
end
assert(keys() == "app aid look 2")
Aid.receive(inbox, "begin look 2")
assert(keys() == "cancel")
Aid.receive(inbox, "done look")

-- The panel names what is wrong and sends only what is possible.
Aid.receive(inbox, "patient 2 0 3 1 0 1 wound 2 1 0 stanch:ok,bandage:item,defi:ok,treat:ward")
local hud = {fonts = fonts, dispatch = function(message) sent[#sent+1] = message end}
function hud:dismiss() self.closed = true end
local sheet = Panel.open(hud, inbox.findings)
labels = {}
sheet:draw()
for _, text in ipairs({"Bewusstlos, schwer verletzt", "Die Wunde blutet", "Bewusstlos durch Verletzungen",
    "2 Schusswunden, 1 Stichwunde", "Muss in der Klinik versorgt werden", "Blutung stillen", "Kein Verband dabei",
    "Nur in der Klinik", "8 s"}) do assert(labels[text], text) end
local function use(code)
    sent = {}
    press(code)
    sheet:control(view)
    pressed = {}
    return sent[1]
end
assert(not use(key.down) and sheet.row == 2 and not use(key.enter) and not hud.closed)
use(key.down)
assert(use(key.enter) == "app aid do defi 2" and hud.closed)
hud.closed = nil
patient.z = -5
use(key.f5)
assert(hud.closed, "The panel stays open without a patient")
patient.z = -1.2
-- Prescriptions wait behind a row of their own. Escape leads back to the findings first.
Aid.receive(inbox, "patient 2 1 2 0 0 1 - 0 1 0 treat:ward,relief:ok,seeruh:ok,germs:ok")
sheet, hud.closed = Panel.open(hud, inbox.findings), nil
assert(#sheet.rows == 2 and sheet.row == 2 and not use(key.enter) and #sheet.rows == 3)
labels = {}
sheet:draw()
assert(labels["Rezept ausstellen"] and labels["Seeruh · Tropfen"] and labels["Mittleres Schmerzmittel"])
use(key.escape)
assert(not hud.closed and #sheet.rows == 2)
use(key.enter)
use(key.down)
assert(use(key.enter) == "app aid do seeruh 2" and hud.closed)
hud.closed = nil
Aid.receive(inbox, "patient 2 1 0 0 0 0 - 0 0 0 -")
labels = {}
Panel.open(hud, inbox.findings):draw()
assert(labels["Bei Bewusstsein, unverletzt"] and labels["Im Moment kannst du nichts weiter tun."])

-- Unconscious: the text follows the clinic, and E only works when the time has come.
local asleep = {paused = now + 120}
assert(Prompt.asleep(asleep, now) == "Bewusstlos · Du wachst automatisch auf · 2:00 min")
asleep = {paused = now + 600, rise = now + 80}
assert(Prompt.asleep(asleep, now) == "Bewusstlos · Die Klinik ist im Dienst · Aufstehen in 1:20 min")
local function rise()
    sent = {}
    press("E")
    Prompt.revive(asleep, hud.dispatch)
    pressed = {}
    return sent[1]
end
assert(not rise())
now = now + 80
assert(rise() == "app aid rise")
assert(Prompt.asleep(asleep, now) == "Bewusstlos · E   Selbst aufstehen · Sonst noch 8:40 min")
Aid.receive(asleep, "from defi")
assert(Prompt.asleep(asleep, now) == "Bewusstlos · Jemand hilft dir")

-- Both ways to lean over travel in the slot of the beds.
local State = {look = require("games.linden.character.identity").initial("Nora"), floor = 0, mode = 2, wave = 0, sitting = false}
for tend = 1, 2 do
    State.tend = tend
    assert(Codec.decode(Codec.encode(State)).tend == tend)
end
input, window.focused, clock.now = original, focused, time
