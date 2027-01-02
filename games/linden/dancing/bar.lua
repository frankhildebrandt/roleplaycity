local Choreo = require("games.linden.dancing.choreo")
local Emotes = require("games.linden.character.animation.emotes")
local Gamepad = require("games.linden.gamepad")
local Panel = require("games.linden.ui.panel")
local Parts = require("games.linden.gestures.parts")
local Store = require("games.linden.dancing.store")
local label, rect, circle = Panel.label, overlay.rect, overlay.circle
local ink, paper, soft, mint, gold = Parts.ink, Parts.paper, Parts.soft, Parts.mint, Parts.gold

-- The bar of the dance mode at the lower edge: style and beat above, the dances of the open page in the middle and the
-- keys below. "lift" moves the other boxes of the lower edge above it.
local Bar = {height = 106, lift = 50}

-- A dot per beat of the bar. The running one is bright and shrinks until the next.
local function beats(state, x, y)
    local move = Emotes[state.emote]
    local beat = (2 - state.wave) / 2 * move.beats
    local count = move.beats % 3 == 0 and 3 or 4
    local now = math.floor(beat) % count
    for i = 0, count - 1 do
        local hot = i == now
        circle(x + (i - (count - 1) / 2) * 16, y, hot and 6 - 2.5 * (beat % 1) or 3, hot and mint or Parts.border)
    end
end

-- The last steps of a draft, or where a running choreography is.
local function progress(stage)
    local draft = stage.draft
    if draft then
        if not draft[1] then return "Neue Choreografie · Wähle den ersten Schritt" end
        local tail = {}
        for i = math.max(1, #draft - 2), #draft do tail[#tail + 1] = draft[i] end
        return (#draft > 3 and "... " or "") .. Choreo.describe(tail) .. "   " .. #draft .. "/" .. Choreo.most
    end
    if stage.code then return Store.current:label(stage.code) .. " · Schritt " .. stage.index .. " von " .. #stage.steps end
    return stage.leader and "Im Gleichschritt" or stage.partner and "Zu zweit"
end

local function hints(stage)
    local pad = Gamepad.used()
    if Emotes[stage.base].pole then return {{pad and "R3" or "X", "Beenden"}} end
    if stage.draft then
        local done = stage.draft[1] and "Fertig" or stage.slot and "Löschen" or "Abbrechen"
        return pad and {{"Kreuz unten", done}} or {{"Enter", done}, {"Rücktaste", "Schritt zurück"}}
    end
    return {
        {pad and "LS" or "WASD", "Gehen"}, {pad and "A" or "Leertaste", "Akzent"},
        {pad and "B" or "F", stage.partner and "Loslassen" or "Antanzen"},
        {pad and "L3" or "G", stage.leader and "Eigene Schritte" or "Mittanzen"},
        {pad and "Kreuz unten" or "Enter", stage.code and Store.current:find(stage.code) and "Ändern" or "Choreografie"},
        {pad and "R3" or "X", "Ende"},
    }
end

local function tile(fonts, stage, item, number, x, y, w, h)
    local running = stage:runs(item)
    local coming = not running and item.id ~= nil and not stage.steps and stage.coming == item.id
    rect(x, y, w, h, 8, running and mint or coming and gold or Parts.tile)
    if coming then rect(x + 2, y + 2, w - 4, h - 4, 7, Parts.tile) end
    label(fonts.bold, tostring(number), x + 10, y + h / 2, 13, running and ink or coming and gold or soft, 12)
    label(fonts.bold, item.label, x + 26, y + h / 2, 15, running and ink or paper, w - 34)
end

-- Draws nothing and returns nothing unless the own figure dances. "edge" is the space that is free from the left.
function Bar.draw(view, fonts, edge)
    local stage, me = view.inbox and view.inbox.dance, view.me
    if not stage or not me.state or not stage:follow(me) then return end
    local w, h = window.size()
    local width = math.min((edge or w) - 24, 760)
    local x, y = math.min((w - width) / 2, (edge or w) - width - 12), h - Bar.height - 10
    local page, pages = stage:open(me)
    rect(x, y, width, Bar.height, 12, 0xee11232a)
    local pad, cy = 12, y + 17
    local cap, room = Gamepad.used() and "Kreuz oben" or "Q", width * 0.28
    local left = x + pad + fonts.bold:width(cap, 13, 0) + 9
    label(fonts.bold, cap, x + pad, cy, 13, soft, 90)
    label(fonts.bold, page.label, left, cy, 16, paper, room)
    label(fonts.body, stage.page .. "/" .. #pages, left + 9 + math.min(room, fonts.bold:width(page.label, 16, 0)), cy, 12, soft, 34)
    beats(me.state, x + width / 2, cy)
    local note = stage:current()
    local text = note or progress(stage)
    if text then label(fonts.bold, text, x + width - pad, cy, 14, note and gold or mint, width * 0.5 - 60, "right") end
    local gap = 6
    local size = (width - 2 * pad - gap * (math.max(4, #page) - 1)) / math.max(4, #page)
    for i, item in ipairs(page) do tile(fonts, stage, item, i, x + pad + (i - 1) * (size + gap), y + 34, size, 38) end
    local keys = hints(stage)
    local layout, share = {footer = y + 89, hint = 13}, (width - 2 * pad) / #keys
    for i, entry in ipairs(keys) do Parts.hint(fonts, layout, x + pad + (i - 0.5) * share, share, entry[1], entry[2]) end
    return true
end

return Bar
