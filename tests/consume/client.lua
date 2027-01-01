-- The bar on the screen and the sound for everybody near.
local Gamepad = require("games.linden.gamepad")
local cue = require("games.linden.consume.sound")
local prompt = require("games.linden.consume.prompt")
local time, used, size = clock.now, Gamepad.used, window.size
local now, labels, bars = 50, {}, {}
local real = overlay
overlay = setmetatable({rect = function(_, _, w, h) if h == 3 then bars[#bars + 1] = w end end}, {__index = real})
clock.now = function() return now end
Gamepad.used = function() return false end
window.size = function() return 1280, 720 end
local font = {width = function(_, text) return 8 * #text end, draw = function(_, text) labels[text] = true end}
local state = {consume = "water", consumeAge = 0}
local view = {me = {state = state}, inbox = {}}
assert(prompt(view, {bold = font}) and labels["Du trinkst Mineralwasser          X   ·   Abbrechen"])
for age = 0, 11 do
    now, state.consumeAge = 50.5 + age, age
    prompt(view, {bold = font})
    assert(#bars == age + 2 and bars[age + 2] > bars[age + 1], "The bar stands still")
end
state.consume = nil
assert(not prompt(view, {bold = font}) and not view.inbox.meal)
overlay, clock.now, Gamepad.used, window.size = real, time, used, size

local played = {}
local bus = {meals = {}, locate = function() return 1, 0 end, bank = {play = function(_, _, name) played[#played + 1] = name end}}
local actors = {{state = {}}, {state = {consume = "water"}}}
cue(bus, actors)
assert(#played == 0, "A meal that began out of sight makes no sound")
actors[1].state.consume = "beer"
cue(bus, actors)
cue(bus, actors)
actors[2].state.consume = nil
cue(bus, actors)
actors[2].state.consume = "apple"
cue(bus, actors)
assert(#played == 2 and played[1] == "cap" and played[2] == "take")
