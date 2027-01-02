-- The tab of the project leadership for the permadeath flag: look a figure up, set or remove its flag with a reason, and
-- read the log of all flags and deaths.
local Field = require("games.linden.devices.field")
local Office = require("games.linden.fate.office")
local Panel = require("games.linden.ui.panel")
local Text = require("games.linden.social.text")
local typed = require("games.linden.ui.typed")
-- "shown" is how many figures or entries stand on the screen at once.
local Figures = {shown = 4, wait = 0.3}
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

-- Ask for the figures that fit the search, or only for the one whose page is open.
local function ask(ui, self)
    self.asked, self.due = self.person and self.person.number or Text.trim(self.search.value) or "", nil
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
end

-- Keys and wheel choose one of so many entries. Behind the last one comes the first.
local function move(self, count)
    local wheel, by = input.wheel(), 0
    if typed(key.up) or wheel > 0 then by = -1 elseif typed(key.down) or wheel < 0 then by = 1 end
    if by ~= 0 then self.note = nil end
    self.index = (math.min(self.index, count) - 1 + by) % math.max(1, count) + 1
end

-- The first entry on the screen, so that the chosen one is always visible.
local function top(self, count) return math.max(1, math.min(self.index, count) - Figures.shown + 1) end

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
    self.page, self.person, self.index, self.note, self.due = "list", nil, 1, nil, clock.now()
    return true
end

-- Escape first leaves a page of this tab. Returns whether there was one.
function Figures.back(ui)
    return ui.figures ~= nil and back(ui.figures)
end

local function choose(self, person)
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

-- The line below the figures leads to the log. Enter never opens what an older search has found.
function pages.list(ui, self, l, hit)
    local data, before = list(self), self.search.value
    local rows = data and data.rows or {}
    local chosen = Field.type(self.search)
    if self.search.value ~= before then self.due, self.index, self.note = clock.now() + Figures.wait, 1, nil end
    move(self, #rows + 1)
    local first = top(self, #rows)
    for i = 1, Figures.shown do
        if hit(l.rows[i + 1]) and rows[first + i - 1] then return choose(self, rows[first + i - 1]) end
    end
    if hit(l.rows[6]) then return read(ui, self, 0) end
    if not (chosen or hit(l.next)) or not data then return end
    if self.due then return ask(ui, self) end
    if rows[self.index] then choose(self, rows[self.index]) else read(ui, self, 0) end
end

function pages.person(ui, self, l, hit)
    local before = self.reason.value
    local chosen = self.person.state < 2 and not self.pending and Field.type(self.reason)
    if self.reason.value ~= before then self.confirm, self.note = nil, nil end
    if chosen or hit(l.next) then change(ui, self) end
end

function pages.log(ui, self, l, hit)
    local data = log(self)
    if not data then return end
    move(self, #data.rows)
    local first = top(self, #data.rows)
    for i = 1, Figures.shown do
        if hit(l.rows[i]) and data.rows[first + i - 1] then self.index = first + i - 1 end
    end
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
    local dy = detail and r.h >= 30 and (small and 8 or 11) or 0
    Panel.row(r, selected)
    Panel.label(fonts.bold, title, r.x + pad, r.cy - dy, size, paper, (r.w - 2 * pad) * (value and 0.66 or 1))
    if dy > 0 then Panel.label(fonts.body, detail, r.x + pad, r.cy + dy, size - 2, soft, r.w - 2 * pad) end
    if value then Panel.label(fonts.bold, value, r.x + r.w - pad, r.cy - dy, size - 1, color, (r.w - 2 * pad) * 0.32, "right") end
end

-- The field that takes the keys, from one row to another. Of a text that is too long the last lines stay.
local function entry(ui, l, from, to, field, hint)
    local head, last, font = l.rows[from], l.rows[to], ui.hud.fonts.body
    local size, pad = l.small and 14 or 17, l.small and 10 or 16
    local area = Panel.rect(head.x, head.y, head.w, last.y + last.h - head.y)
    local x, room, step = area.x + pad, area.w - 2 * pad, size + 3
    local lines = Text.wrap(field.value, font, size, room)
    local shown = math.max(1, math.min(#lines, math.floor((area.y + area.h - head.cy) / step)))
    Panel.row(area, true)
    for n = 1, shown do
        Panel.label(font, lines[#lines - shown + n] or "", x, head.cy + (n - 1) * step, size, paper, room)
    end
    if #lines == 0 then Panel.label(font, hint, x + 5, head.cy, size, soft, room - 5) end
    local caret = x + font:width(lines[#lines] or "", size, 0)
    if clock.now() % 1 < 0.6 then
        overlay.rect(caret + 1, head.cy + (shown - 1) * step - size / 2, 1.5, size, 0, mint)
    end
end

-- Running text from one row to another. A part is a text and its color. Long text gets smaller instead of losing its end.
local function paragraph(ui, l, from, to, ...)
    local font, y = ui.hud.fonts.body, l.rows[from].y
    local room, size, lines = l.rows[to].y + l.rows[to].h - y, l.small and 15 or 18, nil
    repeat
        size, lines = size - 1, {}
        for _, part in ipairs({...}) do
            for _, line in ipairs(Text.wrap(part[1], font, size, l.size)) do lines[#lines + 1] = {line, part[2]} end
        end
    until #lines * (size + 4) <= room or size <= 10
    for i, line in ipairs(lines) do
        Panel.label(font, line[1], l.x, y + (i - 0.5) * (size + 4), size, line[2], l.size)
    end
end

local function about(person)
    return ("%s  ·  %s%s"):format(person.number, person.account, person.here and "  ·  online" or "")
end

function draw.list(ui, self, l)
    entry(ui, l, 1, 1, self.search, "Name, Nummer oder Konto")
    local data = list(self)
    local rows = data and data.rows or {}
    local first = top(self, #rows)
    for i = 1, Figures.shown do
        local person = rows[first + i - 1]
        if person then
            row(ui, l, i + 1, person.name, about(person), states[person.state], person.state == 1 and amber or soft,
                first + i - 1 == self.index)
        end
    end
    if data and #rows == 0 then paragraph(ui, l, 2, 2, {"Niemand gefunden.", soft}) end
    row(ui, l, 6, "Protokoll aller Flags und Todesfälle", nil, "Ansehen", mint, data ~= nil and self.index > #rows)
    if not data or self.due then return "Suche läuft ...", "Öffnen", false end
    return ("%d gefunden  ·  Pfeile wählen, Enter öffnet"):format(data.count), "Öffnen", true
end

-- What the log says about a figure.
local function history(person)
    if person.at == 0 then return "Kein Flag. Diese Figur kann nur auf Wunsch ihres Spielers sterben." end
    if person.state == 2 then return ("Verstorben am %s Uhr"):format(date(person.at)) end
    return ("Flag %s von %s, %s:"):format(person.state == 1 and "gesetzt" or "entfernt", person.author, date(person.at))
end

function draw.person(ui, self, l)
    local person = self.person
    row(ui, l, 1, person.name, about(person), states[person.state], person.state == 1 and amber or soft)
    paragraph(ui, l, 2, 3, {history(person), soft}, {person.reason, paper})
    if person.state == 2 then return "Der Tod lässt sich nicht zurücknehmen.", "" end
    entry(ui, l, 4, 5, self.reason, "Begründung")
    paragraph(ui, l, 6, 6, {person.state == 1 and "Ohne Flag endet jede Verletzung wieder mit dem Aufwachen."
        or "Mit Flag stirbt die Figur an einer Verletzung, wenn die Klinik im Dienst ist und zehn Minuten nicht hilft.", soft})
    local left = Office.reason - Text.length(self.reason.value)
    local action = person.state == 1 and "Flag entfernen" or "Flag setzen"
    if self.confirm then return action .. "? Die Person erfährt davon.", "Ja, " .. action, true end
    return self.pending and "Warte auf den Server ..." or ("Noch %d Zeichen"):format(left), action, not self.pending
end

-- Below the entries stands all about the chosen one.
function draw.log(ui, self, l)
    local data = log(self)
    if not data then return "Protokoll wird geladen ...", "" end
    if #data.rows == 0 then
        paragraph(ui, l, 1, 1, {"Noch keine Einträge.", soft})
        return "", ""
    end
    local first = top(self, #data.rows)
    for i = 1, Figures.shown do
        local item = data.rows[first + i - 1]
        if item then row(ui, l, i, item.person, date(item.at), deeds[item.deed], soft, first + i - 1 == self.index) end
    end
    local chosen = data.rows[math.min(self.index, #data.rows)]
    if chosen.deed == "died" then paragraph(ui, l, 5, 6, {"Ursache: " .. (causes[chosen.cause] or "unbekannt"), paper})
    else paragraph(ui, l, 5, 6, {("Von %s, Konto %s:"):format(chosen.author, chosen.account), soft}, {chosen.reason, paper}) end
    if data.count == 0 then return "Pfeile wählen", "" end
    return "Pfeile wählen, Enter zeigt ältere", "Ältere", true
end

function Figures.draw(ui, l, tabs, page, view)
    local self, fonts = state(ui, view), ui.hud.fonts
    Panel.draw(l, fonts, "Figuren", "F5  ·  Leitung", tabs, page)
    local hint, action, ready = draw[self.page](ui, self, l)
    local note = self.note
    Panel.label(fonts.body, note and note.text or hint, l.x, l.note, l.small and 13 or 16,
        note and (note.done and mint or amber) or self.confirm and amber or soft, l.size)
    Panel.button(fonts.bold, l.back, self.page == "list" and "Schließen" or "Zurück", false, l.small)
    if action ~= "" then Panel.button(fonts.bold, l.next, action, ready, l.small) end
end

return Figures
