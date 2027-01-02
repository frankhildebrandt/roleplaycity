local Accounts = require("games.linden.accounts")
local Holdings = require("games.linden.accounts.holdings")
local Money = require("games.linden.economy.money")
local Payroll = require("games.linden.jobs.payroll")
local Record = require("games.linden.accounts.record")
local Wages = require("games.linden.business.wages")
-- The beginning and the end of a business.
local Closing = {}

-- Let a job run as a business with an empty account of its own.
function Closing.open(exchange, job)
    return exchange.companies:book(job, function(account)
        account.company = true
    end)
end

local function empty(account)
    account.balance, account.wages, account.entries = 0, {}, {}
    Holdings.begin(account)
end

-- Store and bills have to be settled before, and only the money for open wages may be left. Returns why it cannot end yet.
-- The city takes over those wages, so the people get them on their next pay day. It pays from no account of its own, so the
-- money for them ends here, or it would exist twice.
function Closing.close(exchange, job, by)
    local account = exchange.companies:of(job)
    local wages, total = Wages.open(account)
    if next(account.stock) then return "goods" end
    if #account.bills > 0 then return "billed" end
    if account.balance ~= total then return "unsettled" end
    if total == 0 then return exchange.companies:book(job, empty) end
    return exchange.accounts:pair(Accounts.key(job), empty, Payroll.city, function(city)
        for _, wage in ipairs(wages) do Record.earn(city, wage.owner, wage.name, wage.cents * Money.interval) end
        return Record.post(city, 0, by, ("Offene Löhne von %s: %s"):format(job.name, Money.format(total)))
    end)
end

return Closing
