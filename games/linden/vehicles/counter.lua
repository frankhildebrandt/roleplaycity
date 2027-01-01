local Assistance = require("games.linden.vehicles.assistance")
local Money = require("games.linden.economy.money")
local Panel = require("games.linden.ui.panel")
local label = Panel.label
local Counter = {}
Counter.__index = Counter
local mint, paper, soft, ink = 0x91e2c6, 0xfff9ee, 0xaac0c2, 0x11232a
local notes = {
    error = "Speichern fehlgeschlagen. Nichts bezahlt.", funds = "Guthaben reicht nicht aus.",
    busy = "Bitte erneut anhalten.", changed = "Preis oder Guthaben geändert. Bitte prüfen.",
    invalid = "Service nicht verfügbar.", serviced = "Bezahlt · Gute Fahrt!",
}

function Counter.open(hud, inbox, car)
    local self = setmetatable({hud = hud, car = car, payment = "bank",
        offer = Assistance.offer(car, inbox.rental), waiting = true}, Counter)
    inbox.economy = nil
    hud:send("econ view")
    return self
end

function Counter:sync(inbox)
    local reply = inbox.economy
    if not reply or reply == self.reply then return end
    self.reply, self.waiting = reply, false
    self.account, self.note = reply.state, notes[reply.status]
    if reply.status == "serviced" then
        self.done = true
        if self.offer.card then self.note = "Mit Tankkarte abgerechnet · Gute Fahrt!" end
    elseif reply.status == "changed" or reply.status == "ready" then
        self.offer = Assistance.offer(self.car, inbox.rental)
    end
end

function Counter:press(id, inbox)
    if id == "close" then return self.hud:dismiss() end
    if self.waiting or self.done or not self.account or not self.offer.action then return end
    if not self.offer.card and (id == "bank" or id == "cash") then
        self.payment, self.note = id, nil
    elseif id == "buy" then
        if self.account[self.payment] < self.offer.price then self.note = notes.funds return end
        self.waiting, self.note, inbox.economy = true, nil, nil
        self.hud:send(("econ %d service %d %s %d %s"):format(self.account.revision,
            self.car.id, self.offer.action, self.offer.price, self.offer.card and "card" or self.payment))
    end
end

function Counter:control(view)
    local me = view.me
    if me.state.car ~= self.car.id or me.id ~= self.car.driver or self.car.speed ~= 0 then return self.hud:dismiss() end
    self:sync(view.inbox)
    if not window.focused() then return end
    if input.pressed(key.escape) or input.pressed(string.byte("E")) then return self.hud:dismiss() end
    if input.pressed(string.byte("M")) then
        self.hud:dismiss()
        return self.hud:launch("map", view)
    end
    if input.pressed(key.left) then self:press("cash", view.inbox) end
    if input.pressed(key.right) then self:press("bank", view.inbox) end
    if input.pressed(key.enter) then
        return self:press((self.done or not self.offer.action) and "close" or "buy", view.inbox)
    end
    if input.clicked(0) then
        for id, rect in pairs(self.buttons or {}) do
            if Panel.hit(rect, input.position()) then return self:press(id, view.inbox) end
        end
    end
end

-- Keep the vehicle visible under a compact receipt, even on a small display.
function Counter:draw()
    local fonts, offer = self.hud.fonts, self.offer
    local width, height = window.size()
    local scale = math.min(1.15, (width - 28)/420, (height - 28)/328)
    overlay.rect(0, 0, width, height, 0, 0x68091218)
    overlay.push(width/2 - 210*scale, height/2 - 164*scale, scale)
    overlay.rect(0, 0, 420, 328, 14, ink)
    overlay.rect(22, 23, 8, 8, 4, mint)
    label(fonts.bold, "FJORDFUNKE", 38, 27, 13, mint, 150)
    label(fonts.body, self.car.spec.name, 398, 27, 14, soft, 193, "right")
    label(fonts.bold, offer.title, 22, 68, 28, paper, 234)
    if offer.price then label(fonts.bold, Money.format(offer.price), 398, 68, 22, mint, 146, "right") end
    label(fonts.body, offer.desc, 22, 107, 18, paper, 376)
    label(fonts.body, offer.detail or "", 22, 134, 15, soft, 376)
    overlay.rect(22, 156, 376, 1, 0, 0x344c53)
    self.buttons = {}
    local function button(id, x, y, w, h, text, selected)
        local r = {x = width/2+(x-210)*scale, y = height/2+(y-164)*scale, w = w*scale, h = h*scale}
        self.buttons[id] = r
        local over = Panel.hit(r, input.position())
        overlay.rect(x, y, w, h, 7, selected and mint or over and 0x46656b or 0x22393f)
        label(fonts.bold, text, x+w/2, y+h/2, 16, selected and ink or paper, w-20, "center")
    end
    if offer.card then
        overlay.rect(22, 176, 376, 41, 7, 0x22393f)
        label(fonts.bold, offer.title .. " in der Miete enthalten", 210, 196, 16, mint, 356, "center")
    elseif self.account and offer.action then
        button("cash", 22, 176, 183, 41, "Bar · " .. Money.format(self.account.cash), self.payment == "cash")
        button("bank", 215, 176, 183, 41, "Konto · " .. Money.format(self.account.bank), self.payment == "bank")
    end
    local hint = self.note or (self.waiting and "Verbinde mit Kasse" or "")
    label(fonts.body, hint, 22, 240, 16, self.done and mint or 0xffcd86, 376)
    if offer.action and not self.done and self.account then
        button("close", 22, 267, 142, 41, "Schließen")
        local title = offer.card and offer.title or "Bezahlen"
        button("buy", 174, 267, 224, 41, self.waiting and "Bitte warten" or title, not self.waiting)
    else
        button("close", 22, 267, 376, 41, "Schließen", true)
    end
    overlay.pop()
end

return Counter
