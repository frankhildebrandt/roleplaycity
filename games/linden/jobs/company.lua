-- The business of a job in the app: its page, the store, the bills and its shops. Money lies in the part `funds`.
local Alias = require("games.linden.cast.alias")
local Bills = require("games.linden.business.bills")
local City = require("games.linden.treasury.city")
local Closing = require("games.linden.business.closing")
local Flows = require("games.linden.treasury.flows")
local Goods = require("games.linden.economy.goods")
local Holdings = require("games.linden.accounts.holdings")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.accounts.record")
local Shift = require("games.linden.jobs.shift")
local Shops = require("games.linden.business.shops")
local Text = require("games.linden.social.text")
local Wages = require("games.linden.business.wages")
local Wire = require("games.linden.records.wire")
local Company = {requests = {}, changes = {}, text = 80, page = 40}
local requests, changes = Company.requests, Company.changes

-- The business that a request means with its account, if the rank has the right. Otherwise nothing and the reason. The
-- server team may `look` at everything, but it only moves money and goods with a rank of its own.
function Company.find(jobs, who, id, right, look)
    local job = jobs.jobs.list[tonumber(id)]
    if not job then return nil, "gone" end
    local rank = Shift.rank(who.player, job)
    if not (rank and rank:may(right)) and not (look and who.role == "admin") then return nil, "rights" end
    local account = jobs:business(job)
    if not account then return nil, "private" end
    return job, account, jobs.world.exchange.companies
end

-- A text that somebody typed, or nothing if it is empty or too long.
function Company.purpose(text)
    return text and Text.valid(text, Company.text) and Text.trim(text) or nil
end

-- The balance and everybody who still waits for a wage. Only the server team learns the accounts behind the numbers.
function requests.company(jobs, who, id)
    local job, account = Company.find(jobs, who, id, "ledger", true)
    if not job then return account end
    local list, total = Wages.open(account)
    for i, wage in ipairs(list) do list[i] = Wire.row(wage.cents, wage.name, who.role == "admin" and wage.owner or "") end
    jobs:answer(who.player, "company " .. id, list, ("%.0f"):format(account.balance), total, #account.bills)
end

-- One page of a list that grows at its end, the latest first: what comes before a number and fits into a message. Also
-- returns whether older ones follow.
local function latest(list, before, row)
    local rows = {}
    for i = #list, 1, -1 do
        if list[i].id < tonumber(before) then rows[#rows + 1] = row(list[i]) end
        if #rows > Company.page then break end
    end
    local page = Wire.fit({unpack(rows, 1, Company.page)})
    return page, #page < #rows and 1 or 0
end

local function booked(entry)
    return Wire.row(entry.id, ("%.0f"):format(entry.time), entry.cents, ("%.0f"):format(entry.balance), entry.name, entry.purpose)
end

local function billed(bill)
    return Wire.row(bill.id, bill.cents, bill.name, bill.by, bill.purpose)
end

-- The cash book, the latest entry first.
function requests.book(jobs, who, data)
    local id, before = data:match("^(%d+) (%d+)$")
    local job, account = Company.find(jobs, who, id, "ledger", true)
    if not job then return account end
    jobs:answer(who.player, "book " .. data, latest(account.entries, before, booked))
end

function requests.stock(jobs, who, id)
    local job, account = Company.find(jobs, who, id, "stock", true)
    if not job then return account end
    local rows = {}
    for i, good in ipairs(Shops.goods(account)) do rows[i] = Wire.row(good, account.stock[good] or 0) end
    jobs:answer(who.player, "stock " .. id, rows)
end

-- Order pieces from the wholesaler, or return them with a negative number at the same price. Nobody owns him, so that
-- money disappears and comes into being.
function changes.order(jobs, who, data)
    local id, good, count = data:match("^(%d+) (%a+) (%-?[1-9]%d?%d?)$")
    local job, account, companies = Company.find(jobs, who, id, "stock")
    if not job then return account end
    if not Shops.trades(account, good) then return "invalid" end
    count = tonumber(count)
    local cents, purpose = -count * Shops.wholesale(good), count > 0 and "Einkauf" or "Rückgabe"
    return Flows.during({wholesale = cents}, function()
        return companies:book(job, function(copy)
            return Holdings.move(copy, good, count) or Record.post(copy, cents, companies.person(who.player.phone),
                ("%s: %d × %s"):format(purpose, math.abs(count), Goods[good].name))
        end)
    end)
end

-- The open bills, the latest first.
function requests.bills(jobs, who, data)
    local id, before = data:match("^(%d+) (%d+)$")
    local job, account = Company.find(jobs, who, id, "bill", true)
    if not job then return account end
    jobs:answer(who.player, "bills " .. data, latest(account.bills, before, billed))
end

-- A guest role owns nothing and could never pay.
function changes.bill(jobs, who, data)
    local id, cents, number, purpose = data:match("^(%d+) ([1-9]%d*)\t(%d+)\t(.+)$")
    local job, account, companies = Company.find(jobs, who, id, "bill")
    if not job then return account end
    local customer = jobs.directory.numbers[number]
    cents, purpose = Money.read(cents), Company.purpose(purpose)
    if not customer then return "number" end
    if customer.dead or Alias.isRole(customer.figure) then return "away" end
    if not cents or not purpose then return "invalid" end
    return Bills.issue(jobs.world.exchange, job, companies.person(who.player.phone), customer, cents, purpose)
end

function changes.revoke(jobs, who, data)
    local id, number = data:match("^(%d+) (%d+)$")
    local job, account, companies = Company.find(jobs, who, id, "bill")
    if not job then return account end
    return Bills.revoke(jobs.world.exchange, job, companies.person(who.player.phone), tonumber(number))
end

-- Who runs which shop. Only the server team decides.
function requests.shops(jobs, who, id)
    local rows = {}
    if who.role ~= "admin" or not jobs.world.exchange then return "rights" end
    for i, shop in ipairs(Shops.list) do
        local job = jobs.world.exchange.companies:at(shop.id)
        rows[i] = Wire.row(shop.id, job and job.id or 0, shop.name, job and job.name or "")
    end
    jobs:answer(who.player, "shops " .. id, rows)
end

-- Hand a shop over to a business, or take it back. The goods stay with the business. While an account cannot be read, it may
-- hold that shop.
function changes.shop(jobs, who, data)
    local id, place, state = data:match("^(%d+) (%a+) ([01])$")
    local job, shop = jobs.jobs.list[tonumber(id)], Shops.list[place]
    if who.role ~= "admin" then return "rights" end
    if not job or not jobs:business(job) then return "private" end
    if not shop then return "invalid" end
    local companies = jobs.world.exchange.companies
    local owner = companies:at(place)
    for _, other in pairs(jobs.jobs.list) do if not companies:readable(other) then return "error" end end
    if state == "1" and owner then return owner == job and "same" or "occupied" end
    if state == "0" and owner ~= job then return "changed" end
    local reason = companies:book(job, function(copy) copy.shops[place] = state == "1" or nil end)
    if reason then return reason end
    jobs.jobs:note(who.by, job, {subject = "Laden · " .. shop.name, after = state == "1" and "Übergeben" or "Zurückgenommen"})
end

-- Let a job run as a business, or end that once everything is settled. Nobody opens one while the database is away: after a
-- crash its account would be left without the job.
function changes.firm(jobs, who, data)
    local id, state = data:match("^(%d+) ([01])$")
    local job, exchange = jobs.jobs.list[tonumber(id)], jobs.world.exchange
    if who.role ~= "admin" or not exchange then return "rights" end
    if not job then return "gone" end
    if (state == "1") == (jobs:business(job) ~= nil) then return "same" end
    if state == "1" and jobs.directory:offline() then return "offline" end
    local reason
    if state == "1" then reason = Closing.open(exchange, job)
    else reason = Closing.close(exchange, job, City.by(who.player)) end
    if reason then return reason end
    jobs.jobs:note(who.by, job, {subject = "Betrieb", after = state == "1" and "Eröffnet" or "Geschlossen"})
    jobs:renew(job)
end

return Company
