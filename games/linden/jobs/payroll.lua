local Money = require("games.linden.economy.money")
local Roster = require("games.linden.jobs.roster")
-- The wage of a shift. Every second on duty counts for the job somebody works in, and the sum waits in an account until the
-- next pay day. So it survives a logout, a change of jobs and even the dismissal.
local Payroll = {city = "$city"}

-- A second on duty.
function Payroll.second(accounts, player)
    local rank = player.state.duty and player.rank
    if accounts and rank and rank.pay > 0 then accounts:earn(Payroll.city, Roster.figure(player), rank.pay) end
end

-- What has come together so far, in whole cents.
function Payroll.due(accounts, player)
    local account = accounts and accounts:open(Payroll.city)
    return account and math.floor((account.wages[Roster.figure(player)] or 0) / Money.interval) or 0
end

-- Save the draft that already holds the wage and strike that sum from the account in one step. The fraction of a cent stays.
function Payroll.settle(accounts, player, draft, cents)
    local figure = Roster.figure(player)
    return accounts:book(Payroll.city, function(account)
        local rest = account.wages[figure] - cents * Money.interval
        account.wages[figure] = rest > 0 and rest or nil
    end, player, draft) == nil
end

return Payroll
