-- What a death leaves of a business: nobody gets the open wage, the dead belong to nobody, bills to them can still be taken
-- back, and the business goes on without its boss.
local Accounts = require("games.linden.accounts")
local Characters = require("games.linden.character.service")
local Holdings = require("tests.holdings")
local Lineage = require("games.linden.character.lineage")
local Money = require("games.linden.economy.money")
local Rights = require("games.linden.jobs.rights")
local Scene = require("tests.fate.scene")
local reasons = require("games.linden.jobs.inbox").reasons
local by = {name = "Ada", account = "Ada"}
local s = Scene.new()
local f, sim = s.f, s.sim
local service, catalog = sim.service, sim.world.jobs
local accounts, emil, nora, ada = service.accounts, s.patient, s.helper, s.boss
ada.admin = {}

local function ask(player, message, reason)
    local jobs = f.inbox[player.id].jobs
    jobs.reply = nil
    f:send(player, "jobs " .. message)
    assert(jobs.reply, message)
    assert(jobs.reply.reason == (reason and assert(reasons[reason])), message .. ": " .. tostring(jobs.reply.reason))
end

local function found(name)
    local job = catalog:create(name, 0, by)
    ask(ada, ("firm %d 1"):format(job.id))
    return job
end

local function account(job) return accounts:open(Accounts.key(job)) end

local function file(job) return f.store:read(Accounts.key(job)) end

-- Emil runs a café with Nora and once worked in a bar. Both businesses still owe him something, and he has not paid a bill.
local cafe, bar = found("Kaffeekontor"), found("Nachtanker")
local boss = catalog:saveRank(cafe, nil, {title = "Chef", pay = 0, grade = 1,
    rights = Rights.read("duty,lead,ledger,deposit,withdraw,transfer,stock,bill", 0)}, by)
local help = catalog:saveRank(cafe, nil, {title = "Aushilfe", pay = 0, grade = 1, rights = Rights.read("duty,bill,transfer", 0)}, by)
nora.state.duty = nil
service.jobs:assign("Emil:0", boss, emil.characterName, by)
service.jobs:assign("Nora:0", help, nora.characterName, by)
ask(ada, ("shop %d cafe 1"):format(cafe.id))
ask(emil, ("deposit %d 5000"):format(cafe.id))
ask(emil, ("order %d pastry 10"):format(cafe.id))
ask(nora, ("bill %d 1200\t%s\tZwei Torten"):format(cafe.id, emil.number))
local bill = account(cafe).bills[1]
for _, job in ipairs({cafe, bar}) do
    accounts:earn(Accounts.key(job), "Emil", emil.number, 700 * Money.interval)
    accounts:earn(Accounts.key(job), "Nora", nora.number, 300 * Money.interval)
end
assert(accounts:flush() and #f.inbox[emil.id].invoices == 1)

-- The disk of the bar fails at the moment of the death. The next save makes up for it.
local balance, write = account(cafe).balance, f.store.write
function f.store:write(name, data) return name ~= Accounts.key(bar) and write(self, name, data) end
s:shoot(emil)
s:consent(emil)
assert(emil.dead and not account(bar).wages.Emil and file(bar):find("wage\tEmil", 1, true))
f.store.write = write
assert(accounts:flush())
for _, job in ipairs({cafe, bar}) do
    local entries = account(job).entries
    assert(not account(job).wages.Emil and account(job).wages.Nora.sum == 300 * Money.interval)
    assert(not file(job):find("wage\tEmil", 1, true) and file(job):find("wage\tNora", 1, true))
    assert(entries[#entries].purpose == "Offener Lohn für " .. emil.number .. " verfallen: 7,00 EUR" and entries[#entries].name == "Tod der Figur")
end
assert(account(cafe).balance == balance, "The money stays with the business")

-- The dead belong to nobody, and nobody hires, pays or charges them any more.
assert(#sim.world.roster:ranks("Emil:0") == 0 and not next(sim.world.roster:members(bar)) and not emil.rank)
ask(ada, ("set %s 0 %d"):format(emil.number, boss.id), "invalid")
ask(nora, ("transfer %d 100\t%s\tBlumen"):format(cafe.id, emil.number), "away")
ask(nora, ("bill %d 100\t%s\tNoch eine"):format(cafe.id, emil.number), "away")
ask(nora, ("reward %d 100\t%s\tSchicht"):format(cafe.id, emil.number), "member")
assert(#account(cafe).bills == 1 and account(cafe).balance == balance)

-- The café sells without its boss, and the server team names the next one.
assert(require("games.linden.duty").toggle(sim.world, nora, "duty:" .. cafe.id))
assert(service.companies:at("cafe") == cafe and service.companies:seller(cafe, ada) == nora)
ask(nora, ("withdraw %d 100"):format(cafe.id), "rights")
ask(ada, ("set %s %d %d"):format(nora.number, help.id, boss.id))
ask(nora, ("withdraw %d 100"):format(cafe.id))

-- The next figure inherits neither the rank nor the bill nor the wage.
sim.tick = sim.tick + 10
assert(Characters.request(sim, emil, "depart") == "departed")
sim.tick = sim.tick + 10
emil = sim.players[2]
assert(Characters.request(sim, emil, "start 41 " .. Holdings.basic(emil.state.look) .. " Mika Ost") == "saved")
emil = sim.players[2]
assert(Lineage.figure(emil) == "Emil:1" and not emil.rank and #f.inbox[2].invoices == 0)
local bank = emil.economy.bank
f:advance(Money.interval)
assert(emil.economy.bank == bank + Money.salary and account(bar).wages.Emil == nil)
f:action(emil, ("invoice %d %d bank"):format(cafe.id, bill.id), "void")

-- The bill of the dead does not hold up the business: it is taken back, and then the business can close.
ask(ada, ("firm %d 0"):format(cafe.id), "goods")
ask(nora, ("order %d pastry -10"):format(cafe.id))
ask(ada, ("firm %d 0"):format(cafe.id), "billed")
ask(nora, ("revoke %d %d"):format(cafe.id, bill.id))
if account(cafe).balance > 0 then ask(nora, ("withdraw %d %d"):format(cafe.id, account(cafe).balance)) end
ask(ada, ("firm %d 0"):format(cafe.id))
