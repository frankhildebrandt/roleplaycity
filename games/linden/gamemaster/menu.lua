-- The menu of the game masters and of the team, with the tabs the server allows. It moves through the rows of a page and
-- sends one request at a time.
local Draw = require("games.linden.gamemaster.draw")
local Field = require("games.linden.devices.field")
local Forms = require("games.linden.gamemaster.forms")
local Gamepad = require("games.linden.gamepad")
local Layout = require("games.linden.gamemaster.layout")
local Orders = require("games.linden.gamemaster.orders")
local Pages = require("games.linden.gamemaster.pages")
local Panel = require("games.linden.ui.panel")
local typed = require("games.linden.ui.typed")
local Menu = {patience = 4}
Menu.__index = Menu

local done = {
    started = "Ausgelöst.", ended = "Beendet.", created = "Szene angelegt.", kept = "In der Szene gemerkt.",
    removed = "Entfernt.", main = "Das ist jetzt dein Hauptcharakter.",
}
local refused = {
    gone = "Das gibt es nicht mehr.", invalid = "Diese Angaben gehen nicht.",
    full = "Hier passt nichts mehr dazu.", wait = "Warte kurz und versuche es erneut.",
    hurt = "Lass dich zuerst versorgen.", vehicle = "Gib zuerst deinen Miet-, Dienst- oder Adminwagen zurück.",
    busy = "Steh zuerst auf, steig aus und mach die Hände frei.", taken = "Diese Rolle wird schon gespielt.",
    duty = "Beende zuerst deinen Dienst.", denied = "Lege zuerst diese Figur fertig an.",
    away = "Beende zuerst unter Läuft deine Rolle oder die Unsichtbarkeit.",
    place = "Am letzten Ort der Figur ist kein Platz. Versuche es gleich noch einmal.",
    error = "Speichern fehlgeschlagen.",
}

-- Half typed forms and the chosen scene outlast the menu.
function Menu.open(hud, view)
    local self = setmetatable({hud = hud, sheet = hud:sheet("gamemaster"), view = view, tab = 1, at = 1}, Menu)
    self.sheet.forms = self.sheet.forms or Forms.new()
    self:refresh()
    return self
end

function Menu:say(status)
    self.note = {text = done[status] or refused[status], good = done[status] ~= nil}
end

-- `after` runs once the server agrees. `part` names who is asked: the tools ("direction") or the figures ("cast").
function Menu:ask(command, after, part)
    if self.pending then return end
    part = part or "direction"
    local state = self.view.inbox[part]
    self.pending, self.note = {part = part, state = state, answer = state.answer, at = clock.now(), after = after}, nil
    self.sure = nil
    self.hud:send((part == "cast" and "figure " or "direct ") .. command)
end

-- Send an order behind a verb, unless the server would refuse it anyway.
function Menu:use(verb, order)
    local text = Orders.write(order)
    if not Orders.read(text) then return self:say("invalid") end
    self:ask(verb .. " " .. text)
end

local function answer(self)
    local pending = self.pending
    local state = pending and self.view.inbox[pending.part]
    if not pending then return end
    if not state then
        self.pending = nil
    elseif state.answer ~= pending.answer then
        self.pending = nil
        if done[state.note] and pending.after then pending.after() end
        self:say(state.note)
    elseif clock.now() - pending.at > Menu.patience then
        self.pending, self.note = nil, {text = "Keine Antwort vom Server."}
    end
end

-- The server sends scenes and log once it is asked, also if it allows the tools while the menu is already open.
local function ask(self)
    local direction = self.view.inbox.direction
    if direction and direction ~= self.asked then self.hud:send("direct view") end
    self.asked = direction
end

-- The open tab stays open while the server allows or takes others.
local function build(self)
    local inbox, titles, open = self.view.inbox, {}, self.tabs and self.tabs[self.tab]
    local pages = Pages.of(inbox)
    for i, page in ipairs(pages) do
        titles[i] = page[1]
        if page[1] == open then self.tab = i end
    end
    self.title, self.tabs, self.tab = inbox.direction and "Spielleitung" or "Team", titles, math.min(self.tab, #pages)
    self.page = pages[self.tab][2](self)
end

-- Where the chosen row is now. Two equal steps of a scene are the same for everybody, so the place decides.
local function place(self, rows)
    if not self.id or rows[self.at] and rows[self.at].id == self.id then return self.at end
    for i, row in ipairs(rows) do if row.id == self.id then return i end end
    return self.at
end

-- The chosen row stays the same one while others come and go.
function Menu:refresh()
    answer(self)
    ask(self)
    build(self)
    local rows, at = self.page.rows, self.at
    self.at = place(self, rows)
    self.at = math.max(1, math.min(self.at, #rows + (self.page.form and 2 or 0)))
    self.id = rows[self.at] and rows[self.at].id
    if self.at ~= at then build(self) end
end

function Menu:go(at)
    self.at, self.id, self.sure, self.note = at, nil, nil, nil
end

function Menu:select(tab)
    self.tab, self.inside = (tab - 1) % #self.tabs + 1, false
    self:go(1)
end

-- In a form the two buttons follow the rows.
local function walk(self, step)
    local count = #self.page.rows + (self.page.form and 2 or 0)
    if count > 0 then self:go((self.at - 1 + step) % count + 1) end
end

local function press(self, button)
    if not button or self.pending then return end
    if button.act then return button.act() end
    self.note = {text = button.why}
end

local function enter(self)
    local page = self.page
    if not page.form or self.at == #page.rows + 2 then return press(self, page.main) end
    if self.at == #page.rows + 1 then return press(self, page.extra) end
    walk(self, 1)
end

local function leave(self)
    if self.page.back then return self.page.back() end
    self.hud:dismiss()
end

-- Typed letters belong to the field. Only the buttons of a gamepad still turn the pages there.
local function keys(self, l)
    local row = self.page.rows[self.at]
    local field = row and row.field
    local free = not field or Gamepad.used()
    if input.pressed(key.escape) then return leave(self) end
    if input.pressed(key.tab) or free and input.pressed(string.byte("E")) then return self:select(self.tab + 1) end
    if free and input.pressed(string.byte("Q")) then return self:select(self.tab - 1) end
    local step = (typed(key.down) and 1 or 0) - (typed(key.up) and 1 or 0)
    if step ~= 0 then return walk(self, step) end
    local turn = (typed(key.right) and 1 or 0) - (typed(key.left) and 1 or 0)
    if turn ~= 0 and row and row.list then return Forms.shift(row, turn) end
    if turn ~= 0 and l.pager then return self:go(l.turn(turn)) end
    if field then Field.type(field) end
    if input.pressed(key.enter) then return enter(self) end
    if free and not self.page.form and input.pressed(key.space) then press(self, self.page.extra) end
end

local function click(self, l)
    local x, y = input.position()
    local function hit(area) return area and Panel.hit(area, x, y) end
    for i, area in ipairs(l.tabs) do if hit(area) then return self:select(i) end end
    if hit(l.back) then return leave(self) end
    if hit(l.extra) then return press(self, self.page.extra) end
    if hit(l.main) then return press(self, self.page.main) end
    if hit(l.previous) then return self:go(l.turn(-1)) end
    if hit(l.more) then return self:go(l.turn(1)) end
    for _, cell in ipairs(l.cells) do
        if hit(cell) then
            local row = self.page.rows[cell.at]
            self:go(cell.at)
            if row.open then return row.open() end
            if row.list and hit(cell.zone) then Forms.shift(row, x < cell.zone.cx and -1 or 1) end
            return
        end
    end
end

-- The wheel turns the choice below the pointer and otherwise moves through the rows.
local function roll(self, l, step)
    for _, cell in ipairs(l.cells) do
        local row = self.page.rows[cell.at]
        if row.list and Panel.hit(cell.zone, input.position()) then return Forms.shift(row, step) end
    end
    walk(self, step)
end

local function open(view)
    return view.inbox.direction or view.inbox.cast
end

function Menu:control(view)
    self.view = view
    if not open(view) then return self.hud:dismiss() end
    self:refresh()
    if not window.focused() then return end
    if input.pressed(key.f5) then return self.hud:dismiss() end
    local l, wheel = Layout.of(self.page, self.at, #self.tabs), input.wheel()
    if wheel ~= 0 then return roll(self, l, wheel > 0 and -1 or 1) end
    if input.clicked(0) then return click(self, l) end
    keys(self, l)
end

function Menu:draw()
    if not open(self.view) then return end
    self:refresh()
    Draw(self, Layout.of(self.page, self.at, #self.tabs))
end

return Menu
