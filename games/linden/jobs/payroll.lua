local City = require("games.linden.treasury.city")
local Record = require("games.linden.accounts.record")
local Tax = require("games.linden.treasury.tax")
-- The wage of a shift. Every second on duty counts for the job somebody works in, and the sum waits in an account until the
-- next pay day. So it survives a logout, a change of jobs, a dismissal and starting over, but not the death of the figure.
-- The city pays from its till. If that is empty, everybody still gets the minimum, and the rest stays due.
local Payroll = {city = City.key}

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

-- The wage of this pay day, at most "room", and how much of it the till cannot cover. That part comes into being.
function Payroll.share(accounts, player, room)
    local due = math.min(room, Payroll.due(accounts, player))
    if due <= 0 then return 0, 0 end
    local covered = math.min(due, accounts:open(Payroll.city).balance)
    local wage = math.max(covered, math.min(due, Tax.minimum))
    return wage, wage - covered
end

-- Save the draft that already holds the wage and strike that sum from the account in one step.
function Payroll.settle(accounts, player, draft, wage, relief)
    return accounts:book(Payroll.city, function(account)
        Record.settle(account, player.name, wage)
        if wage > relief then return Record.post(account, relief - wage, City.by(player), "Lohn") end
    end, player, draft) == nil
end

-- All wages that the city owes, in cents.
function Payroll.owed(account)
    local sum = 0
    for owner in pairs(account.wages) do sum = sum + Record.due(account, owner) end
    return sum
end

-- Nobody gets the open wage of the dead.
function Payroll.forfeit(accounts, player)
    accounts:forfeit(Payroll.city, player.name)
end

return Payroll
