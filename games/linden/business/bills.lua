local Holdings = require("games.linden.accounts.holdings")
local Places = require("games.linden.economy.places")
local Record = require("games.linden.accounts.record")
local Shift = require("games.linden.jobs.shift")
local Wire = require("games.linden.records.wire")
local nearby = require("games.linden.social.nearby")
-- Bills of a business to a figure. They stay open until the customer pays or the business takes them back. A business can
-- have `most` of them open, and `each` for the same customer. Those of a dead figure wait until the business takes them back,
-- and the next figure of the account inherits none.
local Bills = {most = 200, each = 20}

-- Send a customer everything that is still open. Nobody else learns about it.
function Bills.tell(exchange, player)
    if not exchange.companies then return end
    local rows = {}
    for _, job in ipairs(exchange.sim.world.jobs:sorted()) do
        local account = exchange.companies:of(job)
        for _, bill in ipairs(account and account.bills or {}) do
            if bill.figure == player.phone.figure then
                rows[#rows + 1] = Wire.row(job.id, bill.id, bill.cents, job.name, bill.purpose)
            end
        end
    end
    exchange.send(player.id, "invoices\n" .. table.concat(Wire.fit(rows), "\n"))
end

local function count(account, figure)
    local number = 0
    for _, bill in ipairs(account.bills) do if bill.figure == figure then number = number + 1 end end
    return number
end

-- Write a bill to the owner of a phone. Its number is that of the line in the cash book.
function Bills.issue(exchange, job, by, customer, cents, purpose)
    local reason = exchange.companies:book(job, function(account)
        if #account.bills >= Bills.most or count(account, customer.figure) >= Bills.each then return "bills" end
        local reason = Record.post(account, 0, by, "Rechnung an " .. customer.number .. ": " .. purpose)
        if reason then return reason end
        table.insert(account.bills, {id = Record.last(account), cents = cents, figure = customer.figure,
                                     name = customer.number, by = by.name, purpose = purpose})
    end)
    local player = not reason and exchange.online[customer.number]
    if player then
        Bills.tell(exchange, player)
        exchange.send(player.id, ("invoiced %d %s"):format(cents, job.name))
    end
    return reason
end

-- Take a bill back that nobody has paid yet.
function Bills.revoke(exchange, job, by, id)
    local bill
    local reason = exchange.companies:book(job, function(account)
        local place
        bill, place = Holdings.bill(account, id)
        if not bill then return "gone" end
        table.remove(account.bills, place)
        return Record.post(account, 0, by, ("Rechnung %d zurückgenommen"):format(id))
    end)
    local customer = not reason and exchange.directory.figures[bill.figure]
    local player = customer and exchange.online[customer.number]
    if player then Bills.tell(exchange, player) end
    return reason
end

-- Cash changes hands at a counter of the business while somebody is on duty there, or directly with one of its people who
-- is conscious.
local function handed(exchange, player, job)
    local companies, here = exchange.companies, Places.at(exchange.sim.world, player)
    if here and companies:at(here) == job and companies:seller(job, player) then return true end
    for _, other in pairs(exchange.sim.players) do
        if Shift.works(other, job) and other.economy.rest == 0 and nearby(exchange.sim.world, player, other) then return true end
    end
    return false
end

-- The people on duty who write bills hear that one is paid.
local function report(exchange, job, bill)
    for _, player in pairs(exchange.sim.players) do
        if Shift.works(player, job) and player.rank:may("bill") then
            exchange.send(player.id, ("invoicepaid %d %s"):format(bill.cents, bill.name))
        end
    end
end

-- Pay a bill from a draft of the customer, by card or cash. Returns a status for the economy.
function Bills.pay(exchange, player, draft, number, id, source)
    local companies, job = exchange.companies, exchange.sim.world.jobs.list[number]
    local account = job and companies and companies:of(job)
    local bill = account and Holdings.bill(account, id)
    if not bill or bill.figure ~= player.phone.figure then return "void" end
    if source == "cash" and not handed(exchange, player, job) then return "teller" end
    if draft[source] < bill.cents then return "funds" end
    draft[source] = draft[source] - bill.cents
    local sale = {cents = bill.cents, by = companies.person(player.phone), purpose = ("Rechnung %d bezahlt: %s"):format(id, bill.purpose)}
    local reason = companies:sell(job, sale, function(copy)
        local _, place = Holdings.bill(copy, id)
        table.remove(copy.bills, place)
    end, player, draft)
    if reason then return "error" end
    Bills.tell(exchange, player)
    report(exchange, job, bill)
    return "paid"
end

return Bills
