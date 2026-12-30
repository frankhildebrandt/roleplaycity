local Makers = require("games.linden.closet.makers")
local Money = require("games.linden.economy.money")
local Name = require("games.linden.closet.name")
local Text = require("games.linden.social.text")
local UI = require("games.linden.ui.panel")

-- Pay for the new pieces of an outfit one after the other, then put it on. Every order carries the revision of the
-- last known balance, so neither a repeated packet nor a lost answer can charge twice.
local Checkout = {}
Checkout.__index = Checkout

local reasons = {
    changed = "Preis oder Kontostand hat sich geändert. Bitte noch einmal bestätigen.",
    funds = "Das Geld reicht dafür nicht.", full = "Dein Kleiderschrank ist voll.",
    invalid = "Dieses Stück gibt es hier nicht.", far = "Du stehst nicht mehr im Laden.",
    error = "Speichern fehlgeschlagen. Bitte erneut versuchen.",
}

function Checkout.new(editor, orders, sewing)
    return setmetatable({editor = editor, orders = orders, sewing = sewing, focus = 1, payment = "bank"}, Checkout)
end

function Checkout:total()
    local total = 0
    for _, order in ipairs(self.orders) do total = total + order.price end
    return total
end

function Checkout:layout()
    local l = UI.layout(2, math.max(5, math.min(8, #self.orders + 1)))
    l.shown = math.min(#l.rows - 1, #self.orders)
    return l
end

function Checkout:back()
    if not self.buying then self.editor.form = nil end
end

function Checkout:pay()
    if self.buying or not self.account then return end
    if self.sewing then
        for i, order in ipairs(self.orders) do
            order.name = Text.trim(order.name)
            if not Name.clean(order.name) then
                self.focus, self.note = i, "Diesen Namen kann der Schneider nicht einnähen."
                return
            end
        end
    end
    if self.account[self.payment] < self:total() then
        self.note = reasons.funds
        return
    end
    self.buying, self.note = true, nil
end

local function send(self, session, request)
    self.seen, self.waiting = session.inbox.economy, clock.now()
    session:action("app econ " .. request)
end

local function request(order, account, payment, sewing)
    local subject = sewing and order.content .. " " .. order.name or order.id
    return ("%d %s %s %d %s"):format(account.revision, sewing and "sew" or "buy", payment, order.price, subject)
end

-- Take one answer. A busy desk is asked again shortly, everything else ends the purchase with its reason.
local function answer(self, reply)
    self.waiting, self.account = nil, reply.state or self.account
    if reply.status == "busy" then
        self.retry = clock.now() + 0.4
    elseif reply.status == "dressed" or self.buying and reply.status == "owned" then
        table.remove(self.orders, 1)
    elseif reply.status ~= "ready" then
        self.buying, self.note = nil, reasons[reply.status] or reasons.error
    end
end

function Checkout:sync(session)
    local reply = session.inbox.economy
    if self.waiting then
        if reply and reply ~= self.seen and not reply.key then return answer(self, reply) end
        if clock.now() - self.waiting > 3 then
            self.waiting, self.account, self.buying = nil, nil, nil
            self.note = "Keine Antwort. Der Kontostand wird neu gelesen."
        end
        return
    end
    if self.retry and clock.now() < self.retry then return end
    self.retry = nil
    if not self.account then return send(self, session, "view") end
    if not self.buying then return end
    if #self.orders > 0 then return send(self, session, request(self.orders[1], self.account, self.payment, self.sewing)) end
    self.editor.form = nil
    self.editor:submit()
end

function Checkout:type()
    local order = self.orders[self.focus]
    if input.pressed(key.backspace) or input.repeated(key.backspace) then
        self.note, order.name = nil, Text.erase(order.name)
    end
    while true do
        local code = input.codepoint()
        if code == 0 then break end
        if not input.command() and Text.length(order.name) < Name.limit then
            self.note, order.name = nil, Text.append(order.name, code)
        end
    end
end

function Checkout:control()
    if self.buying then return end
    if input.pressed(key.escape) then return self:back() end
    if self.sewing then self:type() end
    if input.pressed(key.enter) then return self:pay() end
    if input.pressed(key.tab) then self.payment = self.payment == "bank" and "cash" or "bank" end
    local by = (input.pressed(key.down) and 1 or 0) - (input.pressed(key.up) and 1 or 0)
    if by ~= 0 then self.focus = (self.focus - 1 + by) % #self.orders + 1 end
    if not input.clicked(0) then return end
    local l, x, y = self:layout(), input.position()
    if UI.hit(l.back, x, y) then return self:back() end
    if UI.hit(l.next, x, y) then return self:pay() end
    for i, payment in ipairs({"bank", "cash"}) do
        if UI.hit(l.tabs[i], x, y) then self.payment = payment end
    end
    for i = 1, l.shown do
        if UI.hit(l.rows[i], x, y) then self.focus = i end
    end
end

local function line(self, fonts, r, i, size)
    local order, active = self.orders[i], self.sewing and i == self.focus
    UI.row(r, active)
    local name = order.name
    if active and clock.now() % 1 < 0.62 then name = name .. "|" end
    UI.label(fonts.bold, name, r.x + 14, r.cy - r.h * 0.17, size, 0xfff9ee, r.w * 0.64)
    UI.label(fonts.body, Makers[order.maker], r.x + 14, r.cy + r.h * 0.21, size - 2, 0xb5c9cc, r.w * 0.6)
    UI.label(fonts.bold, Money.format(order.price), r.x + r.w - 14, r.cy, size, 0xffcf8f, r.w * 0.3, "right")
end

function Checkout:draw(l)
    local fonts, size, account = self.editor.fonts, l.small and 14 or 17, self.account
    local names = {"Karte", "Bargeld"}
    if account then
        names = {"Karte   " .. Money.format(account.bank), "Bargeld   " .. Money.format(account.cash)}
    end
    UI.draw(l, fonts, self.sewing and "Auftrag" or "Kasse", self.editor.site.name, names, self.payment == "bank" and 1 or 2)
    for i = 1, l.shown do line(self, fonts, l.rows[i], i, size) end
    local r, more = l.rows[l.shown + 1], #self.orders - l.shown
    UI.label(fonts.bold, more > 0 and ("Zusammen mit %d weiteren"):format(more) or "Zusammen", r.x + 14, r.cy, size, 0xb5c9cc, r.w * 0.5)
    UI.label(fonts.bold, Money.format(self:total()), r.x + r.w - 14, r.cy, size + 3, 0x91e2c6, r.w * 0.45, "right")
    local hint = self.sewing and "Name eintippen   ·   Tab   Zahlungsart" or "Tab   Zahlungsart wechseln"
    UI.label(fonts.body, self.note or hint, l.x, l.note, size - 1, self.note and 0xffb49b or 0xb5c9cc, l.size)
    UI.button(fonts.bold, l.back, "Zurück", false, l.small)
    UI.button(fonts.bold, l.next, self.buying and "Einen Moment …" or self.sewing and "Nähen lassen" or "Bezahlen", true, l.small)
end

return Checkout
