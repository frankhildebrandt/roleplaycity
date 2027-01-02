-- Wages for the time on duty: exact to the cent over breaks, several jobs and restarts, and never paid twice after a crash.
local Fixture = require("tests.economy.fixture")
local Economy = require("games.linden.economy.record")
local Characters = require("games.linden.character.service")
local Holdings = require("tests.holdings")
local Accounts = require("games.linden.accounts")
local Book = require("games.linden.treasury.book")
local Money = require("games.linden.economy.money")
local Payroll = require("games.linden.jobs.payroll")
local Profiles = require("engine.profiles")
local Record = require("games.linden.accounts.record")
local Roster = require("games.linden.jobs.roster")
local path = os.tmpname()
os.remove(path)
assert(os.ensureDirectory(path))
local store = Profiles.new(path)
local f = Fixture.new(store)
local catalog = f.sim.world.jobs
local by = {name = "Ada", account = "Ada"}

-- A station pays 25 euros for half an hour, the cabs 40. Every server knows both.
local function jobs(fixture)
    local world = fixture.sim.world
    world.jobs.ranks[13].pay = 2500
    local cabs = world.jobs:create("Klint Cabs", 0, by)
    cabs.ranks[1].pay = 4000
    return world.jobs.ranks[13], cabs.ranks[1]
end

local function hire(fixture, player, ...)
    for _, rank in ipairs({...}) do fixture.sim.world.roster:assign(Roster.figure(player), rank, player.name, by) end
    fixture.sim.world.roster:check(player)
end

local function work(player, rank)
    player.rank, player.state.duty = rank or player.rank, rank and 11 or nil
end

local function owed(fixture, player)
    local wage = fixture.sim.service.accounts:open(Payroll.city).wages[player.name]
    return wage and wage.sum or 0
end

local mechanic, driver = jobs(f)
local p, inbox = f:join(1, "Cem")
hire(f, p, mechanic, driver)

-- Off duty there is only the basic pay.
f:advance(Money.interval)
assert(p.economy.bank == Money.bank + Money.salary and inbox.credit.amount == Money.salary and owed(f, p) == 0)

-- Ten minutes for one job and five for the other.
work(p, mechanic)
f:advance(600)
work(p, driver)
f:advance(300)
work(p)
assert(owed(f, p) == 600 * 2500 + 300 * 4000)
f:advance(Money.interval - 900)
local wage = math.floor((600 * 2500 + 300 * 4000) / Money.interval)
assert(wage == 1500 and p.economy.bank == Money.bank + 2 * Money.salary + wage)
assert(inbox.credit.amount == Money.salary + wage and owed(f, p) == 0)

-- The fraction of a cent waits for the next time.
local bank = p.economy.bank
work(p, mechanic)
f:advance(1)
work(p)
f:advance(Money.interval - 1)
assert(p.economy.bank == bank + Money.salary + 1 and owed(f, p) == 2500 - Money.interval)
work(p, mechanic)
f:advance(1)
work(p)
f:advance(Money.interval - 1)
assert(p.economy.bank == bank + 2 * Money.salary + 2 and owed(f, p) == 2 * 2500 - 2 * Money.interval)

-- Work survives a logout, a dismissal and a restart, and only the time here brings the pay day closer.
work(p, driver)
f:advance(600)
local before, sum = p.economy.bank, owed(f, p)
f.sim.world.roster:dismiss("Cem:0", driver.job, "Cem", by)
f.sim.world.roster:check(p)
f.sim:leave(p.id)
assert(f.sim:flush())
f.sim.service:flush()
f = Fixture.new(Profiles.new(path))
mechanic, driver = jobs(f)
p, inbox = f:join(2, "Cem")
assert(owed(f, p) == sum and sum > 600 * 4000)
f:advance(Money.interval - 600)
assert(p.economy.bank == before + Money.salary + math.floor(sum / Money.interval))

-- Two people at the same time never share a wage.
local q = f:join(3, "Nora")
work(p, mechanic)
work(q, driver)
f:advance(60)
assert(owed(f, p) - sum % Money.interval == 60 * 2500 and owed(f, q) == 60 * 4000)
work(p)
work(q)

-- A disk that fails keeps the pay day and the whole wage due.
local profiles = f.sim.service.accounts.sessions.store
local write, pair = profiles.write, profiles.writePair
profiles.write, profiles.writePair = function() return false end, function() return false end
before, sum = p.economy.bank, owed(f, p)
p.economy.online = Money.interval - 1
f:advance(3)
assert(p.economy.bank == before and p.economy.online == Money.interval + 2 and owed(f, p) == sum)
assert(not f.sim.service.accounts:flush())
profiles.write, profiles.writePair = write, pair
f:advance(1)
assert(p.economy.bank == before + Money.salary + math.floor(sum / Money.interval) and owed(f, p) == sum % Money.interval)

-- A full bank account also defers the wage, at least the part that does not fit.
work(p, mechanic)
f:advance(36)
work(p)
p.economy.bank, p.economy.online = Money.limit - Money.salary, Money.interval
f:advance(1)
assert(p.economy.bank == Money.limit and owed(f, p) >= 36 * 2500)
p.economy.bank, p.economy.online = Money.limit - Money.salary - 7, Money.interval
sum = owed(f, p)
f:advance(1)
assert(p.economy.bank == Money.limit and owed(f, p) == sum - 7 * Money.interval, "What fits is paid, the rest waits")
p.economy.online = Money.interval
f:advance(1)
assert(p.economy.online == Money.interval + 1 and p.economy.bank == Money.limit)

-- A new figure takes over the bank account, and the open wage with it.
p.economy.bank, p.economy.online, p.resetGranted = before, 0, true
sum = owed(f, p)
assert(Characters.request(f.sim, p, "reset 30 " .. Holdings.basic(p.state.look) .. " Cem Ost") == "reset")
p = f.sim.players[p.id]
assert(p.resetUsed and owed(f, p) == sum)
p.economy.online = Money.interval - 1
f:advance(1)
assert(p.economy.bank == before + Money.salary + math.floor(sum / Money.interval))
work(p, mechanic)
f:advance(36)
work(p)

-- Cut the server off at each step of writing the pay. After the restart both sides are old or both are new.
local function copy(from, to)
    assert(os.ensureDirectory(to))
    for _, name in ipairs({"profile-43656d.txt", "account-city.txt", "account-flows.txt"}) do
        local file = assert(io.open(from .. "/" .. name, "rb"))
        local target = assert(io.open(to .. "/" .. name, "wb"))
        assert(target:write(file:read("*a")) and file:close() and target:close())
    end
end

p.economy.bank = before
p.economy.online = Money.interval - 10
assert(f.sim.profiles:save(p) and f.sim.service.accounts:flush())
local earned, replace = owed(f, p), os.replace or os.rename
local old, new = {bank = before, earned = earned},
    {bank = before + Money.salary + math.floor(earned / Money.interval), earned = earned % Money.interval}
local results, unknown = {}, f.sim.profiles.store:books().all.unknown
for stop = 1, 6 do
    local folder = path .. "-" .. stop
    copy(path, folder)
    local run = Fixture.new(Profiles.new(folder))
    local player = run:join(1, "Cem")
    player.economy.online = Money.interval
    local left = stop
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
    local survived = pcall(run.advance, run, 1)
    os[key], os.remove = rename, remove
    local again = Fixture.new(Profiles.new(folder))
    local back = again:join(1, "Cem")
    local state = back.economy.bank == old.bank and old or new
    assert(back.economy.bank == state.bank and owed(again, back) == state.earned, "Half a pay day after step " .. stop)
    local ledger = again.sim.profiles.store
    local sum = ledger:circulation()
    assert(sum.cash + sum.bank + sum.till == Book.net(ledger:books().all), "The books differ after step " .. stop)
    assert(ledger:books().all.unknown == unknown or ledger:books().all.unknown[1] == unknown[1], "Unknown money after step " .. stop)
    results[#results + 1] = (state == new and "new" or "old") .. (survived and "!" or "")
    again:advance(Money.interval)
    local second = state == new and Money.salary or 0
    assert(back.economy.bank == new.bank + second, "The wage was lost or paid twice after step " .. stop)
    assert(owed(again, back) == new.earned)
end
assert(table.concat(results, " ") == "old new new new new new!", table.concat(results, " "))

-- An account on its own: a refused change leaves no trace, and every booking has its line in the cash book.
local accounts = Accounts.new(f.sim.profiles)
local function post(cents, purpose)
    return function(account) return Record.post(account, cents, {figure = "Nora:0", name = "Nora West"}, purpose) end
end
local function pay(cents)
    local draft = Economy.copy(q.economy)
    draft.cash = draft.cash - cents
    return accounts:book("$test", post(cents, "Einzahlung"), q, draft)
end
local cash = q.economy.cash
assert(accounts:book("$test", post(-1, "Auszahlung")) == "funds" and accounts:book("$test", post(1, "a\tb")) == "invalid"
    and accounts:book("$test", post(33.5, "Abgabe")) == "invalid")
assert(accounts:open("$test").revision == 0 and #accounts:open("$test").entries == 0)
assert(not pay(1234) and q.economy.cash == cash - 1234)
profiles.writePair = function() return false end
assert(pay(1000) == "error" and q.economy.cash == cash - 1234 and accounts:open("$test").balance == 1234)
profiles.writePair = pair
assert(not accounts:book("$test", post(-234, "Büromaterial")))
local again = Accounts.new(f.sim.profiles):open("$test")
assert(again.balance == 1000 and again.revision == 2 and #again.entries == 2)
assert(again.entries[2].purpose == "Büromaterial" and again.entries[2].cents == -234 and again.entries[2].balance == 1000)
for i = 1, Record.entries + 5 do assert(not Record.post(again, 1, {figure = "Nora:0", name = "Nora"}, "Nr. " .. i)) end
assert(#again.entries == Record.entries and again.entries[1].purpose == "Nr. 6" and again.entries[1].id == 8)

-- A damaged account stays as it is and costs nobody the basic pay.
assert(profiles:write(Payroll.city, "account1 1 5\nwage\tCem\t-3\tCem\n"))
f = Fixture.new(profiles.store)
p = f:join(1, "Cem")
bank, p.economy.online = p.economy.bank, Money.interval - 1
work(p, jobs(f))
f:advance(2)
f.sim.service:flush()
assert(p.economy.bank == bank + Money.salary and profiles:read(Payroll.city) == "account1 1 5\nwage\tCem\t-3\tCem\n")
for _, name in ipairs({"$", "$1a", "$Stadt", "$../x", "$12345678901234567"}) do assert(not profiles:path(name), name) end
print("PASS payroll | time on duty, several jobs, logout, restart, failing disk, crash at every step and accounts")
