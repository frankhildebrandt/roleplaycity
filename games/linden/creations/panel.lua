-- The tab of the project leadership for articles of its own: find, create, change, retire and issue them, and read the
-- log. creations/draw.lua shows what this module keeps.
local Draw = require("games.linden.creations.draw")
local Field = require("games.linden.devices.field")
local Fields = require("games.linden.creations.fields")
local Numbers = require("games.linden.creations.numbers")
local Panel = require("games.linden.ui.panel")
local Text = require("games.linden.social.text")
local typed = require("games.linden.ui.typed")
-- "wait" is the pause after a letter before the search starts, "patience" the time after which a question is repeated.
local Articles = {wait = 0.3, patience = 3}
-- What the server has done after these answers. Everything else is a refusal.
local done = {created = true, edited = true, withdrawn = true, restored = true, added = true}
local steps = {grams = 10, w = 1, h = 1}

local function state(ui, view)
    ui.articles = ui.articles or {page = "list", search = Field.new(Fields.name), index = 1, before = 0}
    ui.articles.inbox = view.inbox
    return ui.articles
end

-- Questions go past the menu, which would otherwise lock the keys until the answer arrives. The inbox counts them, so that
-- a menu that has just been opened does not take an answer to the last one for its own.
local function ask(ui, self, kind, detail, single)
    local serial = (self.inbox.asked or 0) + 1
    self.inbox.asked = serial
    self.question = {kind = kind, detail = detail, single = single, serial = serial, at = clock.now()}
    ui.hud:send(("admin goods %s %d %s"):format(kind, serial, detail))
end

-- Ask for what the page shows: the article that is open, or the list.
local function look(ui, self)
    self.due = nil
    if self.item then return ask(ui, self, "list", "0 " .. Numbers.id(self.item.index), true) end
    ask(ui, self, "list", self.before .. " " .. Text.trim(self.search.value))
end

local function read(ui, self, before)
    if self.page ~= "log" then self.behind, self.log = self.page, nil end
    self.page, self.index = "log", 1
    ask(ui, self, "log", ("%d %d"):format(before, self.behind == "item" and self.item.index or 0))
end

-- Follow the chosen article into a new answer. What somebody has typed stays, all else in the form is renewed, and also
-- what has become final meanwhile.
local function renew(self, rows)
    local item = self.item
    if not item then return end
    for _, row in ipairs(rows) do
        if row.index == item.index then
            for key, field in pairs(self.form or {}) do
                if field.value == Draw.value(key, item) or row.issued > 0 and Fields.fixed[key] then field.value = Draw.value(key, row) end
            end
            if row.retired ~= item.retired then self.confirm = nil end
            self.item = row
        end
    end
end

-- Take the answer to the last question. An unanswered one is asked again.
local function listen(ui, self)
    local question = self.question
    if not question then return end
    local answer = self.inbox.creations and self.inbox.creations[question.kind]
    if answer and answer.request == question.serial then
        self.question = nil
        if not question.single then self[question.kind] = answer end
        if question.kind == "list" then renew(self, answer.rows) end
    elseif clock.now() - question.at > Articles.patience then
        ask(ui, self, question.kind, question.detail, question.single)
    end
end

-- The menu has shown the answer to an order. Then the list is out of date. Somebody may have left the form meanwhile.
local function settle(ui, self)
    if not self.order or ui.pending then return end
    local status = self.inbox.admin.status
    self.order, self.success = nil, done[status]
    if status == "created" and self.form then
        self.page, self.item, self.form, self.index, self.before, self.search.value = "list", nil, nil, 1, 0, ""
    elseif status == "edited" and self.form then
        self.page, self.form, self.index = "item", nil, 1
    end
    look(ui, self)
end

local function order(ui, self, view, command)
    self.order, self.confirm = true, nil
    ui:send(view, command)
end

-- Every page leads back to the one before. Returns whether there was one.
local function back(ui, self)
    ui.note = nil
    if self.confirm then self.confirm = nil return true end
    if self.page == "log" then
        self.page, self.index, self.log = self.behind, 1, nil
    elseif self.page == "form" then
        self.page, self.form, self.index = self.item and "item" or "list", nil, 1
    elseif self.page == "item" then
        self.page, self.item, self.index = "list", nil, 1
    elseif self.before > 0 then
        self.before, self.index = 0, 1
    else
        return false
    end
    look(ui, self)
    return true
end

function Articles.back(ui) return ui.articles ~= nil and back(ui, ui.articles) end

-- The form needs the keys that otherwise change the tab.
function Articles.keeps(ui) return ui.articles ~= nil and ui.articles.page == "form" end

local function direction()
    local wheel = input.wheel()
    if typed(key.up) or wheel > 0 then return -1 elseif typed(key.down) or wheel < 0 then return 1 end
    return 0
end

local function move(ui, self, count)
    local by = direction()
    if by == 0 then return end
    self.index, self.confirm, ui.note = (math.min(self.index, count) - 1 + by) % count + 1, nil, nil
end

-- Start with an empty form or with the fields of an article.
local function edit(self, item)
    self.page, self.index, self.form = "form", 1, {}
    for _, name in ipairs(Fields.order) do
        local numeric = steps[name] and {only = "%d"}
        self.form[name] = Field.new(numeric and (name == "grams" and 5 or 1) or Fields[name], numeric)
        self.form[name].value = Draw.value(name, item or Draw.blank)
    end
end

local pages = {}

function pages.list(ui, self, l, hit)
    local before = self.search.value
    local enter = Field.type(self.search)
    if self.search.value ~= before then
        self.due, self.index, self.before, ui.note = clock.now() + Articles.wait, 1, 0, nil
    end
    local entries = Draw.entries(self)
    move(ui, self, #entries)
    for i, area in pairs(Draw.places(self, l, #entries)) do
        if hit(area) then self.index, enter = i, true end
    end
    if not enter and not hit(l.next) then return end
    if self.due then return look(ui, self) end
    -- The latest answer may have been shorter than the one before.
    local entry = entries[math.min(self.index, #entries)]
    if entry.kind == "item" then self.page, self.item, self.index, ui.note = "item", entry.item, 1, nil
    elseif entry.kind == "older" then
        self.before, self.index = entry.before, 1
        look(ui, self)
    elseif entry.kind == "new" then self.item, ui.note = nil, nil edit(self)
    else read(ui, self, 0) end
end

function pages.item(ui, self, l, hit, view)
    local item, actions = self.item, Draw.actions(self.item)
    move(ui, self, #actions)
    local enter = input.pressed(key.enter) or hit(l.next)
    for i, area in ipairs(Draw.buttons(l)) do
        if hit(area) then
            if i ~= self.index then self.confirm = nil end
            self.index, enter = i, true
        end
    end
    if not enter or ui.pending then return end
    local kind = actions[self.index].kind
    if kind == "issue" then
        if item.retired then return end
        order(ui, self, view, ("item %s %s"):format(view.inbox.admin.revision, Numbers.id(item.index)))
    elseif kind == "edit" then ui.note = nil edit(self, item)
    elseif kind == "log" then ui.note = nil read(ui, self, 0)
    elseif not self.confirm then self.confirm, ui.note = true, nil
    else order(ui, self, view, ("goods %s %d %d"):format(kind, item.index, item.revision)) end
end

-- Left and right step through numbers and choices.
local function turn(self, name, by)
    local field, choices = self.form[name], Fields.choices[name]
    if choices then
        field.value = choices[(choices[field.value].index - 1 + by) % #choices + 1].id
    elseif name == "stack" then
        field.value = field.value == "1" and "0" or "1"
    elseif steps[name] then
        field.value = tostring(math.max(1, math.min(Fields[name], (tonumber(field.value) or 0) + by * steps[name])))
    end
end

local function save(ui, self, view)
    local fields = {}
    for name, field in pairs(self.form) do fields[name] = field.value end
    local line = Fields.write(fields)
    if not Fields.read(line) then
        self.success = false
        ui.note = Text.trim(fields.name) == "" and "Gib dem Gegenstand einen Namen."
            or ("Erlaubt: 1 bis %d g, Breite 1 bis %d, Höhe 1 bis %d."):format(Fields.grams, Fields.w, Fields.h)
        return
    end
    local item = self.item
    order(ui, self, view, item and ("goods edit %d %d %s"):format(item.index, item.revision, line) or "goods new " .. line)
end

function pages.form(ui, self, l, hit, view)
    local names = Draw.names(self)
    local by = direction()
    if input.pressed(key.tab) then by = input.down(key.shift) and -1 or 1 end
    if by ~= 0 then self.index = (self.index - 1 + by) % #names + 1 end
    for i, area in ipairs(Draw.cells(self, l)) do
        if hit(area) then
            if i == self.index and not Draw.final(self, names[i]) and not steps[names[i]] then turn(self, names[i], 1) end
            self.index = i
        end
    end
    local name = names[self.index]
    local field, enter = self.form[name], input.pressed(key.enter)
    local before = field.value
    if not Draw.final(self, name) then
        if typed(key.left) then turn(self, name, -1) elseif typed(key.right) then turn(self, name, 1) end
        if not Fields.choices[name] and name ~= "stack" then Field.type(field) end
    end
    if field.value ~= before then ui.note = nil end
    if enter or hit(l.next) then save(ui, self, view) end
end

function pages.log(ui, self, l, hit)
    local data = self.log
    if not data or #data.rows == 0 then return end
    move(ui, self, #data.rows)
    local first = Draw.first(self, #data.rows)
    for i = 1, Draw.shown do
        if hit(l.rows[i]) and data.rows[first + i - 1] then self.index = first + i - 1 end
    end
    if data.more and not self.question and (input.pressed(key.enter) or hit(l.next)) then
        read(ui, self, data.rows[#data.rows].id)
    end
end

-- Returns true if the menu closes.
function Articles.control(ui, l, view)
    local self = state(ui, view)
    settle(ui, self)
    listen(ui, self)
    if not self.list and not self.question or self.due and clock.now() >= self.due then look(ui, self) end
    local x, y = input.position()
    local clicked = input.clicked(0)
    local function hit(area) return clicked and Panel.hit(area, x, y) end
    for i, area in ipairs(l.tabs) do if hit(area) then return ui:select(i) end end
    if hit(l.back) then return not back(ui, self) end
    pages[self.page](ui, self, l, hit, view)
end

function Articles.draw(ui, l, tabs, page, view)
    Draw.panel(ui, state(ui, view), l, tabs, page)
end

return Articles
