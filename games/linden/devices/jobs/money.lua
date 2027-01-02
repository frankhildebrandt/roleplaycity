-- One form for everything that moves money of a business: pay in and out, transfer, pay for an order and write a bill.
local Money = require("games.linden.economy.money")
local Phonebook = require("games.linden.social.phonebook")
local Field = require("games.linden.devices.field")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Form = {confirm = {pay = true}}
local kinds = {
    deposit = {title = "Einzahlen", note = "Vom eigenen Bankkonto auf das Firmenkonto.", button = "%s einzahlen"},
    withdraw = {title = "Auszahlen", note = "Vom Firmenkonto auf das eigene Bankkonto.", button = "%s auszahlen"},
    transfer = {title = "Überweisen", note = "An eine Person, die gerade da ist, oder an einen Betrieb.", button = "%s überweisen",
                target = "Name aus den Kontakten, Nummer oder Betrieb", firm = true},
    reward = {title = "Auftrag bezahlen", note = "Lohn für jemanden aus dem Betrieb. Fehlt Geld, bleibt der Rest offen.",
              button = "%s als Lohn geben", target = "Name aus den Kontakten oder Nummer"},
    bill = {title = "Neue Rechnung", note = "Das Geld kommt auf das Firmenkonto, sobald die Rechnung bezahlt ist.",
            button = "Rechnung über %s schreiben", target = "Name aus den Kontakten oder Nummer"},
}
local order = {"target", "sum", "purpose"}

local function prepare(page)
    local kind = kinds[page.verb]
    if page.sum then return kind end
    page.sum = Field.new(9, {only = "[%d,.]"})
    if kind.target then page.target, page.purpose = Field.new(32), Field.new(80) end
    page.focus = page.target or page.sum
    return kind
end

-- The contacts that fit to what was typed so far, as long as it is not complete.
local function suggestions(c, text)
    local list, wanted = {}, Wire.fold(text)
    for _, person in ipairs(wanted ~= "" and Phonebook.sorted(c.view.inbox) or {}) do
        if not person.stranger and #list < 4 and Wire.fold(person.name):find(wanted, 1, true) then
            list[#list + 1] = {id = "to " .. person.number, label = Text.short(person.name, 18)}
        end
    end
    return list
end

-- Who gets the money: a phone number, or for a transfer also the name of a business.
local function recipient(c, kind, text)
    local contact = c.view.inbox.contacts[text]
    if text:match("^%d%d%d%d%d%d$") then return text, contact and contact.name or "Nummer " .. text end
    if kind.firm and Text.valid(text, 32) then return Text.trim(text), Text.trim(text) end
end

-- The words of the request, or nothing while something is missing.
local function request(c, kind)
    local page = c.page
    local cents = Money.parse(page.sum.value)
    if not cents then return end
    if not kind.target then return ("%d %d"):format(page.job, cents), cents end
    local to = recipient(c, kind, page.target.value)
    if not to or not Text.valid(page.purpose.value, 80) then return end
    return ("%d %d\t%s\t%s"):format(page.job, cents, to, Text.trim(page.purpose.value)), cents
end

local function fields(ui, c, kind, x, y, w)
    local page = c.page
    if kind.target then
        y = Parts.field(ui, c, "target", page.target, x, y, w, 1, kind.target) + 8
        local _, name = recipient(c, kind, page.target.value)
        local known = page.target.value:match("^%d%d%d%d%d%d$") and {{label = "An " .. name, on = true}}
        y = Parts.chips(ui, known or suggestions(c, page.target.value), x, y, w)
    end
    y = Parts.field(ui, c, "sum", page.sum, x, y, w, 1, "Betrag in Euro, zum Beispiel 12,50") + 10
    if kind.target then y = Parts.field(ui, c, "purpose", page.purpose, x, y, w, 1, "Wofür?") + 10 end
    return y
end

function Form.draw(ui, a, c)
    local kind, w = prepare(c.page), math.min(a.w, 520)
    local x = a.x + (a.w - w) / 2
    local body = Rows.head(ui, {x = x, y = a.y, w = w, h = a.h}, kind.title, kind.note)
    local y = fields(ui, c, kind, x, body.y + 4, w) + 4
    local data, cents = request(c, kind)
    if data then Parts.confirm(ui, c, "pay " .. data, kind.button:format(Money.format(cents)), x, y, w, 44)
    else ui:button("@idle", kind.title, x, y, w, 44, ui.theme.quiet, ui.theme.soft) end
end

-- Enter goes on to the next field, and the money only moves with the button.
function Form.submit(c)
    local page = c.page
    for i, name in ipairs(order) do
        local following = page[order[i + 1]]
        if page[name] == page.focus and following then page.focus = following return end
    end
end

-- The button holds the whole request, so a change after the first tap makes it ask again. The page closes at once, so
-- nobody pays twice.
function Form.press(verb, value, c)
    local page = c.page
    if verb == "to" then page.target.value, page.focus = value, page.sum
    elseif verb == "pay" then
        c.hud:send(("jobs %s %s"):format(page.verb, value))
        Stack.back(c)
    elseif page[verb] then page.focus = page[verb] end
end

return Form
