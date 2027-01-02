-- The decision that only the player of an unconscious figure sees, and the screen after its death.
local Gamepad = require("games.linden.gamepad")
local Panel = require("games.linden.ui.panel")
local Text = require("games.linden.social.text")
-- Whoever lies on the ground presses keys in a hurry, so every question waits a moment before it takes an answer.
local Prompt = {pause = 1.2, mourning = 3}
local paper, soft, amber = 0xf3f2eb, 0xc0ccd0, 0xffc399
local question = "Deine Figur stirbt dann endgültig. Geld, Autos und Sachen bleiben bei ihr, ihre Akten und Spuren auch. "
    .. "Du spielst mit einer neuen Figur weiter."
local farewell = "Akten und Spuren bleiben erhalten. Geld, Autos und Sachen bleiben bei der Figur. "
    .. "Deine nächste Figur beginnt neu und bekommt eine eigene Nummer."
local choices = {"Weiterleben", "Figur sterben lassen"}

local function opened()
    return input.pressed(string.byte("X")) or Gamepad.used() and input.pressed(key.tab)
end

local function clicked(areas)
    if not input.clicked(0) then return end
    for i, area in ipairs(areas or {}) do if Panel.hit(area, input.position()) then return i end end
end

-- A dead figure only leads to the next one.
local function mourn(dead, dispatch)
    local now = clock.now()
    if now - dead.at < Prompt.mourning or dead.sent and now - dead.sent < 3 then return end
    if input.pressed(key.enter) or clicked(dead.areas) then
        dead.sent = now
        dispatch("depart")
    end
end

local function decide(inbox, dispatch)
    local ending, now = inbox.ending, clock.now()
    local function close()
        inbox.ending = nil
        dispatch("app fate end no")
    end
    if input.pressed(key.escape) then return close() end
    if input.pressed(key.up) or input.pressed(key.down) then ending.row = 3 - ending.row end
    local chosen = clicked(ending.areas)
    ending.row = chosen or ending.row
    if now - ending.at < Prompt.pause or ending.sent or not (chosen or input.pressed(key.enter)) then return end
    if ending.row == 1 then return close() end
    ending.sent = true
    dispatch("app fate end yes")
end

-- Returns whether the keys belong to the decision now.
function Prompt.control(inbox, dispatch)
    if inbox.dead then
        mourn(inbox.dead, dispatch)
    elseif inbox.ending then
        decide(inbox, dispatch)
    elseif opened() then
        inbox.ending = {at = clock.now(), row = 1}
        dispatch("app fate end ask")
    else
        return false
    end
    return true
end

-- A box in the middle with a title, a text and one button per choice. Returns the areas of the buttons.
local function box(fonts, title, text, buttons, row, ready)
    local w, h = window.size()
    local width = math.min(w - 24, 520)
    local lines = Text.wrap(text, fonts.body, 16, width - 48)
    local height = 92 + 22 * #lines + 46
    local x, y, areas = (w - width) / 2, (h - height) / 2, {}
    overlay.rect(0, 0, w, h, 0, 0x96070d12)
    overlay.rect(x, y, width, height, 14, 0xf1112230)
    Panel.label(fonts.bold, title, x + 24, y + 34, 21, amber, width - 48)
    for i, line in ipairs(lines) do Panel.label(fonts.body, line, x + 24, y + 48 + 22 * i, 16, paper, width - 48) end
    local each = (width - 48 - 10 * (#buttons - 1)) / #buttons
    for i, label in ipairs(buttons) do
        local area = Panel.rect(x + 24 + (i - 1) * (each + 10), y + height - 62, each, 42)
        areas[i] = area
        overlay.rect(area.x, area.y, area.w, area.h, 8, i == row and 0xff36566a or 0xff192f40)
        if i == row then overlay.rect(area.x, area.y + area.h - 3, area.w, 3, 1, 0xffc399) end
        Panel.label(fonts.bold, label, area.cx, area.cy, 16, ready and paper or 0x8fa0a8, area.w - 16, "center")
    end
    return areas
end

-- Returns whether the screen replaces the usual line about the unconsciousness.
function Prompt.draw(inbox, fonts)
    local now, dead, ending = clock.now(), inbox.dead, inbox.ending
    if dead then
        local ready = now - dead.at >= Prompt.mourning and not (dead.sent and now - dead.sent < 3)
        dead.areas = box(fonts, "Deine Figur ist verstorben", farewell, {"Neue Figur anlegen"}, 1, ready)
        return true
    end
    if ending then
        local ready = now - ending.at >= Prompt.pause and not ending.sent
        ending.areas = box(fonts, "Figur sterben lassen?", ending.note or question, choices, ending.row, ready)
        return true
    end
    local w, h = window.size()
    Panel.label(fonts.body, (Gamepad.used() and "Y" or "X") .. "   Figur sterben lassen", w / 2, h / 2 + 44, 14, soft, w - 32, "center")
    return false
end

return Prompt
