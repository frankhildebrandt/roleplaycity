local Ledger = require("games.linden.economy.ledger")
local Money = require("games.linden.economy.money")
local Places = require("games.linden.economy.places")
local Wire = require("games.linden.records.wire")
-- What a client learns about businesses: the counter in front of it, its open bills, and money that a business pays.
local Inbox = {actions = {}}
local actions = Inbox.actions

function actions.invoices(inbox, detail)
    inbox.invoices = {}
    for line in detail:gmatch("[^\n]+") do
        local job, id, cents, firm, purpose = unpack(Wire.split(line, "\t"))
        table.insert(inbox.invoices, {job = tonumber(job), id = tonumber(id), cents = tonumber(cents), firm = firm, purpose = purpose})
    end
end

function actions.invoiced(inbox, detail)
    local cents, firm = detail:match("^(%d+) (.+)$")
    cents = Money.read(cents)
    if cents then inbox:notify(firm, "Neue Rechnung über " .. Money.format(cents), "bank") end
end

-- The name of a customer, as far as the own contacts know the number.
function Inbox.name(inbox, name)
    local contact = inbox.contacts[name]
    return contact and contact.name or name
end

function actions.invoicepaid(inbox, detail)
    local cents, name = detail:match("^(%d+) (.+)$")
    cents = Money.read(cents)
    if cents then inbox:notify("Rechnung bezahlt", Money.format(cents) .. " von " .. Inbox.name(inbox, name), "jobs") end
end

-- The counter of a shop that a business runs: whether somebody sells, and how many pieces of each offer fit into a basket.
-- Returns whether the message was about that.
function Inbox.till(inbox, data)
    local id, open, digits = data:match("^till (%a+) ([01]) ([0-8]+)$")
    local gone = data:match("^till (%a+) %-$")
    if gone then inbox.tills[gone] = nil return true end
    local place = id and type(Places[id]) == "table" and Places[id]
    if not place or #digits ~= #place.stock then return id ~= nil end
    local left = {}
    for i, good in ipairs(place.stock) do left[good] = tonumber(digits:sub(i, i)) end
    inbox.tills[id] = {open = open == "1", left = left}
    return true
end

-- Money from a business on the bank account. Returns whether the message was about that.
function Inbox.paid(inbox, data)
    local cents, open, firm = data:match("^wage (%d+) (%d+) (.+)$")
    if firm then
        cents, open = tonumber(cents), tonumber(open)
        if cents > 0 then Ledger.credit(inbox, "Lohn · " .. firm, cents) end
        local text = cents > 0 and Money.format(cents) .. " Lohn aufs Konto" or "Dein Lohn steht noch aus"
        inbox:notify(firm, open > 0 and ("%s, offen sind %s"):format(text, Money.format(open)) or text, "bank")
        return true
    end
    cents, firm = data:match("^booked (%-?%d+) (.+)$")
    if firm then
        Ledger.credit(inbox, firm, tonumber(cents))
        return true
    end
    cents, firm = data:match("^received (%d+) (.+)$")
    if not firm then return false end
    Ledger.credit(inbox, firm, tonumber(cents))
    inbox:notify("Überweisung erhalten", Money.format(tonumber(cents)) .. " von " .. firm, "bank")
    return true
end

return Inbox
