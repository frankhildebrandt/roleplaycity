-- "Stopp" for somebody unconscious, who has no menu. The same two keys work: Z asks and Enter ends the scene.
local Gamepad = require("games.linden.gamepad")
local Panel = require("games.linden.ui.panel")
local Raid = require("games.linden.robbery.inbox")
local Halt = {}

-- Only a strip that is on the screen reads keys. Returns whether it used one.
function Halt.control(inbox, dispatch)
    local halt = inbox.halt
    if not halt then return false end
    if input.pressed(string.byte("Y")) then
        halt.asked = not halt.asked
        return true
    end
    if not halt.asked or not input.pressed(key.enter) then return false end
    inbox.halt = nil
    dispatch("app raid stop")
    return true
end

local function strip(font, text, y, color)
    local w = window.size()
    local width = math.min(w - 32, font:width(text, 16, 0) + 40)
    overlay.rect((w - width) / 2, y - 20, width, 40, 10, 0xee142127)
    Panel.label(font, text, w / 2, y, 16, color, width - 20, "center")
end

-- Above and below the two lines in the middle: how long it takes to wake up, and the way to let the figure die.
function Halt.draw(inbox, font, state)
    inbox.halt = Raid.concerns(inbox, state) and (inbox.halt or {}) or nil
    local _, h = window.size()
    local note = inbox.police:current()
    if note then strip(font, note, h / 2 - 56, 0xffc399) end
    if not inbox.halt then return end
    local ask, yes = "Z", "Enter"
    if Gamepad.used() then ask, yes = "X", "A" end
    strip(font, inbox.halt.asked and ("%s   ·   Stopp, Szene beenden          %s   ·   Zurück"):format(yes, ask)
        or ask .. "   ·   Stopp", h / 2 + 88, 0xffdc92)
end

return Halt
