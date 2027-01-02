-- The amounts of the project lead and the money of the city in the database: the new step, restarts, values of another
-- version, a lost connection and a fine whose payment the database never heard of.
local Catalog = require("games.linden.jobs.catalog")
local City = require("games.linden.treasury.city")
local Fixture = require("tests.economy.fixture")
local Money = require("games.linden.economy.money")
local Offences = require("games.linden.records.offences")
local Rates = require("games.linden.treasury.rates")
local Schema = require("games.linden.social.schema")
local Settings = require("games.linden.treasury.settings")
local Tax = require("games.linden.treasury.tax")
local own = require("games.linden.treasury.schema")
local ada = {name = "Ada O'Neil; DROP TABLE economy_rates; --", account = "Ada"}

local function single(database, sql)
    return database:read(sql)[1][1]
end

local function rows(database, sql)
    local list = {}
    for i, row in ipairs(database:read(sql)) do list[i] = table.concat(row, " ") end
    return table.concat(list, "\n")
end

-- Run something that complains, without the noise.
local function quiet(action)
    local stderr = io.stderr
    io.stderr = {write = function() end}
    local ok, err = pcall(action)
    io.stderr = stderr
    assert(ok, err)
end

-- Every read and write fails from now on. Returns how to get the connection back.
local function cut(database)
    local link = database.link
    local function offline() return "offline" end
    database.link = {open = offline, poll = offline, error = function() return "cut" end}
    return function() database.link = link end
end

-- The published steps keep their place and their text. The jobs came without pay, whatever the defaults say by now.
local function order()
    local names = {"records.schema", "garage.schema", "jobs.schema", false, "police.schema", "ownership.schema", false,
                   "ownership.sale.schema", "tenancy.schema", "jobs.extras_schema", "fate.schema",
                   "social.profile.schema", "social.messages.schema", "social.mail.schema", "social.numbers.schema", "treasury.schema"}
    for i, name in ipairs(names) do
        assert(not name or Schema[i + 1] == require("games.linden." .. name), name)
    end
    local _, ranks = Schema[4]:gsub("%(%d+, %d, %d, '[^']+', 0, %d, '[%w,]+'%)", "")
    assert(ranks == 15, "The published step of the jobs has changed")
end

-- Nobody has played yet, so the first jobs pay what the game without a database pays.
local function fresh(database)
    database:migrate(Schema)
    assert(single(database, "SELECT count(*) FROM job_ranks WHERE pay = 15000") == "15")
    local jobs = Catalog.new()
    local defaults = jobs.ranks
    jobs:load(database)
    for id, rank in pairs(defaults) do assert(jobs.ranks[id].pay == rank.pay, id) end
end

-- All that the server before this step knows of its tables.
local function layout(database)
    return rows(database, [[SELECT table_name, column_name, data_type, is_nullable, coalesce(column_default, '-')
        FROM information_schema.columns WHERE table_schema = current_schema() AND table_name NOT LIKE 'economy_%'
        ORDER BY table_name, ordinal_position]])
end

-- A server with players keeps the pay of each rank, and the previous version finds its tables as it left them.
local function grown(database)
    local previous, following
    for i, sql in ipairs(Schema) do
        if sql == own then previous, following = {unpack(Schema, 1, i - 1)}, {unpack(Schema, 1, i)} end
    end
    database:migrate(previous)
    assert(single(database, "SELECT sum(pay) FROM job_ranks") == "0")
    database:read([[INSERT INTO phones (number, figure) VALUES (100001, 'Mira:0');
        INSERT INTO jobs (id, name, base) VALUES (4, 'Klint Cabs', 0);
        INSERT INTO job_ranks (id, job, place, title, pay, grade, rights) VALUES (40, 4, 1, 'Fahrer', 0, 1, 'duty');
        UPDATE job_ranks SET pay = 5000 WHERE id = 2]])
    local pay, tables = "SELECT * FROM job_ranks ORDER BY id", layout(database)
    local before = rows(database, pay)
    database:migrate(following)
    assert(rows(database, pay) == before, "An existing rank got another pay")
    database:migrate(previous)
    assert(rows(database, pay) == before and layout(database) == tables)
end

-- Start the server again with the same records. Without a flush everything that still waits is lost.
local function starter(connect)
    local store
    return function()
        local database = connect()
        local f = Fixture.new(store, database)
        store = f.store
        return f, database, f.sim.service.treasury.settings
    end
end

local function chronicle(settings)
    local lines = {}
    for i, entry in ipairs(settings.log.list) do lines[i] = settings.log:row(entry) end
    return table.concat(lines, "\n")
end

-- Changes and their log survive, and they count before the first figure exists.
local function restart(start)
    local f, database, settings = start()
    assert(Tax.sales == 10 and #settings.log.list == 0)
    assert(not settings:set(ada, "tax", 10, 12) and not settings:set(ada, "tax", 12, 15))
    assert(not settings:set(ada, "basic", Money.salary, 12300) and not settings:set(ada, "welcome.bank", Money.bank, 654300))
    assert(not settings:set(ada, "fine.tempo", 9000, 9900))
    local log = chronicle(settings)
    assert(database:flush(5))

    f, database, settings = start()
    assert(not next(f.sim.players) and Tax.sales == 15 and Money.salary == 12300 and Money.bank == 654300)
    assert(Offences.total({tempo = 1}) == 9900 and Money.cash == Rates.byID["welcome.cash"].default)
    assert(chronicle(settings) == log and #settings.log.list == 5 and settings.log.list[2].name == ada.name)
    assert(f:join(1, "Mira").economy.bank == 654300)

    -- A change from before the restart can be taken back, and that also lasts.
    assert(settings:undo(ada, 1) == "changed" and not settings:undo(ada, 2) and Tax.sales == 12)
    assert(not settings:undo(ada, 1) and Tax.sales == 10 and settings:undo(ada, 1) == "changed")
    log = chronicle(settings)
    assert(database:flush(5))
    f, database, settings = start()
    local last = settings.log.list[7]
    assert(Tax.sales == 10 and Money.salary == 12300 and chronicle(settings) == log)
    assert(last.reverts == 1 and last.before == 12 and last.after == 10 and settings.log.serial == 7)
    return database
end

-- A newer server allowed other values and knew other rates. This one keeps within its bounds and leaves the rows alone.
local function foreign(start, database)
    database:read([[INSERT INTO economy_rates VALUES ('tax', 999), ('basic', 1), ('minimum', -5), ('future.rate', 7),
        ('welcome.cash', 9223372036854775807) ON CONFLICT (id) DO UPDATE SET value = excluded.value;
        INSERT INTO economy_log VALUES (8, 'Ada', 'Ada', 'future.rate', 5, 7, 0, now()),
        (9, 'Ada', 'Ada', 'tax', 60, 999, 0, now())]])
    local kept = "SELECT * FROM economy_rates ORDER BY id"
    local before, settings = rows(database, kept), nil
    _, database, settings = start()
    for id, side in pairs({tax = "most", basic = "least", minimum = "least", ["welcome.cash"] = "most"}) do
        assert(Rates.value(Rates.byID[id]) == Rates.byID[id][side], id)
    end
    assert(not Rates.byID["future.rate"] and rows(database, kept) == before)
    assert(#settings.log.list == 9 and settings:undo(ada, 8) == "gone" and settings:undo(ada, 9) == "gone")
    assert(settings:set(ada, "future.rate", 7, 8) == "invalid")
    assert(not settings:set(ada, "tax", 50, 40) and settings.log.list[10].before == 50 and database:flush(5))
    assert(single(database, "SELECT value FROM economy_rates WHERE id = 'tax'") == "40")
end

-- What was accepted before anybody noticed the loss arrives later and only once. After that nothing changes any more.
local function lost(start, connect)
    local _, database, settings = start()
    local other = connect()
    other:read(("SELECT pg_terminate_backend(%s)"):format(single(database, "SELECT pg_backend_pid()")))
    assert(not settings:set(ada, "tax", 40, 30))
    quiet(function() assert(database:flush(5)) end)
    assert(single(other, "SELECT value FROM economy_rates WHERE id = 'tax'") == "30")

    local back, log = cut(database), nil
    assert(not settings:set(ada, "tax", 30, 20))
    quiet(function() database:update() end)
    log = chronicle(settings)
    assert(settings:set(ada, "tax", 20, 25) == "offline" and settings:undo(ada, settings.log.serial) == "offline")
    assert(Tax.sales == 20 and chronicle(settings) == log and database:waiting() == 1)
    back()
    assert(database:flush(5) and not settings:set(ada, "tax", 20, 25) and database:flush(5))
    log = chronicle(settings)
    _, database, settings = start()
    assert(Tax.sales == 25 and chronicle(settings) == log and #settings.log.list == 13)

    -- If the database refuses an amount, its log does not tell of it either.
    database:read("ALTER TABLE economy_rates ADD CONSTRAINT never CHECK (value <> 27)")
    assert(not settings:set(ada, "tax", 25, 27))
    quiet(function() assert(database:flush(5)) end)
    database:read("ALTER TABLE economy_rates DROP CONSTRAINT never")
    _, database, settings = start()
    assert(Tax.sales == 25 and chronicle(settings) == log, "The log tells of an amount that does not count")
end

-- The records already hold the payment of a fine when the server ends, but the database still calls it open.
local function fined(start)
    local f, database = start()
    local p = f:join(1, "Mira")
    local tickets = f.sim.service.records.tickets
    local bill = tickets:issue(p.number, {rot = 1}, 0, "Ada", p.number)
    local open = tickets:issue(p.number, {ruhe = 1}, 0, "Ada", p.number)
    assert(database:flush(5))
    cut(database)
    f:action(p, "fine " .. bill.id, "paid")
    quiet(function() database:update() end)
    local bank, balance = p.economy.bank, f.sim.service.accounts:open(City.key).balance
    assert(balance == bill.cents and bill.paid and database.failed)
    f.sim:leave(p.id)

    -- It is settled at the next start, before anything else, and nobody pays twice.
    local paid = "SELECT paid FROM tickets ORDER BY id"
    for _ = 1, 2 do
        f, database = start()
        tickets = f.sim.service.records.tickets
        assert(tickets.byID[bill.id].paid and not tickets.byID[open.id].paid)
        assert(database:flush(5) and rows(database, paid) == "t\nf")
        p = f:join(1, "Mira")
        f:action(p, "fine " .. bill.id, "settled")
        assert(p.economy.bank == bank and f.sim.service.accounts:open(City.key).balance == balance)
        f.sim:leave(p.id)
        assert(database:flush(5))
    end

    -- A later bill with the same number is another one.
    database:read("UPDATE tickets SET paid = false, issued_at = issued_at + interval '1 hour' WHERE id = " .. bill.id)
    f, database = start()
    assert(not f.sim.service.records.tickets.byID[bill.id].paid and database:flush(5) and rows(database, paid) == "f\nf")
end

-- `connect` opens another connection to the same schema, and `clear` empties that.
return function(connect, clear)
    order()
    fresh(connect())
    clear()
    grown(connect())
    clear()
    local start = starter(connect)
    foreign(start, restart(start))
    lost(start, connect)
    Settings.new()
    clear()
    fined(starter(connect))
end
