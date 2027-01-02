-- The tab of the project leadership for the permadeath flag: look a figure up, set or remove its flag with a reason, and
-- read the log of all flags and deaths.
local Field = require("games.linden.devices.field")
local Office = require("games.linden.fate.office")
local Panel = require("games.linden.ui.panel")
local Text = require("games.linden.social.text")
local Figures = {shown = 4, entries = 6, wait = 0.3}
local paper, soft, mint, amber = 0xfff9ee, 0xaac0c2, 0x91e2c6, 0xffc399
local states = {[0] = "", "Permadeath", "Verstorben"}
local deeds = {flagged = "Flag gesetzt", lifted = "Flag entfernt", died = "Verstorben"}
local causes = {consent = "Entscheidung des Spielers", wound = "Keine Rettung in zehn Minuten"}

local function date(at) return os.date("%d.%m.%Y, %H:%M", at) end

local function state(ui, view)
    ui.figures = ui.figures or {search = Field.new(32), index = 1, page = "list"}
    ui.figures.inbox = view.inbox
    return ui.figures
end

local function ask(ui, self)
    self.asked, self.due = Text.trim(self.search.value) or "", nil
    ui.hud:send("fate find " .. self.asked)
end

local function read(ui, self, before)
    self.page, self.index, self.before = "log", 1, before
    ui.hud:send("fate log " .. before)
end

-- The answer that belongs to the last request, or nothing while it is on its way.
local function current(data, request)
    return data and data.request == tostring(request) and data or nil
end

local function list(self) return current(self.inbox.figures, self.asked) end
local function log(self) return current(self.inbox.fates, self.before) end

-- Follow a figure whose row has been sent again.
local function renew(self)
    local data = list(self)
    for _, person in ipairs(data and data.rows or {}) do
        if self.person and person.number == self.person.number then self.person = person end
    end
    self.index = math.max(1, math.min(self.index, data and self.page == "list" and #data.rows or self.index))
end

-- A verdict of the server ends the wait for it. After a change the list is asked for again.
local function settle(ui, self)
    local verdict = self.inbox.verdict
    self.inbox.verdict = nil
    if verdict then
        self.note, self.pending, self.confirm = verdict, nil, nil
        if verdict.done then self.reason = Field.new(Office.reason) end
        if self.person then ask(ui, self) end
    end
    if not self.asked or self.due and clock.now() >= self.due then ask(ui, self) end
    if self.pending and clock.now() - self.pending > 4 then
        self.pending, self.note = nil, {text = "Keine Antwort. Bitte erneut versuchen."}
    end
    renew(self)
end

local function back(self)
    if self.confirm then self.confirm = nil return true end
    if self.page == "list" then return false end
    self.page, self.person, self.index, self.note = "list", nil, 1, nil
    return true
end

-- Escape first leaves a page of this tab. Returns whether there was one.
function Figures.back(ui)
    return ui.figures ~= nil and back(ui.figures)
end

local function choose(self, person)
    if not person then return end
    self.page, self.person, self.reason, self.note, self.confirm = "person", person, Field.new(Office.reason), nil, nil
end

-- A change takes a reason and a second press.
local function change(ui, self)
    local person, reason = self.person, Text.trim(self.reason.value) or ""
    if person.state == 2 or self.pending then return end
    if reason == "" then self.note = {text = "Schreib eine Begründung dazu."} return end
    if not self.confirm then self.confirm, self.note = true, nil return end
    self.pending, self.confirm = clock.now(), nil
    ui.hud:send(("fate %s %s %s"):format(person.state == 1 and "lift" or "flag", person.number, reason))
end

local pages = {}

function pages.list(ui, self, l, hit)
    local data, before = list(self), self.search.value
    local rows = data and data.rows or {}
    local chosen = Field.type(self.search)
    if self.search.value ~= before then self.due, self.index, self.note = clock.now() + Figures.wait, 1, nil end
    local wheel = input.wheel()
    if input.pressed(key.up) or wheel > 0 then self.index = self.index - 1 end
    if input.pressed(key.down) or wheel < 0 then self.index = self.index + 1 end
    self.index = math.max(1, math.min(self.index, math.max(1, #rows)))
    local first = math.max(1, self.index - Figures.shown + 1)
    for i = 1, Figures.shown do
        if hit(l.rows[i + 1]) and rows[first + i - 1] then return choose(self, rows[first + i - 1]) end
    end
    if hit(l.rows[6]) then return read(ui, self, 0) end
    if chosen or hit(l.next) then choose(self, rows[self.index]) end
end

function pages.person(ui, self, l, hit)
    local before = self.reason.value
    local chosen = self.person.state < 2 and not self.pending and Field.type(self.reason)
    if self.reason.value ~= before then self.confirm, self.note = nil, nil end
    if chosen or hit(l.next) then change(ui, self) end
end

function pages.log(ui, self, l, hit)
    local data, wheel = log(self), input.wheel()
    if not data then return end
    if input.pressed(key.up) or wheel > 0 then self.index = self.index - 1 end
    if input.pressed(key.down) or wheel < 0 then self.index = self.index + 1 end
    self.index = math.max(1, math.min(self.index, math.max(1, #data.rows - Figures.entries + 1)))
    if data.count == 1 and (input.pressed(key.enter) or hit(l.next)) then read(ui, self, data.rows[#data.rows].id) end
end

-- Returns true if the menu closes.
function Figures.control(ui, l, view)
    local self = state(ui, view)
    settle(ui, self)
    local x, y = input.position()
    local clicked = input.clicked(0)
    local function hit(area) return clicked and Panel.hit(area, x, y) end
    for i, area in ipairs(l.tabs) do if hit(area) then return ui:select(i) end end
    if hit(l.back) then return not back(self) end
    pages[self.page](ui, self, l, hit)
end

local draw = {}

local function row(ui, l, i, title, detail, value, color, selected)
    local r, fonts, small = l.rows[i], ui.hud.fonts, l.small
    local pad, size = small and 10 or 16, small and 14 or 17
    local dy = detail and detail ~= "" and r.h >= 34 and (small and 8 or 11) or 0
    Panel.row(r, selected)
    Panel.label(fonts.bold, title, r.x + pad, r.cy - dy, size, paper, (r.w - 2 * pad) * (value and 0.66 or 1))
    if dy > 0 then Panel.label(fonts.body, detail, r.x + pad, r.cy + dy, size - 2, soft, r.w - 2 * pad) end
    if value then Panel.label(fonts.bold, value, r.x + r.w - pad, r.cy - dy, size - 1, color, (r.w - 2 * pad) * 0.32, "right") end
end

local function typed(ui, l, i, field, hint)
    local caret = clock.now() % 1 < 0.6 and "|" or ""
    local r, fonts, size = l.rows[i], ui.hud.fonts, l.small and 14 or 17
    Panel.row(r, true)
    local room, lines = r.w - 2 * (l.small and 10 or 16), nil
    lines = Text.wrap(field.value .. caret, fonts.body, size, room)
    if field.value == "" then lines = {caret .. hint} end
    -- Two lines fit, and the last ones show where the next letter appears.
    local shown = r.h >= 40 and math.min(2, #lines) or 1
    for n = 1, shown do
        local cy = r.cy + (n - (shown + 1) / 2) * (size + 3)
        Panel.label(fonts.body, lines[#lines - shown + n], r.x + (r.w - room) / 2, cy, size, field.value == "" and soft or paper, room)
    end
end

local function message(ui, l, i, text)
    Panel.label(ui.hud.fonts.body, text, l.rows[i].x, l.rows[i].cy, l.small and 14 or 16, soft, l.rows[i].w)
end

function draw.list(ui, self, l)
    typed(ui, l, 1, self.search, "Name, Nummer oder Konto")
    local data = list(self)
    local rows = data and data.rows or {}
    local first = math.max(1, self.index - Figures.shown + 1)
    for i = 1, Figures.shown do
        local person = rows[first + i - 1]
        if person then
            row(ui, l, i + 1, person.name, ("%s  ·  %s%s"):format(person.number, person.account, person.here and "  ·  online" or ""),
                states[person.state], person.state == 1 and amber or soft, first + i - 1 == self.index)
        end
    end
    if data and #rows == 0 then message(ui, l, 2, "Niemand gefunden.") end
    row(ui, l, 6, "Protokoll aller Flags und Todesfälle", nil, "Öffnen", mint)
    local hint = data and ("%d von %d  ·  Pfeile wählen, Eingabe öffnet"):format(#rows > 0 and self.index or 0, data.count)
    return hint or "Suche läuft ...", "Auswählen", #rows > 0
end

function draw.person(ui, self, l)
    local person = self.person
    row(ui, l, 1, person.name, ("%s  ·  %s%s"):format(person.number, person.account, person.here and "  ·  online" or ""),
        states[person.state], person.state == 1 and amber or soft)
    if person.at == 0 then
        message(ui, l, 2, "Kein Flag. Diese Figur kann nur auf Wunsch ihres Spielers sterben.")
    else
        local verb = person.state == 2 and "Verstorben" or person.state == 1 and "Gesetzt" or "Zuletzt entfernt"
        local by = person.state == 2 and "" or " von " .. person.author
        message(ui, l, 2, ("%s%s am %s Uhr"):format(verb, by, date(person.at)))
        local lines = Text.wrap(person.reason, ui.hud.fonts.body, l.small and 14 or 16, l.size)
        for i = 1, math.min(2, #lines) do message(ui, l, 2 + i, lines[i]) end
    end
    if person.state == 2 then return "Die Entscheidung lässt sich nicht zurücknehmen.", "", false end
    typed(ui, l, 5, self.reason, "Begründung")
    message(ui, l, 6, person.state == 1 and "Ohne Flag endet jede Verletzung wieder mit dem Aufwachen."
        or "Mit Flag stirbt die Figur, wenn die Klinik im Dienst ist und zehn Minuten nicht hilft.")
    local left = Office.reason - Text.length(self.reason.value)
    local action = person.state == 1 and "Flag entfernen" or "Flag setzen"
    if self.confirm then return action .. "? Die Person erfährt davon.", "Ja, " .. action, true end
    return self.pending and "Warte auf den Server ..." or ("Noch %d Zeichen"):format(left), action, not self.pending
end

function draw.log(ui, self, l)
    local data = log(self)
    for i = 1, Figures.entries do
        local entry = data and data.rows[self.index + i - 1]
        if entry then
            local about = entry.deed == "died" and (causes[entry.cause] or "") or entry.author .. ": " .. entry.reason
            row(ui, l, i, entry.person .. "  ·  " .. deeds[entry.deed], date(entry.at) .. "  ·  " .. about)
        end
    end
    if data and #data.rows == 0 then message(ui, l, 1, "Noch keine Einträge.") end
    local more = data ~= nil and data.count == 1
    return data and "Pfeile blättern" or "Protokoll wird geladen ...", "Ältere", more
end

function Figures.draw(ui, l, tabs, page, view)
    local self, fonts = state(ui, view), ui.hud.fonts
    Panel.draw(l, fonts, "Figuren", "F5  ·  Projektleitung", tabs, page)
    local hint, action, ready = draw[self.page](ui, self, l)
    local note = self.note
    Panel.label(fonts.body, note and note.text or hint, l.x, l.note, l.small and 13 or 16,
        note and (note.done and mint or amber) or self.confirm and amber or soft, l.size)
    Panel.button(fonts.bold, l.back, self.page == "list" and "Schließen" or "Zurück", false, l.small)
    if action ~= "" then Panel.button(fonts.bold, l.next, action, ready, l.small) end
end

return Figures
