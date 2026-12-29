local Text = require("games.linden.social.text")
local Pages = require("games.linden.business.pages")
local Forms = require("games.linden.business.forms")
local draw = require("games.linden.business.draw")
local App = {title = "Unternehmen", label = "Firmen", tablet = true, icon = "business", color = 0x185267}
local Desk = {}
Desk.__index = Desk

local function desk(view)
    local mail = view.inbox.business
    if not mail.desk then mail.desk = setmetatable({mail = mail}, Desk) end
    return mail.desk
end

function Desk:tab(name)
    self.page, self.active = {id = name}, name
    self.hud.scroll, self.note = 0, nil
end

function Desk:open(name, value)
    self.page = {id = name, value = value, parent = self.page}
    self.hud.scroll, self.note = 0, nil
end

function Desk:row(id, title, detail, value, press)
    local row = {id = id, title = title, detail = detail, value = value}
    self.rows[#self.rows+1] = row
    if press then self.keys[id] = press end
    return row
end

function Desk:button(id, label, press, danger)
    self.buttons[#self.buttons+1] = {id = id, label = label, danger = danger}
    self.keys[id] = press
end

-- Only the reviewed snapshot can authorise a payment, dismissal or handover.
function Desk:send(action, tab)
    if self.mail.pending then return end
    local data = action and self.state.ticket .. " " .. action or "view"
    self.mail.pending, self.destination = clock.now(), tab
    self.hud:send("business " .. data)
end

local function refresh(self)
    self:send(nil, self.active)
end

-- An incoming offer may interrupt a review, but must not erase the text being edited.
local function editing(self, state)
    if not self.state or not self.page or self.destination then return end
    local page = self.page.id == "review" and self.page.parent or self.page
    if page.id ~= "form" then return end
    local form = page.value
    if form.verb == "found" then return not state.firm and not state.job and page end
    if not state.firm then return end
    if form.slot ~= 0 then
        local before, now = self.state.firm.staff[form.slot], state.firm.staff[form.slot]
        if not now or not now.online or now.role ~= form.verb or now.name ~= before.name or now.wage ~= before.wage then
            form.slot, self.note = 0, "Vertrag geändert. Wähle die Übergabe erneut."
        end
    end
    return page
end

local function sync(self)
    local state = self.mail.state
    local draft = editing(self, state)
    if draft then self.page, self.state = draft, state return end
    local tab = self.destination or (#state.orders > 0 and "orders" or "overview")
    if tab ~= "orders" and not state.firm then tab = "overview" end
    self:tab(tab)
    self.state, self.destination = state, nil
end

function App.draw(ui, view, hud)
    local self = desk(view)
    self.hud, self.keys, self.rows, self.buttons, self.field = hud, {}, {}, {}, nil
    local mail, inbox = self.mail, view.inbox
    if mail.pending and clock.now() - mail.pending > 4 then
        mail.pending, mail.state = nil, nil
        self.note = "Keine Antwort. Vor dem nächsten Versuch neu laden."
    end
    if not mail.pending and (not self.started or self.inventory ~= inbox.economy or self.credit ~= inbox.credit) then
        self.started, self.inventory, self.credit = true, inbox.economy, inbox.credit
        refresh(self)
    end
    self.keys.refresh = function() refresh(self) end
    if mail.state and self.state ~= mail.state then sync(self) end
    self.state = mail.state
    if self.state then
        if self.page.parent then
            self.keys.back = function() self.page, hud.scroll, self.note = self.page.parent, 0, nil end
        end
        self.title, self.detail, self.hint = nil, nil, nil
        local build = Pages[self.page.id] or Forms[self.page.id]
        build(self, self.page.value, inbox)
    end
    draw(self, ui)
end

function App.press(action, view)
    local self = desk(view)
    if self.mail.pending or not self.keys or not self.keys[action] then return end
    if self.mail.state ~= self.state then return end
    self.note, self.mail.status = nil, nil
    self.keys[action]()
end

function App.control(view)
    local self = desk(view)
    if not self.field or self.page.id ~= "form" then return false end
    if self.mail.pending or not self.mail.state then return true end
    local form, field = self.page.value, self.field
    local value = form[field] or ""
    if input.pressed(key.backspace) or input.repeated(key.backspace) then value = Text.erase(value) end
    while true do
        local code = input.codepoint()
        if code == 0 then break end
        if not input.command() then value = Text.append(value, code) end
    end
    form[field] = value
    if self.mail.state == self.state and input.pressed(key.enter) then Forms.next(self, form) end
    return true
end

return App
