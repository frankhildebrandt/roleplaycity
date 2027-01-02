-- The decision that only the player of an unconscious figure sees, and the screen after its death.
local Aid = require("games.linden.aid.prompt")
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

-- The server only takes an answer to a question, so a failed one is asked again.
local function decide(inbox, dispatch)
    local ending, now = inbox.ending, clock.now()
    if not ending.asked then
        ending.asked, ending.at = true, now
        dispatch("app fate end ask")
    end
    local function close()
        inbox.ending = nil
        dispatch("app fate end no")
    end
    if input.pressed(key.escape) then return close() end
    for _, arrow in ipairs({"up", "down", "left", "right"}) do
        if input.pressed(key[arrow]) then ending.row = 3 - ending.row end
    end
    local chosen = clicked(ending.areas)
    ending.row = chosen or ending.row
    if now - ending.at < Prompt.pause or ending.sent or not (chosen or input.pressed(key.enter)) then return end
    if ending.row == 1 then return close() end
    ending.sent = true
    dispatch("app fate end yes")
end

-- Returns whether the keys belong to the decision now. Escape still leads out of the game after the death. A guest role,
-- whose own phone waits on the shelf, cannot die.
function Prompt.control(inbox, dispatch)
    if inbox.dead then
        if input.pressed(key.escape) then return false end
        mourn(inbox.dead, dispatch)
    elseif inbox.ending then
        decide(inbox, dispatch)
    elseif opened() and not inbox.shelf then
        inbox.ending = {row = 1}
        decide(inbox, dispatch)
    else
        return false
    end
    return true
end

-- A box in the middle with a title, a text, perhaps a line about the time, and one button per choice. Returns the areas of
-- the buttons.
local function box(fonts, title, text, state, buttons, row, ready)
    local w, h = window.size()
    local width = math.min(w - 24, 520)
    local lines = Text.wrap(text, fonts.body, 16, width - 48)
    local height = 138 + 22 * #lines + (state and 32 or 0)
    local x, y, areas = (w - width) / 2, (h - height) / 2, {}
    overlay.rect(0, 0, w, h, 0, 0x96070d12)
    overlay.rect(x, y, width, height, 14, 0xf1112230)
    Panel.label(fonts.bold, title, x + 24, y + 34, 21, amber, width - 48)
    for i, line in ipairs(lines) do Panel.label(fonts.body, line, x + 24, y + 48 + 22 * i, 16, paper, width - 48) end
    if state then Panel.label(fonts.body, state, x + 24, y + height - 86, 14, soft, width - 48) end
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

-- What matters for the decision: somebody already helps, or the time runs out.
local function urgent(inbox, now)
    return (inbox.aid or inbox.doomed) and Aid.asleep(inbox, now) or nil
end

-- Returns whether the screen replaces the usual line about the unconsciousness.
function Prompt.draw(inbox, fonts)
    local now, dead, ending = clock.now(), inbox.dead, inbox.ending
    if dead then
        local ready = now - dead.at >= Prompt.mourning and not (dead.sent and now - dead.sent < 3)
        dead.areas = box(fonts, "Deine Figur ist verstorben", farewell, nil, {"Neue Figur anlegen"}, 1, ready)
        return true
    end
    if ending then
        local ready = now - ending.at >= Prompt.pause and not ending.sent
        ending.areas = box(fonts, "Figur sterben lassen?", ending.note or question, urgent(inbox, now), choices, ending.row, ready)
        return true
    end
    if inbox.shelf then return false end
    local w, h = window.size()
    local hint = (Gamepad.used() and "Y" or "X") .. "   Figur sterben lassen"
    local width = fonts.body:width(hint, 14, 0) + 28
    overlay.rect((w - width) / 2, h / 2 + 32, width, 28, 8, 0xdc11232a)
    Panel.label(fonts.body, hint, w / 2, h / 2 + 46, 14, soft, w - 32, "center")
    return false
end

return Prompt
