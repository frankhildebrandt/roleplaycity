-- An order on the screen that brings a car to another car park: its price, its time and what became of the payment.
local Garages = require("games.linden.ownership.garages")
local Ledger = require("games.linden.economy.ledger")
local Money = require("games.linden.economy.money")
local Transfer = require("games.linden.berth.transfer")
local Order = {}
Order.__index = Order

local notes = {
    funds = "Das Guthaben auf dem Konto reicht nicht.", error = "Speichern fehlgeschlagen. Nichts bezahlt.",
    changed = "Preis oder Guthaben geändert. Bitte erneut prüfen.", rights = "Dir fehlt der Schlüssel.",
    out = "Der Wagen ist gerade auf der Straße.", transit = "Der Wagen wird schon überführt.",
}

function Order.new(hud, inbox, entry, lot)
    local self = setmetatable({hud = hud, inbox = inbox, entry = entry, lot = lot, from = Garages[entry.garage]}, Order)
    self.fee, self.minutes = Transfer.quote(self.from, lot)
    self:send("view")
    return self
end

function Order:send(action)
    self.waiting = {since = clock.now(), last = self.inbox.economy, action = action}
    Ledger.expect(self.inbox, action)
    self.hud:send("econ " .. action)
end

function Order:account()
    return self.inbox.economy and self.inbox.economy.state
end

-- The lines to check before paying.
function Order:lines()
    local money = self:account()
    local rest = money and (money.bank < self.fee and "reicht nicht" or Money.format(money.bank - self.fee)) or "..."
    return {
        {"Von", self.from.name}, {"Nach", self.lot.name}, {"Dauer", self.minutes .. " min"},
        {"Kosten", Money.format(self.fee)}, {"Konto danach", rest},
    }
end

-- A lost answer only triggers a fresh look at the balance, never a second payment.
function Order:sync()
    local waiting, answer = self.waiting, self.inbox.economy
    if not waiting then return end
    local looking = waiting.action == "view"
    if answer and answer ~= waiting.last and not answer.key then
        self.waiting = nil
        if looking then return end
        self.done, self.note = answer.status == "paid", notes[answer.status] or "Das geht gerade nicht."
        if not self.done then self:send("view") end
    elseif clock.now() - waiting.since > 3 then
        if not looking then self.note = "Keine Antwort. Prüfe, wo der Wagen steht." end
        self:send("view")
    end
end

function Order:pay()
    local money = self:account()
    if self.waiting or self.done or not money then return end
    if money.bank < self.fee then self.note = notes.funds return end
    self.note = nil
    self:send(("%d haul %s %d %s"):format(money.revision, self.lot.id, self.fee, self.entry.plate))
end

return Order
