local Economy = require("games.linden.economy.record")
local Lineage = require("games.linden.character.lineage")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.accounts.record")
-- The wages that a business owes its people. It can only pay from its own account. What is missing stays open, and both
-- sides see it.
local Wages = {}

-- Everybody who still waits for at least a cent, and the sum of that.
function Wages.open(account)
    local list, total = {}, 0
    for owner in pairs(account.wages) do
        local cents = Record.due(account, owner)
        if cents > 0 then
            list[#list + 1], total = {owner = owner, name = account.wages[owner].name, cents = cents}, total + cents
        end
    end
    table.sort(list, function(a, b) return a.name == b.name and a.owner < b.owner or a.name < b.name end)
    return list, total
end

-- Pay somebody what a business owes, as far as its money and the room on the bank account allow. Returns whether that
-- changed the bank account.
function Wages.collect(exchange, player, job)
    local account, owner = exchange.companies:of(job), player.name
    local due = Record.due(account, owner)
    if due == 0 then return false end
    local cents = math.max(0, math.min(due, account.balance, Money.limit - player.economy.bank))
    if cents > 0 then
        local draft = Economy.copy(player.economy)
        draft.bank = draft.bank + cents
        local reason = exchange.companies:book(job, function(copy)
            Record.settle(copy, owner, cents)
            return Record.post(copy, -cents, exchange.companies.person(player.phone), "Lohn")
        end, player, draft)
        if reason then return false end
    end
    exchange.send(player.id, ("econ wage %d %d %s"):format(cents, due - cents, job.name))
    return cents > 0
end

-- Pay day: ask every business that owes somebody money, also a former one.
function Wages.payday(exchange, player)
    local paid = false
    for _, job in ipairs(exchange.companies and exchange.sim.world.jobs:sorted() or {}) do
        if exchange.companies:of(job) then paid = Wages.collect(exchange, player, job) or paid end
    end
    return paid
end

-- Promise somebody a wage for an order. It is paid at once if the person is here and the money is enough.
function Wages.promise(exchange, job, by, worker, cents, purpose)
    local reason = exchange.companies:book(job, function(account)
        Record.earn(account, worker.figure:match("^[^:]+"), worker.number, cents * Money.interval)
        return Record.post(account, 0, by, ("Auftrag für %s, %s: %s"):format(worker.number, Money.format(cents), purpose))
    end)
    local player = not reason and exchange.online[worker.number]
    return reason, player and Wages.collect(exchange, player, job) and player or nil
end

-- Nobody gets what businesses still owed the dead. The money stays with them, and the cash book says why. Less than a cent
-- lapses without a word.
function Wages.forfeit(exchange, former)
    local by = {figure = Lineage.figure(former), name = "Tod der Figur"}
    for _, job in ipairs(exchange.sim.world.jobs:sorted()) do
        local account = exchange.companies:of(job)
        local wage = account and account.wages[former.name]
        if wage then
            local cents = Record.due(account, former.name)
            exchange.companies:forfeit(job, former.name, by,
                cents > 0 and ("Offener Lohn für %s verfallen: %s"):format(wage.name, Money.format(cents)) or nil)
        end
    end
end

return Wages
