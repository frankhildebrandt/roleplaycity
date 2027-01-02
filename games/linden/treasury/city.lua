-- The till of the city. Fines and fees go there, the wages of its people come from there, and the project lead looks
-- after it. Every payment has its line in the cash book.
local Flows = require("games.linden.treasury.flows")
local Record = require("games.linden.accounts.record")
local Roster = require("games.linden.jobs.roster")
local City = {key = "$city", fine = "Bußgeld %d", grant = 10000000, added = "Zuschuss", taken = "Entnahme"}

-- How the cash book names somebody.
function City.by(player)
    return {figure = Roster.figure(player), name = player.characterName or player.name}
end

-- Pay cents from the bank account of a figure. The purpose is for the cash book. Returns why nothing was paid.
function City.charge(exchange, player, draft, cents, purpose)
    draft.bank = draft.bank - cents
    return exchange.accounts:book(City.key, function(account)
        return Record.post(account, cents, City.by(player), purpose)
    end, player, draft)
end

-- The number of the last entry with which the project lead changed the till, or 0. Unlike the revision of the account it
-- stays the same while businesses sell and people get their wages.
function City.mark(account)
    for i = #account.entries, 1, -1 do
        local entry = account.entries[i]
        if entry.purpose == City.added or entry.purpose == City.taken then return entry.id end
    end
    return 0
end

-- The project lead adds money to the till or, with a negative sum, takes some out. Returns why that did not happen.
function City.change(exchange, player, cents)
    return Flows.during({grant = cents}, function()
        return exchange.accounts:book(City.key, function(account)
            return Record.post(account, cents, City.by(player), cents > 0 and City.added or City.taken)
        end)
    end)
end

-- A crash right after a payment can leave its bill open in the database. Numbers of deleted bills come back, so the time
-- and the sum have to fit as well. This writes to the database, so everything has to be read by then. Returns whether it
-- is done. As long as the cash book cannot be read, nobody knows which bills are paid, and no fine may be taken.
function City.recall(exchange)
    if exchange.recalled then return true end
    local account, tickets = exchange.accounts:open(City.key), exchange.records.tickets
    if not account then return false end
    for _, entry in ipairs(account.entries) do
        local ticket = tickets.byID[tonumber(entry.purpose:match("^Bußgeld (%d+)$"))]
        if ticket and not ticket.paid and entry.cents == ticket.cents and entry.time >= ticket.at - 1 then tickets:pay(ticket) end
    end
    exchange.recalled = true
    return true
end

return City
