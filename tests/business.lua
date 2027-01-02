-- Businesses of players: account, store, bills and wages are exact to the cent and the piece, the rights of a rank decide
-- who may do what, and neither a failing disk nor a crash loses or doubles anything.
local Fixture = require("tests.economy.fixture")
local Accounts = require("games.linden.accounts")
local Bags = require("games.linden.economy.bags")
local Created = require("games.linden.creations.fields")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Money = require("games.linden.economy.money")
local Numbers = require("games.linden.creations.numbers")
local Payroll = require("games.linden.jobs.payroll")
local Places = require("games.linden.economy.places")
local Profiles = require("engine.profiles")
local Record = require("games.linden.accounts.record")
local Roster = require("games.linden.jobs.roster")
local Shops = require("games.linden.business.shops")
local Till = require("games.linden.business.till")
local Economy = require("games.linden.economy.record")
local Carried = require("games.linden.economy.carried")
local City = require("games.linden.treasury.city")
local Tax = require("games.linden.treasury.tax")
local reasons = require("games.linden.jobs.inbox").reasons

-- One server with the people of this test and the words to talk to it.
local Scene = {}
Scene.__index = Scene
local rights = "duty,doors,cars,ledger,deposit,withdraw,transfer,stock,bill"

function Scene:ask(player, message)
    local jobs = self.f.inbox[player.id].jobs
    jobs.reply, jobs.answers = nil, {}
    self.f:send(player, "jobs " .. message)
    return jobs.reply and (jobs.reply.reason or "done"), jobs.answers[message]
end

function Scene:done(player, message)
    local reply = self:ask(player, message)
    assert(reply == "done", message .. " was answered with " .. tostring(reply))
end

function Scene:refused(player, message, reason)
    local reply, answer = self:ask(player, message)
    assert(not answer and reply == assert(reasons[reason], reason), message .. " was answered with " .. tostring(reply))
end

function Scene:read(player, message)
    local reply, answer = self:ask(player, message)
    return assert(answer, message .. " was answered with " .. tostring(reply))
end

function Scene:account(job)
    return self.f.sim.service.accounts:open(Accounts.key(job or self.cafe))
end

-- Without a database every start of a server makes the same jobs again.
function Scene:hire(player, rank)
    self.f.sim.service.jobs:assign(Roster.figure(player), rank, player.characterName, {name = "Ada", account = "Ada"})
end

function Scene:work(player, on)
    local world = self.f.sim.world
    if (player.state.duty ~= nil) ~= on then assert(require("games.linden.duty").toggle(world, player, "duty:" .. self.cafe.id)) end
end

local by = {name = "Ada", account = "Ada"}

function Scene.new(store)
    local f = Fixture.new(store)
    local catalog = f.sim.world.jobs
    catalog.claimed = nil
    local self = setmetatable({f = f, cafe = catalog:create("Kaffeekontor", 0, by), bar = catalog:create("Nachtanker", 0, by)}, Scene)
    local Rights = require("games.linden.jobs.rights")
    self.boss = catalog:saveRank(self.cafe, nil, {title = "Chefin", pay = 0, grade = 1, rights = Rights.read(rights, 0)}, by)
    self.help = catalog:saveRank(self.cafe, nil, {title = "Aushilfe", pay = 3000, grade = 1, rights = Rights.read("duty", 0)}, by)
    self.ada, self.bea, self.cem, self.nora = f:join(1, "Ada"), f:join(2, "Bea"), f:join(3, "Cem"), f:join(4, "Nora")
    self.ada.admin = {}
    self:hire(self.bea, self.boss)
    self:hire(self.cem, self.help)
    return self
end

-- All money and all pieces that exist anywhere.
function Scene:money()
    local sum = 0
    for _, player in pairs(self.f.sim.players) do sum = sum + player.economy.bank + player.economy.cash end
    return sum + self:account().balance + self:account(self.bar).balance + self:city().balance
end

function Scene:city() return self.f.sim.service.accounts:open(City.key) end

-- What the books know of a source since the beginning.
function Scene:flow(source)
    local flow = self.f.sim.profiles.store:books().all[source] or {0, 0}
    return flow[1] - flow[2]
end

local s = Scene.new()
local f, cafe = s.f, s.cafe
local ada, bea, cem, nora = s.ada, s.bea, s.cem, s.nora
local firm = cafe.id .. " "

-- Only the server team opens a business and hands over shops. Until then the job has nothing of that.
s:refused(bea, "company " .. cafe.id, "private")
s:refused(bea, "firm " .. firm .. "1", "rights")
f.sim.service.directory.database = {failed = true} -- a crash now would leave an account without its job
s:refused(ada, "firm " .. firm .. "1", "offline")
f.sim.service.directory.database = nil
assert(not s:account().company)
s:done(ada, "firm " .. firm .. "1")
s:refused(ada, "firm " .. firm .. "1", "same")
s:refused(bea, "shop " .. firm .. "cafe 1", "rights")
s:done(ada, "shop " .. firm .. "cafe 1")
s:refused(ada, "shop " .. s.bar.id .. " cafe 1", "private")
s:done(ada, "firm " .. s.bar.id .. " 1")
s:refused(ada, "shop " .. s.bar.id .. " cafe 1", "occupied")
s:refused(ada, "shop " .. s.bar.id .. " gaengeviertel 1", "invalid")
assert(#Shops.list == 30 and #s:read(ada, "shops 0").rows == 30)
assert(f.inbox[bea.id].job.business and f.inbox[cem.id].job.business)
for _, good in pairs(Goods) do
    if type(good) == "table" and good.price and good.price > 0 then
        local pawn = math.floor(good.price * 0.4 / 5) * 5
        assert(pawn < Shops.wholesale(good.id) and Shops.wholesale(good.id) < good.price, good.id)
    end
end

-- One day: 200,00 in, 20 coffees and 10 croissants bought, two sales, a bill by card and one in cash, half a shift.
local before = s:money()
s:refused(bea, "order " .. firm .. "coffee 20", "funds")
s:done(bea, "deposit " .. firm .. "20000")
s:done(bea, "order " .. firm .. "coffee 20")
s:done(bea, "order " .. firm .. "pastry 10")
s:refused(bea, "order " .. firm .. "pistol 1", "invalid")
s:refused(bea, "order " .. firm .. "coffee -21", "stock")
s:done(bea, "order " .. firm .. "coffee -1")
local balance = 20000 - 19 * 190 - 10 * 130
assert(s:account().balance == balance and s:account().stock.coffee == 19 and s:account().stock.pastry == 10)

-- Nobody on duty, nobody sells, and the quick purchase is no way around that.
f:visit(nora, "cafe")
f:action(nora, "view", "ready")
assert(f.inbox[nora.id].tills.cafe.open == false)
f:action(nora, "cart cafe bank 315 010", "closed")
f:action(nora, "buy coffee bank", "closed")
s:work(cem, true)
f:action(nora, "view", "ready")
local till = f.inbox[nora.id].tills.cafe
assert(till.open and till.left.coffee == 8 and till.left.pastry == 8 and till.left.water == 0)
f:action(nora, "cart cafe bank 125 001", "soldout")
f:action(nora, "cart cafe bank 1365 230", "bought")
f:action(nora, "buy pastry cash", "bought")
-- The city gets its tenth of each sale in the same booking. Half a cent stays with the business.
assert(Tax.sales == 10 and s:city().balance == 136 + 21)
local entries, share = s:account().entries, s:city().entries
assert(entries[#entries - 1].cents == 210 and entries[#entries].cents == -21 and entries[#entries].purpose == "Abgabe an die Stadt: 10 %")
assert(share[#share].cents == 21 and share[#share].name == "Kaffeekontor" and share[#share].purpose == "Abgabe auf einen Verkauf")
balance = balance + 1365 + 210 - 136 - 21
assert(s:account().balance == balance and s:account().stock.coffee == 16 and s:account().stock.pastry == 7)
assert(Carried.count(nora.economy, "coffee") == 3 and Carried.count(nora.economy, "pastry") == 3)
f:action(nora, "view", "ready")
assert(f.inbox[nora.id].tills.cafe.left.pastry == 7)

-- No business makes money out of what the project leadership creates: nobody orders, returns or sells it, even if the code
-- gave it a price.
local own = Created.apply({index = Numbers.first, name = "Werbetasse", text = "", grams = 1, w = 1, h = 1, stack = true, sign = "can", color = "red"})
own.price = 1000
local sum, drawn, mug = s:money(), s:flow("wholesale"), Bags.article(own.id, 5)
bea.economy.worn.slots[Luggage.places.left], nora.economy.worn.slots[Luggage.places.left] = mug, Bags.copy(mug)
for _, count in ipairs({1, 100, -1, -5}) do s:refused(bea, ("order %s%s %d"):format(firm, own.id, count), "invalid") end
for _, row in ipairs(s:read(bea, "stock " .. cafe.id).rows) do assert(row[1] ~= own.id) end
f:action(nora, "buy " .. own.id .. " bank", "unavailable")
for _, shop in ipairs(Shops.list) do for _, good in ipairs(shop.stock) do assert(not Numbers.index(good), good) end end
assert(s:money() == sum and s:flow("wholesale") == drawn and s:account().balance == balance and not s:account().stock[own.id])
assert(Carried.count(bea.economy, own.id) == 5 and Carried.count(nora.economy, own.id) == 5)
bea.economy.worn.slots[Luggage.places.left], nora.economy.worn.slots[Luggage.places.left] = nil, nil
Created.forget()

-- Bills go to a phone number and stay open until they are paid or taken back.
s:refused(bea, ("bill %d 4500\t%s\tTorte"):format(cafe.id, "000000"), "number")
s:refused(cem, ("bill %d 4500\t%s\tTorte"):format(cafe.id, nora.number), "rights")
for _, purpose in ipairs({"Torte für Samstag", "Bohnen", "Irrtum"}) do
    s:done(bea, ("bill %d 4500\t%s\t%s"):format(cafe.id, nora.number, purpose))
end
local open = f.inbox[nora.id].invoices
assert(#open == 3 and open[1].purpose == "Torte für Samstag" and open[1].cents == 4500 and open[1].firm == "Kaffeekontor")
assert(#f.inbox[cem.id].invoices == 0)
s:done(bea, ("revoke %d %d"):format(cafe.id, open[3].id))
s:refused(bea, ("revoke %d %d"):format(cafe.id, open[3].id), "gone")
assert(#f.inbox[nora.id].invoices == 2)
f:action(nora, ("invoice %d %d bank"):format(cafe.id, open[3].id), "void")
f:action(bea, ("invoice %d %d bank"):format(cafe.id, open[1].id), "void")
f:action(nora, ("invoice %d %d bank"):format(cafe.id, open[1].id), "paid")
f:action(nora, ("invoice %d %d bank"):format(cafe.id, open[1].id), "void")
f:action(nora, ("invoice %d %d cash"):format(cafe.id, open[2].id), "paid")
assert(s:city().balance == 136 + 21 + 900)
balance = balance + 9000 - 900
assert(s:account().balance == balance and #s:account().bills == 0 and #f.inbox[nora.id].invoices == 0)

-- Cem has worked for some seconds already. Half an hour brings exactly the pay of the rank.
local bank = cem.economy.bank
assert(not s:account().wages.Cem)
f:advance(10)
assert(s:account().wages.Cem.name == cem.number)
f:advance(Money.interval - 10)
assert(cem.economy.bank == bank + Money.salary + 3000 and not s:account().wages.Cem)
balance = balance - 3000
assert(s:account().balance == balance and s:money() == before - 19 * 190 - 1300 + 4 * Money.salary)
assert(s:city().balance == 136 + 21 + 900, "Deposits and wages are free of it")
assert(s:flow("wholesale") == -19 * 190 - 1300 and s:flow("shops") == 0 and s:flow("unknown") == 0)

-- Every step is in the cash book with a number, a time and what it was for. Everybody else also only learns the number.
local book = s:read(bea, "book " .. firm .. "999999999")
assert(#book.rows == #s:account().entries and book.head[2] == "0")
local running = 0
for i = #book.rows, 1, -1 do
    local _, at, cents, sum, name, purpose = unpack(book.rows[i])
    running = running + tonumber(cents)
    assert(tonumber(sum) == running and math.abs(clock.unix() - tonumber(at)) < 600 and #name > 0 and #purpose > 0)
    assert(name == bea.number or name == cem.number or name == nora.number, name)
end
assert(running == balance and book.rows[1][5] == cem.number and book.rows[1][6] == "Lohn")

-- The last piece goes to the first one who asks, by either way of buying.
f:visit(ada, "cafe")
local left = s:account().stock.pastry
s:done(bea, "order " .. firm .. "pastry " .. 1 - left)
f:action(nora, "cart cafe bank 210 100", "bought")
f:action(ada, "cart cafe bank 210 100", "soldout")
f:action(ada, "buy pastry bank", "soldout")
assert(not s:account().stock.pastry and ada.economy.bank == Money.bank + Money.salary)

-- Somebody unconscious sells nothing. Machines and other shops never ask for a business.
s:done(bea, ("bill %d 300\t%s\tTrinkgeld"):format(cafe.id, nora.number))
local tip = ("invoice %d %d cash"):format(cafe.id, s:account().bills[1].id)
cem.economy.rest = 30
f:action(nora, "cart cafe bank 315 010", "closed")
f:action(nora, tip, "teller")
nora.x, nora.z = cem.x, cem.z
f:action(nora, tip, "teller")
cem.economy.rest = 0
f:action(nora, tip, "paid")
f:visit(nora, "restaurant")
f:action(nora, "cart restaurant bank 875 100", "bought")

-- A pharmacy and its hatch are one shop, and the bank in a shop works without its staff.
s:done(ada, "shop " .. firm .. "tansy 1")
s:done(ada, "shop " .. firm .. "shop 1")
local companies = f.sim.service.companies
assert(companies:at("tansynight") == cafe and companies:at("tansy") == cafe and not companies:at("lindwurmnight"))
s:work(cem, false)
f:visit(nora, "shop")
f:action(nora, "withdraw 100", "paid")
f:action(nora, "cart shop bank 125 10000", "closed")

-- Somebody who walks away learns no more about the counter. Back there it is up to date, also without the business.
local function heard() -- how often the customer heard about a counter
    local count = 0
    for _, sent in ipairs(f.sent) do if sent[1] == nora.id and sent[2]:find("^econ till") then count = count + 1 end end
    return count
end
f:visit(nora, "restaurant")
local messages = heard()
Till.update(f.sim.service)
s:work(cem, true)
Till.update(f.sim.service)
s:work(cem, false)
assert(heard() == messages and f.inbox[nora.id].tills.shop.open == false)
s:done(ada, "shop " .. firm .. "shop 0")
f:visit(nora, "shop")
f:action(nora, "view", "ready")
f:action(nora, "cart shop bank 125 10000", "bought")
assert(not f.inbox[nora.id].tills.shop)

-- A basket with one of everything has a receipt that is too long for the cash book. It is cut and still counts.
local cart, count = {}, 0
assert(not companies:book(cafe, function(account)
    for _, good in ipairs(Places.tansy.stock) do account.stock[good], cart[good], count = (account.stock[good] or 0) + 1, 1, count + 1 end
end))
s:work(cem, true)
local till = Till.at(f.sim.service, nora, "tansy")
till:note(cart, 0)
assert(count > 8 and not till:refuse(cart) and till:sell(nora, Economy.copy(nora.economy)))
assert(s:account().entries[#s:account().entries].purpose:find("^Verkauf: .+%.%.%.$"))
s:work(cem, false)

-- Each right stands for itself. Taking one away works at once, also for somebody who just looked at the page.
local asks = {ledger = {"company " .. cafe.id, "book " .. firm .. "999999999"}, stock = {"stock " .. cafe.id, "order " .. firm .. "coffee 1"},
              deposit = {"deposit " .. firm .. "100"}, withdraw = {"withdraw " .. firm .. "100"},
              bill = {"bills " .. firm .. "999999999", ("bill %d 100\t%s\tTest"):format(cafe.id, nora.number), "revoke " .. firm .. "1"},
              transfer = {("transfer %d 100\t%s\tTest"):format(cafe.id, nora.number), ("reward %d 100\t%s\tTest"):format(cafe.id, cem.number)}}
for right, messages in pairs(asks) do
    local without = rights:gsub("," .. right, "")
    s:done(ada, ("rank %d %d %d\tChefin\t0\t1\t%s"):format(cafe.id, cafe.revision, s.boss.id, without))
    assert(not f.inbox[bea.id].job.rights[right] and next(f.inbox[bea.id].jobs.answers) == nil)
    for _, message in ipairs(messages) do
        s:refused(bea, message, "rights")
        s:refused(nora, message, "rights")
    end
    for other, allowed in pairs(asks) do
        if other ~= right and allowed[1]:find("^%l+ %d+$") or other == "bill" and right ~= "bill" then s:read(bea, allowed[1]) end
    end
end
s:done(ada, ("rank %d %d %d\tChefin\t0\t1\t%s"):format(cafe.id, cafe.revision, s.boss.id, rights))
for _, message in ipairs({"company " .. cafe.id, "stock " .. cafe.id, "bills " .. firm .. "999999999"}) do s:read(ada, message) end
s:refused(ada, "withdraw " .. firm .. "100", "rights")

-- Who may only transfer pays others. The own figure needs the right to pay out, by every way.
s:done(ada, ("rank %d %d %d\tChefin\t0\t1\tduty,transfer"):format(cafe.id, cafe.revision, s.boss.id))
bank = bea.economy.bank
s:refused(bea, ("transfer %d 100\t%s\tFür mich"):format(cafe.id, bea.number), "rights")
s:refused(bea, ("reward %d 100\t%s\tFür mich"):format(cafe.id, bea.number), "rights")
s:done(bea, ("transfer %d 100\t%s\tFür Nora"):format(cafe.id, nora.number))
s:done(bea, ("reward %d 100\t%s\tFür Cem"):format(cafe.id, cem.number))
assert(bea.economy.bank == bank and not s:account().wages.Bea)
s:done(ada, ("rank %d %d %d\tChefin\t0\t1\t%s"):format(cafe.id, cafe.revision, s.boss.id, rights))
s:done(bea, ("transfer %d 100\t%s\tFür mich"):format(cafe.id, bea.number))
assert(bea.economy.bank == bank + 100)

-- Two businesses change at once. A tablet that shows either of them asks again once.
ada.device = 2
f.sim.service.jobs.fresh = 0
f.sim.service.jobs:update()
f.sim.tick = f.sim.tick + 1000
assert(not companies:transfer(cafe, function() end, s.bar, function() end))
local first = #f.sent
f.sim.service.jobs:update()
local stale = 0
for i = first + 1, #f.sent do if f.sent[i][1] == ada.id and f.sent[i][2] == "jobs stale" then stale = stale + 1 end end
assert(stale == 1, "A tablet heard of two changes " .. stale .. " times")
ada.device = nil

-- Transfers to a phone and to another business.
local sum, city = s:money(), s:city().balance
bank = nora.economy.bank
s:done(bea, ("transfer %d 1000\t%s\tBlumen"):format(cafe.id, nora.number))
s:done(bea, ("transfer %d 2000\tnachtanker\tEis"):format(cafe.id))
s:refused(bea, ("transfer %d 2000\tKaffeekontor\tEis"):format(cafe.id), "invalid")
s:refused(bea, ("transfer %d 2000\tNiemand\tEis"):format(cafe.id), "target")
s:refused(bea, ("transfer %d 9000000\t%s\tEis"):format(cafe.id, nora.number), "funds")
s:refused(bea, ("transfer %d 2000\t%s\t "):format(cafe.id, nora.number), "invalid")
s:refused(bea, "withdraw " .. firm .. "99999998", "limit")
s:refused(bea, "deposit " .. firm .. "99999999", "purse")
assert(nora.economy.bank == bank + 1000 and s:account(s.bar).balance == 2000 and s:money() == sum and s:city().balance == city)
assert(s:account(s.bar).entries[1].purpose == "Von Kaffeekontor: Eis" and f.inbox[nora.id].ledger[1].text == "Kaffeekontor")

-- A wage beyond the money of the business stays open, and both sides see the same sum.
s:done(bea, "withdraw " .. firm .. s:account().balance - 1500)
assert(f.inbox[bea.id].ledger[1].text == "Kaffeekontor", "The statement names the business")
bank = cem.economy.bank
s:done(bea, ("reward %d 4000\t%s\tAuslieferung"):format(cafe.id, cem.number))
assert(cem.economy.bank == bank + 1500 and s:account().balance == 0)
assert(s:read(cem, "wage " .. cafe.id).head[2] == "2500")
local page = s:read(bea, "company " .. cafe.id)
assert(page.head[2] == "0" and page.head[3] == "2500" and page.rows[1][1] == "2500" and page.rows[1][2] == cem.number)
s:refused(bea, ("reward %d 4000\t%s\tAuslieferung"):format(cafe.id, nora.number), "member")
s:refused(ada, "drop " .. firm .. cafe.revision, "company")

-- A promise that nobody can ever pay would keep the business open forever. The server team strikes it.
s:done(bea, ("reward %d 99999999\t%s\tVertippt"):format(cafe.id, bea.number))
s:refused(bea, "waive " .. firm .. "Bea 1", "rights")
s:refused(ada, "waive " .. firm .. "Nora 1", "changed")
assert(page.rows[1][3] == "", "Only the server team sees accounts")
for _, row in ipairs(s:read(ada, "company " .. cafe.id).rows) do
    if row[2] == bea.number then
        -- What Bea earns after the page was sent stays open.
        f.sim.service.accounts:earn(Accounts.key(cafe), "Bea", bea.number, 50 * Money.interval)
        s:done(ada, ("waive %d %s %s"):format(cafe.id, row[3], row[1]))
    end
end
local struck = s:account().entries[#s:account().entries]
assert(struck.purpose == "Offener Lohn für " .. bea.number .. " gestrichen: 999999,99 EUR" and struck.name == ada.number)
assert(Record.due(s:account(), "Bea") == 50 and s:account().wages.Cem)
s:refused(ada, "waive " .. firm .. "Bea 51", "changed")
s:done(ada, "waive " .. firm .. "Bea 50")
assert(not s:account().wages.Bea)

-- Long lists come in pages. Nothing is missing, not even when long lines fill a message before the page is full. Of 157
-- entries 40 are left for the fourth page, and only 39 fit.
local purpose = ("ä"):rep(Record.text)
assert(not companies:book(s.bar, function(account)
    account.entries = {}
    while #account.entries < 157 do
        Record.post(account, 0, {figure = "Gast:0", name = "Nachtanker"}, purpose)
        table.insert(account.bills, {id = Record.last(account), cents = 1, figure = "Gast:0", name = "123456", by = "654321",
                                     purpose = purpose})
    end
end))
for _, list in ipairs({"bills", "entries"}) do
    local asked, before, seen = list == "bills" and "bills" or "book", 999999999, 0
    repeat
        local answer = s:read(ada, ("%s %d %d"):format(asked, s.bar.id, before))
        for _, row in ipairs(answer.rows) do
            assert(tonumber(row[1]) == s:account(s.bar)[list][#s:account(s.bar)[list] - seen].id)
            before, seen = tonumber(row[1]), seen + 1
        end
    until answer.head[2] == "0"
    assert(seen == #s:account(s.bar)[list] and seen > 150)
end
s:hire(bea, f.sim.world.jobs:saveRank(s.bar, nil, {title = "Wirtin", pay = 0, grade = 1,
    rights = require("games.linden.jobs.rights").read("bill", 0)}, by))
local oldest = s:account(s.bar).bills[1].id
s:done(bea, ("revoke %d %d"):format(s.bar.id, oldest))
assert(s:account(s.bar).bills[1].id > oldest)

-- The end: first the goods, then the bills, then the money. What the people still get moves to the city.
s:done(bea, ("bill %d 700\t%s\tRest"):format(cafe.id, nora.number))
s:refused(ada, "firm " .. firm .. "0", "goods")
s:done(bea, "order " .. firm .. "coffee -" .. s:account().stock.coffee)
s:refused(ada, "firm " .. firm .. "0", "billed")
s:done(bea, ("revoke %d %d"):format(cafe.id, s:account().bills[1].id))
s:refused(ada, "firm " .. firm .. "0", "unsettled")
s:done(bea, "withdraw " .. firm .. s:account().balance - 2500)
f.store.failed = true
s:refused(ada, "firm " .. firm .. "0", "error")
f.store.failed = nil
local sum, city = s:money(), s:city().balance
s:done(ada, "firm " .. firm .. "0")
local taken = s:city().entries[#s:city().entries]
assert(taken.cents == 2500 and taken.purpose == "Offene Löhne von Kaffeekontor" and s:city().balance == city + 2500)
assert(not s:account().company and s:account().balance == 0 and #s:account().entries == 0 and not next(s:account().shops))
assert(not f.inbox[bea.id].job.business)
s:refused(bea, "company " .. cafe.id, "private")
bank = cem.economy.bank
f:advance(Money.interval)
assert(cem.economy.bank == bank + Money.salary + 2500 and Payroll.due(f.sim.service.accounts, cem) == 0)
assert(s:city().balance == city, "The city pays what it took over")
assert(s:money() == sum + 4 * Money.salary and s:flow("minimum") == 0, "Closing makes and loses no money")
assert(s:flow("unknown") == 0, "Money without a source")
for _, sent in ipairs(f.sent) do
    for _, player in ipairs(sent[2]:find("^jobs answer [cbw]") and {ada, bea, cem, nora} or {}) do
        assert(not sent[2]:find(player.characterName, 1, true), "The name of a person: " .. sent[2])
    end
end
s:done(ada, "drop " .. firm .. cafe.revision)
assert(not f.sim.world.jobs.list[cafe.id])

-- A new job never gets the account of an old one, for example after the database got lost.
local other = Fixture.new(f.store)
assert(other.sim.world.jobs:create("Neu", 0, by).id == 4 and other.sim.world.jobs:create("Neuer", 0, by).id == 6)

-- While an account cannot be read nobody knows what the job owns. It is not dissolved, its number is not free, and no shop
-- changes hands.
f.store:write("$6", "broken")
f.store:write("$7", "broken")
other = Fixture.new(f.store)
local lost = other.sim.world.jobs
assert(lost:create("Neu", 0, by).id == 4)
lost.list[6] = {id = 6, name = "Verloren", base = 0, revision = 0, ranks = {}}
local chief = other:join(1, "Ada")
chief.admin = {}
for message, reason in pairs({["drop 6 0"] = "error", ["shop 4 cafe 1"] = "private", ["create 0 Neuer"] = "error"}) do
    other:send(chief, "jobs " .. message)
    assert(other.inbox[1].jobs.reply.reason == reasons[reason], message)
end
other:send(chief, "jobs firm 4 1")
other:send(chief, "jobs shop 4 cafe 1")
assert(other.inbox[1].jobs.reply.reason == reasons.error and lost.list[6] and f.store:read("$6") == "broken")

-- A full disk can keep every account closed. Then nobody creates a job, and the server goes on.
local read = f.store.read
function f.store:read(name) if name:sub(1, 1) ~= "$" then return read(self, name) end return nil, "cannot open profile" end
lost.list[7] = {id = 7, name = "Noch einer", base = 0, revision = 0, ranks = {}}
other:send(chief, "jobs create 0 Neuer")
assert(other.inbox[1].jobs.reply.reason == reasons.error and not lost.list[8])
f.store.read = read
lost.list[7] = nil

-- Too many requests keep what is on screen.
local jobs = other.inbox[1].jobs
jobs.answers.list = {rows = {}}
other.inbox[1]:receive("jobs refused wait")
assert(jobs.answers.list and jobs.reply.reason == reasons.wait)
other.inbox[1]:receive("jobs refused changed")
assert(not jobs.answers.list)

-- A cash book full of long entries makes room instead of stopping the next booking.
local full = Record.new()
for i = 1, Record.entries do
    full.entries[i] = {id = i, time = 1, cents = 0, balance = 0, figure = "Ada:0", name = "Ada", purpose = ("ä"):rep(Record.text)}
end
assert(not Record.encode(full) and Record.decode(Record.fit(full)))
assert(#full.entries > 500 and Record.last(full) == Record.entries)

-- Pieces, bills and cents are whole.
for line, good in pairs({["stock\tcoffee\t2"] = true, ["stock\tcoffee\t1.5"] = false, ["bill\t1\t500\tNora:0\t1\t2\tTorte"] = true,
                         ["bill\t1\t0.5\tNora:0\t1\t2\tTorte"] = false, ["bill\t1.5\t500\tNora:0\t1\t2\tTorte"] = false}) do
    assert((Record.decode("account1 1 0\ncompany\n" .. line .. "\n") ~= nil) == good, line)
end

-- With a failing disk a customer, the store and the account stay as they were.
s = Scene.new()
f, cafe, bea, cem, nora = s.f, s.cafe, s.bea, s.cem, s.nora
s:done(s.ada, "firm " .. cafe.id .. " 1")
s:done(s.ada, "shop " .. cafe.id .. " cafe 1")
s:done(bea, "deposit " .. cafe.id .. " 10000")
s:done(bea, "order " .. cafe.id .. " coffee 5")
s:done(bea, ("bill %d 500\t%s\tTorte"):format(cafe.id, nora.number))
s:work(cem, true)
f:visit(nora, "cafe")
local function state() return Record.encode(s:account()) .. nora.economy.bank .. " " .. bea.economy.bank .. " " .. cem.economy.bank end
local same = state()
f.store.failed = true
f:action(nora, "cart cafe bank 315 010", "error")
f:action(nora, ("invoice %d %d bank"):format(cafe.id, s:account().bills[1].id), "error")
for _, message in ipairs({"deposit %d 100", "withdraw %d 100", "order %d coffee 1", "transfer %d 100\t" .. nora.number .. "\tTest",
                          "reward %d 100\t" .. cem.number .. "\tTest"}) do s:refused(bea, message:format(cafe.id), "error") end
assert(state() == same and Carried.count(nora.economy, "coffee") == 0)
f.store.failed = nil

-- Without the rate the city gets nothing and hears nothing. It can take half at most, and nobody sells past a broken till.
local paid, lines = s:account().balance, #s:city().entries
Tax.sales = 0
f:action(nora, "cart cafe bank 315 010", "bought")
assert(s:account().balance == paid + 315 and #s:city().entries == lines and not f.sim.service.accounts.list["$city"].company)
Tax.sales = 50
f:action(nora, "cart cafe bank 315 010", "bought")
assert(s:account().balance == paid + 2 * 315 - 157 and s:city().balance == 157)
Tax.sales = 10

-- Cut off a server at every step that reaches the disk. A new one finds the deal done or never begun, and never half of it.
local folder = os.tmpname()
os.remove(folder)
local deals = {}

function deals.sale(run) run.f:action(run.nora, "cart cafe bank 630 020", "bought") end
function deals.bill(run) run.f:action(run.nora, ("invoice %d %d bank"):format(run.cafe.id, run:account().bills[1].id), "paid") end
function deals.deposit(run) run:done(run.bea, "deposit " .. run.cafe.id .. " 700") end
function deals.transfer(run) run:done(run.bea, ("transfer %d 900\tNachtanker\tEis"):format(run.cafe.id)) end
function deals.wage(run) run:done(run.bea, ("reward %d 800\t%s\tFahrt"):format(run.cafe.id, run.cem.number)) end

-- Everything of value with its place, as one text. Without a database a phone gets a new number with every start.
local function wealth(run)
    local text = Record.encode(run:account()):gsub("account1 %d+", ""):gsub("entry.-\n", ""):gsub("\t%d%d%d%d%d%d%f[%D]", "\tnumber")
    local parts = {text, run:account(run.bar).balance, run:city().balance}
    for _, player in ipairs({run.bea, run.cem, run.nora}) do
        parts[#parts + 1] = player.economy.bank .. "/" .. Carried.count(player.economy, "coffee")
    end
    return table.concat(parts, " ")
end

local function cut(name, deal, stop)
    local path = ("%s-%s-%d"):format(folder, name, stop)
    assert(os.ensureDirectory(path))
    local run = Scene.new(Profiles.new(path))
    run:done(run.ada, "firm " .. run.cafe.id .. " 1")
    run:done(run.ada, "firm " .. run.bar.id .. " 1")
    run:done(run.ada, "shop " .. run.cafe.id .. " cafe 1")
    run:done(run.bea, "deposit " .. run.cafe.id .. " 10000")
    run:done(run.bea, "order " .. run.cafe.id .. " coffee 2")
    run:done(run.bea, ("bill %d 500\t%s\tTorte"):format(run.cafe.id, run.nora.number))
    run:work(run.cem, true)
    run.f:visit(run.nora, "cafe")
    assert(run.f.sim:flush())
    local old, left = wealth(run), stop
    local key = os.replace and "replace" or "rename"
    local remove, rename = os.remove, os[key]
    local function counted(action)
        return function(...)
            left = left - 1
            assert(left > 0, "crash")
            return action(...)
        end
    end
    os[key], os.remove = counted(rename), counted(remove)
    local survived = pcall(deal, run)
    os[key], os.remove = rename, remove
    if survived then return old, wealth(run), wealth(run), true end
    return old, wealth(Scene.new(Profiles.new(path)))
end

for name, deal in pairs(deals) do
    local old, new = cut(name, deal, 999)
    assert(old ~= new, name)
    local seen, stop, over = {}, 0, false
    while not over do
        stop = stop + 1
        local _, state, _, survived = cut(name, deal, stop)
        over = survived
        assert(state == old or state == new or name == "wage", name .. " was cut in half at step " .. stop .. "\n" .. state)
        seen[state] = true
        -- A promised wage is one booking and its payment another. In between it is only open.
        if name == "wage" and state ~= old and state ~= new then assert(state:find("wage\tCem\t1440000", 1, true), state) end
    end
    assert(seen[old] and seen[new] and stop > 2, name)
end
print("PASS business | a day to the cent and the piece, last piece, rights, bills, wages, closing, failing disk and crash at every step")
