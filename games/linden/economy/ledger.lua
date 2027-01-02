-- The statement of the bank account for this session. The server only sends balances and credits, so a difference
-- between two balances is explained by the request that caused it.
local Notices = require("games.linden.social.notices")
local Ledger = {most = 48}

local function add(inbox, text, cents)
    table.insert(inbox.ledger, 1, {text = text, amount = cents, time = Notices.time(inbox)})
    inbox.ledger[Ledger.most + 1] = nil
end

local names = {deposit = "Einzahlung", withdraw = "Auszahlung", fine = "Bußgeld", car = "Autokauf", deal = "Autokauf", haul = "Überführung", invoice = "Rechnung",
               redeem = "Hookline Recovery", home = "Miete"}

local function describe(inbox, action)
    local verb, number = (action or ""):match("^%d+ (%a+) ?(%d*)")
    if verb == "wire" then
        local contact = inbox.contacts[number]
        return contact and contact.name or number
    end
    return names[verb] or "Einkauf und Service"
end

-- Remember the request until its answer changes the balance.
function Ledger.expect(inbox, action)
    if action ~= "view" then inbox.spending = action end
end

function Ledger.credit(inbox, text, cents)
    if not inbox.banked then return end
    add(inbox, text, cents)
    inbox.banked = inbox.banked + cents
end

function Ledger.sync(inbox, state)
    local change = state.bank - (inbox.banked or state.bank)
    if change ~= 0 then add(inbox, describe(inbox, inbox.spending), change) end
    inbox.banked, inbox.spending = state.bank, nil
end

return Ledger
