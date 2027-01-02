local Accounts = require("games.linden.accounts")
local Holdings = require("tests.holdings")
local Money = require("games.linden.economy.money")
local Payroll = require("games.linden.jobs.payroll")
local Rights = require("games.linden.jobs.rights")
local Scene = require("tests.cast.scene")
-- What a business owes one figure and wants from it stays with that figure. Neither another one of the same account nor a
-- guest role gets its wages or its bills, and no business can send a bill to a role.
local s = Scene.new()
local service, catalog = s.sim.service, s.sim.world.jobs
local accounts, by = service.accounts, {name = "Ida", account = "Ida"}
local second = s:create("Mila Sand", 41)
assert(s:figure("play 1") == nil)
local first = s:player(1)
local number = first.number
s:player(3).admin = {}

local function jobs(id, message, refusal)
    s:ask(id, "jobs " .. message)
    assert(#s:heard(id, refusal and "^jobs refused " .. refusal or "^jobs done") == 1, message)
end

-- The first figure worked in a café, which owes it a wage and has written it a bill. So does the city.
local cafe = catalog:create("Kaffeekontor", 0, by)
local help = catalog:saveRank(cafe, nil, {title = "Aushilfe", pay = 0, grade = 1, rights = Rights.read("duty,ledger,bill,deposit,transfer", 0)}, by)
local key = Accounts.key(cafe)
jobs(3, ("firm %d 1"):format(cafe.id))
service.jobs:assign("Test:0", help, "Test West", by)
service.jobs:assign("Ben:0", help, "Ben West", by)
jobs(2, ("deposit %d 50000"):format(cafe.id))
jobs(2, ("bill %d 1200\t%s\tZwei Torten"):format(cafe.id, number))
local bill = accounts:open(key).bills[1]
for _, payer in ipairs({key, Payroll.city}) do accounts:earn(payer, "Test", number, 700 * Money.interval) end
assert(#s:inbox(1).invoices == 1)
s:ask(1, "jobs company " .. cafe.id)
assert(#s:heard(1, "^jobs answer company") == 1)

-- Whoever may not pay out cannot pay the own second figure either, but everybody else.
service.jobs:assign(second.name .. ":0", help, "Mila Sand", by)
jobs(1, ("reward %d 100\t%s\tSchicht"):format(cafe.id, second.number), "rights")
jobs(1, ("reward %d 100\t%s\tSchicht"):format(cafe.id, s:player(2).number))
service.jobs:dismiss(second.name .. ":0", cafe, "Mila Sand", by)

local function owed() return accounts:open(key).wages.Test.sum + accounts:open(Payroll.city).wages.Test.sum end

-- Live through a pay day and try to pay the bill. Returns what the bank account gained.
local function payday(status)
    local player = s:player(1)
    local bank = player.economy.bank
    s.f:advance(Money.interval)
    s:wait(1)
    s:ask(1, ("econ %d invoice %d %d bank"):format(player.economy.revision, cafe.id, bill.id))
    assert(s:inbox(1).economy.status == status, s:inbox(1).economy.status)
    return player.economy.bank - bank
end

-- The present figure knows nothing of both, and both wait for the absent one.
local function untouched()
    assert(#s:inbox(1).invoices == 0 and not s:player(1).rank)
    assert(payday("void") == (s:player(1).guest and 0 or Money.salary))
    s:ask(1, "jobs company " .. cafe.id)
    assert(#s:heard(1, "^jobs answer") == 0)
    assert(owed() == 1400 * Money.interval and #accounts:open(key).bills == 1)
end

assert(s:figure("play 2") == nil and s:player(1).name == second.name)
untouched()
s:grant(1, {team = true, gamemaster = true})
s:direct(("run role 52 %s Jonte Ahlers"):format(Holdings.basic(s:player(2).state.look)), "started")
jobs(2, ("bill %d 300\t%s\tKuchen"):format(cafe.id, s:player(1).number), "away")
untouched()
s:direct("stop role", "ended")
assert(s:player(1).name == second.name and #s:inbox(1).invoices == 0)

-- A role of the first figure hides both as well. Back at the end of it, the figure is paid and pays.
assert(s:figure("play 1") == nil and #s:inbox(1).invoices == 1)
s:direct(("run role 52 %s Jonte Ahlers"):format(Holdings.basic(s:player(2).state.look)), "started")
untouched()
s:direct("stop role", "ended")
assert(s:player(1).name == "Test" and #s:inbox(1).invoices == 1)
assert(payday("paid") == Money.salary + 1400 - 1200)
assert(#s:inbox(1).invoices == 0 and #accounts:open(key).bills == 0)
assert(not accounts:open(key).wages.Test and not accounts:open(Payroll.city).wages.Test)
