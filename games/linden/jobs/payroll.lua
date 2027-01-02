local Accounts = require("games.linden.accounts")
local Record = require("games.linden.accounts.record")
-- The wage of a shift. Every second on duty counts for the job somebody works in, and the sum waits in an account until the
-- next pay day. So it survives a logout, a change of jobs, a dismissal and starting over, but not the death of the figure.
-- A business pays its own people, see business/wages.lua, and the city everybody else.
local Payroll = {city = "$city"}

-- The account that pays a job, or nothing while nobody can read it.
local function payer(accounts, job)
    local account = accounts:open(Accounts.key(job))
    return account and (account.company and Accounts.key(job) or Payroll.city)
end

-- A second on duty. The account only learns the number of the person.
function Payroll.second(accounts, player)
    local rank = player.state.duty and player.rank
    local key = rank and rank.pay > 0 and payer(accounts, rank.job)
    if key then accounts:earn(key, player.name, player.phone.number, rank.pay) end
end

-- What the city owes somebody so far, in whole cents.
function Payroll.due(accounts, player)
    local account = accounts:open(Payroll.city)
    return account and Record.due(account, player.name) or 0
end

-- Save the draft that already holds the wage of the city and strike that sum from its account in one step.
function Payroll.settle(accounts, player, draft, cents)
    return accounts:book(Payroll.city, function(account) Record.settle(account, player.name, cents) end, player, draft) == nil
end

-- Nobody gets what the city still owed the dead.
function Payroll.forfeit(accounts, player)
    accounts:forfeit(Payroll.city, player.name)
end

return Payroll
