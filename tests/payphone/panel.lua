-- The keys at a public telephone and the strip on the screen, without a picture.
local Fixture = require("tests.economy.fixture")
local Booths = require("games.linden.payphone.booths")
local Panel = require("games.linden.payphone.panel")
local f = Fixture.new()
local nora, inbox = f:join(1, "Nora")
local emil = f:join(2, "Emil")
local booth = Booths[1]
local world = f.sim.world

local event, size, texts = {}, {1280, 800}, {}
input = setmetatable({
    pressed = function(code) return code == event.key end, repeated = function() return false end,
    clicked = function() return event.x ~= nil end, position = function() return event.x or 0, event.y or 0 end,
    wheel = function() return 0 end, codepoint = function() return event.chars and table.remove(event.chars, 1) or 0 end,
}, {__index = input})
window.size = function() return size[1], size[2] end
window.focused = function() return true end
local font = {width = function(_, text, px) return #text * px * 0.52 end, draw = function(_, text) texts[#texts + 1] = text end}
local silent = function() end
overlay = {rect = silent, push = silent, pop = silent, circle = silent, line = silent}
local hud = {fonts = {bold = font, body = font, serif = font}}
function hud:send(message) f:send(nora, message) end
function hud:dismiss() self.counter, self.device = nil, nil end
local view = {me = nora, inbox = inbox, world = world}
local prompt = require("games.linden.payphone.prompt")

local function shown()
    texts = {}
    return prompt(view, hud.fonts) and texts[1] or nil
end

assert(not shown() and not Panel.press(hud, view), "There is no telephone on the quay")
nora.x, nora.z = booth.x, booth.z + 1.1
assert(shown() == "E   ·   Telefonieren")
assert(Panel.press(hud, view) and hud.counter and hud.device == "payphone")
local menu = hud.counter
menu:draw()
assert(menu.buttons["LINE 1"] and menu.buttons.DIAL and menu.buttons["0"])

-- Digits come from the keyboard or the mouse, and a number has at most six.
event = {chars = {49, 50, 51, 120, 52, 53, 54, 55}}
menu:control(view)
assert(menu.number == "123456")
event = {key = key.backspace}
menu:control(view)
local box = menu.buttons["9"]
event = {x = box.cx, y = box.cy}
menu:control(view)
assert(menu.number == "123459")
event = {key = key.enter}
menu:control(view)
assert(inbox.payphone.text:find("niemand erreichbar") and hud.counter)
texts = {}
menu:draw()
assert(table.concat(texts, "|"):find("niemand erreichbar"))

-- As soon as it rings, the panel is gone. The strip follows the call, and the same key hangs up.
menu.number = emil.number
menu:control(view)
event = {}
menu:control(view)
assert(not hud.counter and nora.call and shown():find("Es klingelt   ·   E Auflegen", 1, true))
f:send(emil, "pick " .. f.inbox[2].call.key)
assert(shown():find(emil.number .. "   ·   00:0", 1, true))
assert(Panel.press(hud, view) and not nora.call and not hud.counter)
assert(shown() == "Anruf beendet")
inbox.payphone.at = inbox.payphone.at - 10
assert(shown() == "E   ·   Telefonieren")

-- A call on the own phone keeps the key to itself. Whoever steps back closes the panel.
inbox.call = {key = "9"}
assert(not Panel.press(hud, view) and not shown())
inbox.call = nil
assert(Panel.press(hud, view))
nora.z = booth.z + 4
hud.counter:control(view)
assert(not hud.counter and not shown())

-- Everything stays on the screen in a small window.
nora.z = booth.z + 1.1
Panel.press(hud, view)
for _, window in ipairs({{560, 420}, {1280, 800}, {2560, 1080}}) do
    size = window
    hud.counter:draw()
    for id, box in pairs(hud.counter.buttons) do
        assert(box.x >= 0 and box.y >= 0 and box.x + box.w <= size[1] and box.y + box.h <= size[2], id)
    end
end
