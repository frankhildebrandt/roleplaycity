-- The money of a business: pay in and out, transfer it and pay somebody for an order.
local Company = require("games.linden.jobs.company")
local Economy = require("games.linden.economy.record")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.accounts.record")
local Shift = require("games.linden.jobs.shift")
local Wages = require("games.linden.business.wages")
local Wire = require("games.linden.records.wire")
local Funds = {requests = {}, changes = {}}
local requests, changes = Funds.requests, Funds.changes

-- The client only learns about a changed bank account if somebody tells it, see economy/service.lua.
local function show(jobs, player)
    require("games.linden.economy.service").show(jobs.world.exchange, player)
end

-- The number of a job, cents, and what else belongs to it.
local function read(data)
    local parts = Wire.split(data, "\t")
    local id, cents = parts[1]:match("^(%d+) (%d+)$")
    return id, Money.read(cents or ""), parts[2], Company.purpose(parts[3])
end

-- Move cents from the own bank account to the business, or back with a negative sum.
local function move(jobs, who, data, right, sign, purpose)
    local id, cents = read(data)
    local job, account, companies = Company.find(jobs, who, id, right)
    if not job then return account end
    if not cents then return "invalid" end
    local player = who.player
    local draft = Economy.copy(player.economy)
    draft.bank = draft.bank - sign * cents
    if draft.bank < 0 then return "purse" end
    if draft.bank > Money.limit then return "limit" end
    local reason = companies:book(job, function(copy)
        return Record.post(copy, sign * cents, companies.person(player.phone), purpose)
    end, player, draft)
    if reason then return reason end
    jobs.send(player.id, ("econ booked %d %s"):format(-sign * cents, job.name))
    show(jobs, player)
end

function changes.deposit(jobs, who, data) return move(jobs, who, data, "deposit", 1, "Einzahlung") end
function changes.withdraw(jobs, who, data) return move(jobs, who, data, "withdraw", -1, "Auszahlung") end

-- Another business by its name.
local function firm(jobs, companies, name)
    for _, job in pairs(jobs.jobs.list) do
        if Wire.fold(job.name) == Wire.fold(name) and companies:of(job) then return job end
    end
end

-- Money from a business to a figure of the own account needs the right to pay out, whichever way it takes.
local function withheld(jobs, who, job, phone)
    return jobs.sim.service.cast:owner(phone.figure) == who.player.account and not Shift.rank(who.player, job):may("withdraw")
end

local function person(jobs, job, by, phone, cents, purpose)
    local exchange = jobs.world.exchange
    local peer = exchange.online[phone.number]
    if not peer or phone.dead then return "away" end
    local draft = Economy.copy(peer.economy)
    draft.bank = draft.bank + cents
    if draft.bank > Money.limit then return "blocked" end
    local reason = exchange.companies:book(job, function(copy)
        return Record.post(copy, -cents, by, ("An %s: %s"):format(phone.number, purpose))
    end, peer, draft)
    if reason then return reason end
    exchange.send(peer.id, ("econ received %d %s"):format(cents, job.name))
    show(jobs, peer)
end

-- Send money to a phone number or to another business.
function changes.transfer(jobs, who, data)
    local id, cents, target, purpose = read(data)
    local job, account, companies = Company.find(jobs, who, id, "transfer")
    if not job then return account end
    if not cents or not purpose then return "invalid" end
    local by, phone = companies.person(who.player.phone), jobs.directory.numbers[target]
    if phone and withheld(jobs, who, job, phone) then return "rights" end
    if phone then return person(jobs, job, by, phone, cents, purpose) end
    local other = firm(jobs, companies, target)
    if not other then return "target" end
    if other == job then return "invalid" end
    return companies:transfer(job, function(copy)
        return Record.post(copy, -cents, by, ("An %s: %s"):format(other.name, purpose))
    end, other, function(copy)
        return Record.post(copy, cents, {figure = by.figure, name = job.name}, ("Von %s: %s"):format(job.name, purpose))
    end)
end

-- Promise somebody of the business a wage for an order.
function changes.reward(jobs, who, data)
    local id, cents, number, purpose = read(data)
    local job, account, companies = Company.find(jobs, who, id, "transfer")
    if not job then return account end
    local worker = jobs.directory.numbers[number]
    if not worker or not jobs.roster:rank(worker.figure, job) then return "member" end
    if withheld(jobs, who, job, worker) then return "rights" end
    if not cents or not purpose then return "invalid" end
    local reason, paid = Wages.promise(jobs.world.exchange, job, companies.person(who.player.phone), worker, cents, purpose)
    if paid then show(jobs, paid) end
    return reason
end

-- Strike the sum on screen from what a business still owes somebody. Only the server team may do that, for a promise that
-- nobody can ever pay. What was earned since then stays open. Number and sum only stand in the cash book, since more
-- people read the log of the job.
function changes.waive(jobs, who, data)
    local id, owner, cents = data:match("^(%d+) (%S+) ([1-9]%d*)$")
    local job = jobs.jobs.list[tonumber(id)]
    local account = job and jobs:business(job)
    if who.role ~= "admin" then return "rights" end
    if not account then return "private" end
    cents = tonumber(cents)
    if Record.due(account, owner) < cents then return "changed" end
    local companies = jobs.world.exchange.companies
    local text = ("Offener Lohn für %s gestrichen: %s"):format(account.wages[owner].name, Money.format(cents))
    local reason = companies:book(job, function(copy)
        Record.settle(copy, owner, cents)
        return Record.post(copy, 0, companies.person(who.player.phone), text)
    end)
    if reason then return reason end
    jobs.jobs:note(who.by, job, {subject = "Offener Lohn", after = "Gestrichen"})
end

-- What a business still owes the one who asks. Everybody may know that about themselves.
function requests.wage(jobs, who, id)
    local job = jobs.jobs.list[tonumber(id)]
    local account = job and jobs:business(job)
    if not account then return "private" end
    jobs:answer(who.player, "wage " .. id, {}, Record.due(account, who.player.name))
end

return Funds
