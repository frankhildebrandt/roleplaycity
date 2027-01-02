local Record = require("games.linden.accounts.record")
-- The wage of a shift. Every second on duty counts for the job somebody works in, and the sum waits in an account until the
-- next pay day. So it survives a logout, a change of jobs, a dismissal and starting over, but not the death of the figure.
local Payroll = {city = "$city"}

-- A second on duty.
function Payroll.second(accounts, player)
    local rank = player.state.duty and player.rank
    if rank and rank.pay > 0 then
        accounts:earn(Payroll.city, player.name, player.characterName or player.name, rank.pay)
    end
end

-- What has come together so far, in whole cents.
function Payroll.due(accounts, player)
    local account = accounts:open(Payroll.city)
    return account and Record.due(account, player.name) or 0
end

-- Save the draft that already holds the wage and strike that sum from the account in one step.
function Payroll.settle(accounts, player, draft, cents)
    return accounts:book(Payroll.city, function(account) Record.settle(account, player.name, cents) end, player, draft) == nil
end

-- Nobody gets the open wage of the dead.
function Payroll.forfeit(accounts, player)
    accounts:forfeit(Payroll.city, player.name)
end

return Payroll
