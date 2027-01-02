-- Businesses of players: account, store, bills and wages are exact to the cent and the piece, the rights of a rank decide
-- who may do what, and neither a failing disk nor a crash loses or doubles anything.
local Fixture = require("tests.economy.fixture")
local Accounts = require("games.linden.accounts")
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Payroll = require("games.linden.jobs.payroll")
local Places = require("games.linden.economy.places")
local Profiles = require("engine.profiles")
local Record = require("games.linden.accounts.record")
local Roster = require("games.linden.jobs.roster")
local Shops = require("games.linden.business.shops")
local Till = require("games.linden.business.till")
local Economy = require("games.linden.economy.record")
local Carried = require("games.linden.economy.carried")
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
    return sum + self:account().balance + self:account(self.bar).balance
end

local s = Scene.new()
local f, cafe = s.f, s.cafe
local ada, bea, cem, nora = s.ada, s.bea, s.cem, s.nora
local firm = cafe.id .. " "

-- Only the server team opens a business and hands over shops. Until then the job has nothing of that.
s:refused(bea, "company " .. cafe.id, "private")
s:refused(bea, "firm " .. firm .. "1", "rights")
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
balance = balance + 1365 + 210
assert(s:account().balance == balance and s:account().stock.coffee == 16 and s:account().stock.pastry == 7)
assert(Carried.count(nora.economy, "coffee") == 3 and Carried.count(nora.economy, "pastry") == 3)
f:action(nora, "view", "ready")
assert(f.inbox[nora.id].tills.cafe.left.pastry == 7)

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
balance = balance + 9000
assert(s:account().balance == balance and #s:account().bills == 0 and #f.inbox[nora.id].invoices == 0)

-- Cem has worked for some seconds already. Half an hour brings exactly the pay of the rank.
local bank = cem.economy.bank
assert(not s:account().wages.Cem)
f:advance(Money.interval)
assert(cem.economy.bank == bank + Money.salary + 3000 and not s:account().wages.Cem)
balance = balance - 3000
assert(s:account().balance == balance and s:money() == before - 19 * 190 - 1300 + 4 * Money.salary)

-- Every step is in the cash book with a name, a time and what it was for. Strangers appear with their number only.
local book = s:read(bea, "book " .. firm .. "999999999")
assert(#book.rows == #s:account().entries and book.head[2] == "0")
local running = 0
for i = #book.rows, 1, -1 do
    local _, at, cents, sum, name, purpose = unpack(book.rows[i])
    running = running + tonumber(cents)
    assert(tonumber(sum) == running and math.abs(clock.unix() - tonumber(at)) < 600 and #name > 0 and #purpose > 0)
    assert(name == bea.characterName or name == cem.characterName or name == nora.number, name)
end
assert(running == balance and book.rows[1][6] == "Lohn für " .. cem.characterName)
for _, sent in ipairs(f.sent) do
    if sent[1] == bea.id then assert(not sent[2]:find(nora.characterName, 1, true), "The name of a customer: " .. sent[2]) end
end

-- The last piece goes to the first one who asks, by either way of buying.
f:visit(ada, "cafe")
local left = s:account().stock.pastry
s:done(bea, "order " .. firm .. "pastry " .. 1 - left)
f:action(nora, "cart cafe bank 210 100", "bought")
f:action(ada, "cart cafe bank 210 100", "soldout")
f:action(ada, "buy pastry bank", "soldout")
assert(not s:account().stock.pastry and ada.economy.bank == Money.bank + Money.salary)

-- Somebody unconscious sells nothing. Machines and other shops never ask for a business.
cem.economy.rest = 30
f:action(nora, "cart cafe bank 315 010", "closed")
cem.economy.rest = 0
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
              bill = {"bills " .. cafe.id, ("bill %d 100\t%s\tTest"):format(cafe.id, nora.number), "revoke " .. firm .. "1"},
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
        if other ~= right and allowed[1]:find("^%l+ %d+$") then s:read(bea, allowed[1]) end
    end
end
s:done(ada, ("rank %d %d %d\tChefin\t0\t1\t%s"):format(cafe.id, cafe.revision, s.boss.id, rights))
for _, message in ipairs({"company " .. cafe.id, "stock " .. cafe.id, "bills " .. cafe.id}) do s:read(ada, message) end
s:refused(ada, "withdraw " .. firm .. "100", "rights")

-- Transfers to a phone and to another business.
local sum = s:money()
bank = nora.economy.bank
s:done(bea, ("transfer %d 1000\t%s\tBlumen"):format(cafe.id, nora.number))
s:done(bea, ("transfer %d 2000\tnachtanker\tEis"):format(cafe.id))
s:refused(bea, ("transfer %d 2000\tKaffeekontor\tEis"):format(cafe.id), "invalid")
s:refused(bea, ("transfer %d 2000\tNiemand\tEis"):format(cafe.id), "target")
s:refused(bea, ("transfer %d 9000000\t%s\tEis"):format(cafe.id, nora.number), "funds")
s:refused(bea, ("transfer %d 2000\t%s\t "):format(cafe.id, nora.number), "invalid")
s:refused(bea, "withdraw " .. firm .. "99999998", "limit")
s:refused(bea, "deposit " .. firm .. "99999999", "purse")
assert(nora.economy.bank == bank + 1000 and s:account(s.bar).balance == 2000 and s:money() == sum)
assert(s:account(s.bar).entries[1].purpose == "Von Kaffeekontor: Eis" and f.inbox[nora.id].ledger[1].text == "Kaffeekontor")

-- A wage beyond the money of the business stays open, and both sides see the same sum.
s:done(bea, "withdraw " .. firm .. s:account().balance - 1500)
assert(f.inbox[bea.id].ledger[1].text == "Kaffeekontor", "The statement names the business")
bank = cem.economy.bank
s:done(bea, ("reward %d 4000\t%s\tAuslieferung"):format(cafe.id, cem.number))
assert(cem.economy.bank == bank + 1500 and s:account().balance == 0)
assert(s:read(cem, "wage " .. cafe.id).head[2] == "2500")
local page = s:read(bea, "company " .. cafe.id)
assert(page.head[2] == "0" and page.head[3] == "2500" and page.rows[1][1] == "2500" and page.rows[1][2] == cem.characterName)
s:refused(bea, ("reward %d 4000\t%s\tAuslieferung"):format(cafe.id, nora.number), "member")
s:refused(ada, "drop " .. firm .. cafe.revision, "company")

-- A promise that nobody can ever pay would keep the business open forever. The server team strikes it.
s:done(bea, ("reward %d 99999999\t%s\tVertippt"):format(cafe.id, bea.number))
s:refused(bea, "waive " .. firm .. "Bea", "rights")
s:refused(ada, "waive " .. firm .. "Nora", "changed")
assert(page.rows[1][3] == "", "Only the server team sees accounts")
for _, row in ipairs(s:read(ada, "company " .. cafe.id).rows) do
    if row[2] == bea.characterName then s:done(ada, "waive " .. firm .. row[3]) end
end
assert(not s:account().wages.Bea and s:account().wages.Cem and s:account().entries[#s:account().entries].purpose:find("999999,99", 1, true))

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
s:done(ada, "firm " .. firm .. "0")
assert(not s:account().company and s:account().balance == 0 and #s:account().entries == 0 and not next(s:account().shops))
assert(not f.inbox[bea.id].job.business)
s:refused(bea, "company " .. cafe.id, "private")
bank = cem.economy.bank
f:advance(Money.interval)
assert(cem.economy.bank == bank + Money.salary + 2500 and Payroll.due(f.sim.service.accounts, cem) == 0)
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
    local text = Record.encode(run:account()):gsub("account1 %d+", ""):gsub("entry.-\n", ""):gsub("\t%d%d%d%d%d%d\t", "\tnumber\t")
    local parts = {text, run:account(run.bar).balance}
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
