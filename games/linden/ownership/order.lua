-- A paid order on the screen, mostly for a car: what it costs, the lines to check and what became of the payment. Berth brings a
-- car to another car park, Hookline Recovery hands a towed one back, and another player sells their own.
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
    held = "Der Wagen muss erst ausgelöst werden.", locked = "Die Polizei hat den Wagen noch nicht freigegeben.",
    full = "Alle Übergabeplätze sind belegt.", sold = "Gerade ist kein Kennzeichen dieser Bauart frei.",
    far = "Dafür musst du vor Ort sein.", near = "Ihr müsst euch sehen und nah beieinander stehen.",
    driven = "Erst müssen alle aussteigen.", gone = "Das Angebot gilt nicht mehr.",
    limit = "Auf das andere Konto passt der Betrag nicht.",
}

-- `words` holds the notes of an order that is not about a car: one per answer, and "lost" for none at all. An order whose
-- price can change while it is open has a function `quote` that returns the present fee and request.
function Order.new(hud, inbox, entry, fee, request, rows, words)
    local self = setmetatable({hud = hud, inbox = inbox, entry = entry, fee = fee, request = request, rows = rows,
                               words = words or {}}, Order)
    self:send("view")
    return self
end

function Order.priced(hud, inbox, entry, quote, rows, words)
    local fee, request = quote()
    local self = Order.new(hud, inbox, entry, fee, request, rows, words)
    self.quote = quote
    return self
end

function Order.haul(hud, inbox, entry, lot)
    local from = Garages[entry.garage]
    local function quote()
        local fee = Transfer.quote(from, lot)
        return fee, ("haul %s %d %s"):format(lot.id, fee, entry.plate)
    end
    local _, minutes = Transfer.quote(from, lot)
    return Order.priced(hud, inbox, entry, quote, {{"Von", from.name}, {"Nach", lot.name}, {"Dauer", minutes .. " min"}})
end

function Order.redeem(hud, inbox, entry)
    local impound = entry.impound
    local function quote()
        local latest = inbox.cars:find(entry.plate)
        local fee = (latest and latest.impound or impound).fee
        return fee, ("redeem %d %s"):format(fee, entry.plate)
    end
    return Order.priced(hud, inbox, entry, quote, {{"Grund", impound.name}})
end

-- Agree to the offer of another player.
function Order.deal(hud, inbox, bid)
    local self = Order.new(hud, inbox, bid, bid.cents, "deal " .. bid.id, {})
    self.bid = bid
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
    local lines = {unpack(self.rows)}
    lines[#lines + 1] = {"Kosten", Money.format(self.fee)}
    lines[#lines + 1] = {"Konto danach", rest}
    return lines
end

-- A lost answer only triggers a fresh look at the balance, never a second payment.
function Order:sync()
    local waiting, answer = self.waiting, self.inbox.economy
    if not waiting then return end
    local looking = waiting.action == "view"
    if answer and answer ~= waiting.last and not answer.key then
        self.waiting = nil
        if looking then return end
        self.done, self.note = answer.status == "paid", self.words[answer.status] or notes[answer.status]
            or "Das geht gerade nicht."
        if answer.status == "changed" then self:requote() end
        if not self.done then self:send("view") end
    elseif clock.now() - waiting.since > 3 then
        if not looking then self.note = self.words.lost or "Keine Antwort. Prüfe, wo der Wagen steht." end
        self:send("view")
    end
end

-- Take over the present price. It counts with the next press, when it has been on the screen.
function Order:requote()
    if self.quote then self.fee, self.request = self.quote() end
end

function Order:pay()
    local money = self:account()
    if self.waiting or self.done or not money then return end
    if money.bank < self.fee then
        self:requote()
        self.note = money.bank < self.fee and notes.funds or notes.changed
        return
    end
    self.note = nil
    self:send(money.revision .. " " .. self.request)
end

return Order
