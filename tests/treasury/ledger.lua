-- The books of the economy on a real disk: what came in minus what went out is the money of everybody, to the cent. That
-- holds over logouts, restarts, failing disks and a crash at every step, and nothing but a strange hand is "unknown".
local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
local legacy = require("tests.legacy")
local Account = require("games.linden.accounts.record")
local Book = require("games.linden.treasury.book")
local Characters = require("games.linden.character.service")
local City = require("games.linden.treasury.city")
local Economy = require("games.linden.economy.record")
local Flows = require("games.linden.treasury.flows")
local Goods = require("games.linden.economy.goods")
local Grants = require("games.linden.admin.grants")
local Holdings = require("tests.holdings")
local Ledger = require("games.linden.treasury.ledger")
local Money = require("games.linden.economy.money")
local Pawn = require("games.linden.economy.pawn")
local Payroll = require("games.linden.jobs.payroll")
local Profiles = require("engine.profiles")
local Worth = require("games.linden.treasury.worth")
local root, folders = os.tmpname(), 0
os.remove(root)
local unix, files = clock.unix, os.files
local now = os.time({year = 2027, month = 3, day = 10, hour = 12})
clock.unix = function() return now end
local welcome, tool, resale = 550000, Goods.crowbar.price, Pawn.price("crowbar")
assert(Money.cash + Money.bank == welcome and tool == 3900 and resale == 1560)

local function slurp(path)
    local file = assert(io.open(path, "rb"))
    local data = file:read("*a")
    file:close()
    return data
end

local function spill(path, data)
    local file = assert(io.open(path, "wb"))
    assert(file:write(data) and file:close())
end

-- A fresh directory, or one that starts as a copy of another.
local function directory(from)
    folders = folders + 1
    local folder = root .. "-" .. folders
    assert(os.ensureDirectory(folder))
    for _, name in ipairs(from and files(from) or {}) do spill(folder .. "/" .. name, slurp(from .. "/" .. name)) end
    return folder
end

-- Everything on the disk as one text.
local function image(folder)
    local names, parts = files(folder), {}
    table.sort(names)
    for i, name in ipairs(names) do parts[i] = name .. "\n" .. slurp(folder .. "/" .. name) end
    return table.concat(parts, "\n")
end

local function start(folder)
    local f = Fixture.new(Profiles.new(folder))
    return f, f.sim.profiles.store
end

-- Count the money on the disk without the ledger, through the codecs of the game itself.
local function counted(folder)
    local sum, store = {cash = 0, bank = 0, till = 0}, Profiles.new(folder)
    for _, name in ipairs(store:names()) do
        local data = assert(store:read(name))
        if name:sub(1, 1) ~= "$" then
            local economy = assert(Economy.decode(data:gsub("^linden8 %d ", ""):match("^linden7 %d (%S+)")))
            sum.cash, sum.bank = sum.cash + economy.cash, sum.bank + economy.bank
        elseif name ~= Ledger.key then
            sum.till = sum.till + assert(Account.decode(data)).balance
        end
    end
    return sum
end

-- A source at zero only tells that somebody counted, so it is left out.
local function told(flows)
    local parts = {}
    for source, flow in pairs(flows) do
        if flow[1] + flow[2] > 0 then parts[#parts + 1] = ("%s +%.0f -%.0f"):format(source, flow[1], flow[2]) end
    end
    table.sort(parts)
    return table.concat(parts, ", ")
end

-- The books have exactly these sources, match the disk, and the disk holds the same books.
local function check(ledger, want, label)
    local book, known = ledger:books(), ledger:circulation()
    assert(told(book.all) == told(want), label .. ": " .. told(book.all) .. " instead of " .. told(want))
    local disk = counted(ledger.directory)
    for place, cents in pairs(disk) do assert(known[place] == cents, label .. ": the disk has another " .. place) end
    assert(Book.net(book.all) == disk.cash + disk.bank + disk.till, label .. ": the books do not add up")
    assert(Profiles.new(ledger.directory):read(Ledger.key) == Book.encode(book), label .. ": other books on the disk")
end

local function ticket(f, player)
    return f.sim.service.records.tickets:issue(player.number, {tempo = 1}, 0, "Wache", "000000").id
end

local function payday(f, player)
    player.economy.online = Money.interval
    f:advance(1)
end

local function acquaint(f, a, b)
    a.x, a.z, b.x, b.z = 0, 5, 1, 5
    f:send(a, "offer " .. b.id)
    f:send(b, "agree " .. a.number)
end

local function grant(f, player, cents)
    return Grants.apply(f.sim, player, ("cash %d %d"):format(player.economy.revision, cents))
end

-- Every kind of movement once, each exact to the cent.
local main = directory()
local f, ledger = start(main)
local mira, emil, nora = f:join(1, "Mira"), f:join(2, "Emil"), f:join(3, "Nora")
local want = {welcome = {3 * welcome, 0}}
check(ledger, want, "three new figures")
f:visit(mira, "threetides")
f:action(mira, "buy crowbar cash", "bought")
f:action(mira, "buy crowbar bank", "bought")
want.shops = {0, 2 * tool}
check(ledger, want, "purchases")
f:action(mira, "pawn " .. Kit.at(mira.economy.pocket, "crowbar"), "sold")
want.pawn = {resale, 0}
check(ledger, want, "pawn")
assert(grant(f, emil, 12345) == "paid")
want.admin = {12345, 0}
payday(f, nora)
want.basic = {Money.salary, 0}
check(ledger, want, "admin and basic pay")
acquaint(f, mira, emil)
f:action(mira, "give " .. emil.number .. " 105", "paid")
f:action(emil, "wire " .. mira.number .. " 20017", "paid")
check(ledger, want, "money between figures")
assert(mira.economy.cash == Money.cash - tool + resale - 105 and mira.economy.bank == Money.bank - tool + 20017)
assert(emil.economy.cash == Money.cash + 12345 + 105 and emil.economy.bank == Money.bank - 20017)
assert(nora.economy.cash == Money.cash and nora.economy.bank == Money.bank + Money.salary)

-- A fine and a covered wage only change hands. What the project lead adds or takes has a name.
f:action(emil, "fine " .. ticket(f, emil), "paid")
check(ledger, want, "a fine")
assert(ledger:circulation().till == 9000)
assert(not City.change(f.sim.service, mira, 20000) and not City.change(f.sim.service, mira, -5000))
want.grant = {20000, 5000}
f.sim.service.accounts:earn(Payroll.city, "Nora", "Nora West", 4000 * Money.interval)
payday(f, nora)
want.basic = {2 * Money.salary, 0}
check(ledger, want, "the till of the city and a wage")
assert(ledger:circulation().till == 9000 + 15000 - 4000 and nora.economy.bank == Money.bank + 2 * Money.salary + 4000)

-- Whoever leaves keeps the money in the books, and a restart changes nothing at all.
f.sim:leave(emil.id)
f:visit(mira, "threetides")
f:action(mira, "buy crowbar cash", "bought")
want.shops[2] = 3 * tool
check(ledger, want, "with somebody away")
for _, player in ipairs({mira, nora}) do f.sim:leave(player.id) end
assert(f.sim:flush() and f.sim.service.accounts:flush())
check(ledger, want, "with everybody away")
local before = image(main)
f, ledger = start(main)
check(ledger, want, "after a restart")
assert(image(main) == before, "A restart writes nothing")
emil = f:join(2, "Emil")
assert(emil.economy.cash == Money.cash + 12450 and emil.economy.bank == Money.bank - 29017)
check(ledger, want, "after coming back")
f.sim:leave(emil.id)

-- The first start of a server with books finds profiles and accounts, some in older formats. They stay as they are.
do
    local folder = directory(main)
    local store = Profiles.new(folder)
    assert(os.remove(store:path(Ledger.key)))
    assert(store:write("Emil", legacy(store:read("Emil"), 5)) and store:write("Nora", legacy(store:read("Nora"), 3)))
    local old, sum = image(folder), Book.net(want) - (welcome + 2 * Money.salary + 4000)
    local g, books = start(folder)
    assert(told(books:books().all) == ("opening +%d -0"):format(sum) and Book.net(books:books().all) == sum)
    local circulation = books:circulation()
    assert(circulation.cash + circulation.bank + circulation.till == sum and circulation.till == 20000)
    assert(os.remove(store:path(Ledger.key)) and image(folder) == old, "Opening the books changes no record")
    g, books = start(folder)
    assert(g:join(1, "Emil").economy.bank == Money.bank - 29017)
    assert(told(books:books().all) == ("opening +%d -0"):format(sum))
    -- A figure from before there was any money gets the welcome when it comes back.
    assert(g:join(2, "Nora").economy.cash == Money.cash)
    check(books, {opening = {sum, 0}, welcome = {welcome, 0}}, "older formats")
    g, books = start(folder)
    check(books, {opening = {sum, 0}, welcome = {welcome, 0}}, "the second start")
end

-- Change the bank account of somebody in the file, behind the back of the server.
local function forge(folder, name, cents)
    local store = Profiles.new(folder)
    local head, bank, tail = store:read(name):match("^(linden7 %d %d+:%d+:)(%d+)(:.*)$")
    spill(store:path(name), head .. tonumber(bank) + cents .. tail)
end

-- Look at every record once and add up what the audit finds.
local function audit(books)
    local found, sum = 0, 0
    for _ = 1, #books.names do
        local change = books:audit()
        if change then found, sum = found + 1, sum + change end
    end
    return found, sum
end

do
    local folder = directory(main)
    forge(folder, "Emil", 777)
    local g, books = start(folder)
    local expected = {unknown = {777, 0}}
    for source, flow in pairs(want) do expected[source] = flow end
    check(books, expected, "a changed file at the start")
    g, books = start(folder)
    check(books, expected, "found once")
    assert(audit(books) == 0)
    forge(folder, "Emil", -1000)
    local found, sum = audit(books)
    assert(found == 1 and sum == -1000 and audit(books) == 0)
    expected.unknown = {777, 1000}
    check(books, expected, "a changed file during the run")

    -- Whoever comes back before the audit brings the difference along, next to what they then do.
    forge(folder, "Emil", 55)
    local p = g:join(1, "Emil")
    g:visit(p, "threetides")
    g:action(p, "buy crowbar bank", "bought")
    expected.unknown, expected.shops = {832, 1000}, {0, want.shops[2] + tool}
    check(books, expected, "a changed file of somebody who came back")
    assert(audit(books) == 0)
end

-- A disk that fails changes neither balances nor books, and nothing is lost once it works again.
local methods = {"write", "writePair", "writeAll"}
local function replace(store, action)
    for _, method in ipairs(methods) do store[method] = action end
end

do
    local folder = directory(main)
    local g, books = start(folder)
    local a, b = g:join(1, "Mira"), g:join(2, "Emil")
    acquaint(g, a, b)
    g:visit(a, "threetides")
    local bill, old = ticket(g, a), image(folder)
    local first, second = Economy.encode(a.economy), Economy.encode(b.economy)
    replace(g.store, function() return false end)
    for _, action in ipairs({"buy crowbar cash", "pawn " .. Kit.at(a.economy.pocket, "crowbar"),
                             "wire " .. b.number .. " 500", "fine " .. bill}) do g:action(a, action, "error") end
    assert(grant(g, a, 5) == "error" and City.change(g.sim.service, a, 500) == "error")
    assert(Economy.encode(a.economy) == first and Economy.encode(b.economy) == second)
    payday(g, b)
    assert(b.economy.bank == Money.bank - 29017 and b.economy.online > Money.interval)
    assert(not g.sim:join(3, "Ria"), "Nobody new without a disk")
    g.sim:leave(a.id)
    assert(not g.sim:flush())
    assert(image(folder) == old and told(books:books().all) == told(want) and not Flows.current)
    replace(g.store, nil)
    assert(g.sim:flush())
    check(books, want, "the disk works again")
    a = g:join(1, "Mira")
    g:visit(a, "threetides")
    g:action(a, "buy crowbar cash", "bought")
    g:advance(1)
    g:join(3, "Ria")
    local expected = {shops = {0, 4 * tool}, basic = {3 * Money.salary, 0}, welcome = {4 * welcome, 0},
                      pawn = want.pawn, admin = want.admin, grant = want.grant}
    check(books, expected, "everything once more")

    -- After a Lua error in the middle of a booking everybody has the old state, and the sources are forgotten.
    old, first = image(folder), Economy.encode(a.economy)
    replace(g.store, function() error("broken") end)
    for _, action in ipairs({"buy crowbar cash", "fine " .. ticket(g, a)}) do
        assert(not pcall(g.action, g, a, action, "bought") and Economy.encode(a.economy) == first and not Flows.current)
    end
    assert(not pcall(City.change, g.sim.service, a, 500) and not Flows.current)
    replace(g.store, nil)
    assert(image(folder) == old and not select(2, books:circulation()) and audit(books) == 0)
    check(books, expected, "a Lua error")
    g:action(a, "buy crowbar cash", "bought")
    expected.shops[2] = 5 * tool
    check(books, expected, "after a Lua error")

    -- If the error comes after the write, the ledger believes the disk.
    local data, cash = books:read("Ria"), Money.cash
    for _, method in ipairs(methods) do
        g.store[method] = function(...) assert(Profiles[method](...)) error("late") end
    end
    local poorer = data:gsub(":" .. cash .. ":", ":" .. cash - 300 .. ":", 1)
    assert(not pcall(Flows.during, {clothes = -300}, function() return books:write("Ria", poorer) end))
    replace(g.store, nil)
    expected.clothes = {0, 300}
    assert(audit(books) == 0)
    check(books, expected, "a late Lua error")
end

-- Books that cannot be read are put aside, and the count opens new ones.
do
    local folder = directory(main)
    local garbage = slurp(folder .. "/account-flows.txt"):sub(1, -9)
    spill(folder .. "/account-flows.txt", garbage)
    local _, books = start(folder)
    check(books, {opening = {Book.net(want), 0}}, "damaged books")
    assert(slurp(folder .. "/account-flows.txt.damaged") == garbage)
    _, books = start(folder)
    check(books, {opening = {Book.net(want), 0}}, "the start after damaged books")
end

-- Without a list of the records nobody counts them, but the books go on.
do
    local folder = directory(main)
    forge(folder, "Nora", 777)
    os.files = nil
    local g, books = start(folder)
    assert(told(books:books().all) == told(want))
    local p = g:join(1, "Mira")
    g:visit(p, "threetides")
    g:action(p, "buy crowbar cash", "bought")
    os.files = files
    assert(books:books().all.shops[2] == 4 * tool and not books:books().all.unknown)
    assert(audit(books) == 0)
end

-- Days: a new one at midnight, the last 31 of them. A clock that is set back by hours stays with the latest day, and days
-- of one that ran far ahead belong to today.
do
    local folder = directory()
    local noon = now
    local g, books = start(folder)
    local p = g:join(1, "Mira")
    for i = 1, 40 do
        now = os.time({year = 2027, month = 3, day = 10 + i, hour = 12})
        assert(grant(g, p, i) == "paid")
    end
    local expected = {welcome = {welcome, 0}, admin = {40 * 41 / 2, 0}}
    check(books, expected, "forty days")
    local days = books:books().days
    assert(#days == Book.kept and Book.kept == 31 and days[1].day == 20270320 and days[31].day == 20270419)
    for i, entry in ipairs(days) do assert(told(entry.flows) == ("admin +%d -0"):format(i + 9)) end
    now = os.time({year = 2027, month = 4, day = 18, hour = 23})
    assert(grant(g, p, 1000) == "paid")
    days = books:books().days
    assert(#days == 31 and days[1].day == 20270320 and told(days[31].flows) == "admin +1040 -0", "The clock was set back")
    now = os.time({year = 2027, month = 4, day = 19, hour = 23, min = 59, sec = 59})
    assert(grant(g, p, 1) == "paid")
    now = now + 1
    assert(grant(g, p, 2) == "paid")
    _, books = start(folder)
    days = books:books().days
    assert(#days == 31 and days[1].day == 20270321 and days[30].day == 20270419 and days[31].day == 20270420)
    assert(told(days[30].flows) == "admin +1041 -0" and told(days[31].flows) == "admin +2 -0", "Midnight")
    expected.admin[1] = 820 + 1003
    check(books, expected, "days after a restart")

    g = start(folder)
    p, now = g:join(1, "Mira"), os.time({year = 2027, month = 4, day = 10, hour = 12})
    assert(grant(g, p, 5) == "paid")
    books = g.sim.profiles.store
    expected.admin[1] = expected.admin[1] + 5
    check(books, expected, "a clock that ran ahead")
    days = books:books().days
    local ahead = 1003 + 5
    for i = 32, 40 do ahead = ahead + i end
    assert(days[#days].day == 20270411 and days[1].day == 20270321)
    assert(told(days[#days].flows) == ("admin +%d -0"):format(ahead), told(days[#days].flows))

    -- A clock that starts far behind leaves the days alone.
    now = os.time({year = 2026, month = 6, day = 1, hour = 12})
    local count = #days
    assert(grant(g, p, 7) == "paid")
    expected.admin[1] = expected.admin[1] + 7
    check(books, expected, "a clock that is behind")
    days = books:books().days
    assert(#days == count and days[1].day == 20270321 and told(days[count].flows) == ("admin +%d -0"):format(ahead + 7))
    now = noon

    -- If the clock ran ahead on the very first day, the books come back to today.
    local book = Book.new()
    Book.add(book, "opening", 500, now + 400 * 86400)
    Book.add(book, "pawn", 5, now)
    assert(#book.days == 1 and book.days[1].day == 20270310 and told(book.days[1].flows) == "opening +500 -0, pawn +5 -0")
    -- Each day of the calendar comes before the other, also where the clocks change.
    local calendar = Book.calendar(os.time({year = 2028, month = 3, day = 1, hour = 0}), 400)
    assert(calendar[1] == 20280301 and calendar[2] == 20280229 and calendar[61] == 20280101 and calendar[62] == 20271231)
    for i = 2, #calendar do assert(calendar[i] < calendar[i - 1]) end
end

-- The text of the books: whole sums of any size come back, anything else is refused.
do
    local book = Book.new()
    assert(Book.encode(Book.decode(Book.encode(book))) == Book.encode(book))
    book.revision = 999999999999
    for i = 1, 31 do
        for _, source in ipairs(Flows) do
            Book.add(book, source.id, 999999999999 + i, now + i * 86400)
            Book.add(book, source.id, -99999999999 * i, now + i * 86400)
        end
    end
    local data = Book.encode(book)
    print(("Books with %d sources and 31 days: %d / %d bytes"):format(#Flows, #data, Profiles.limit))
    assert(#book.days == 31 and #data < Profiles.limit / 8)
    local copy = assert(Book.decode(data))
    assert(copy.revision == book.revision and #copy.days == 31 and told(copy.all) == told(book.all))
    for i, entry in ipairs(copy.days) do
        assert(entry.day == book.days[i].day and told(entry.flows) == told(book.days[i].flows))
    end
    assert(Book.net(copy.all) == #Flows * (31 * 999999999999 + 496 - 496 * 99999999999))
    -- A change of a copy leaves the original alone.
    Book.add(copy, "pawn", 5, now + 31 * 86400)
    local twin = Book.copy(copy)
    Book.add(twin, "pawn", 7, now + 31 * 86400)
    Book.add(twin, "future", 1, now + 40 * 86400)
    assert(copy.all.pawn[1] + 7 == twin.all.pawn[1] and #copy.days == 31 and not copy.all.future)
    assert(copy.days[31].flows.pawn[1] + 7 == twin.days[30].flows.pawn[1] and copy.days[1].day + 1 == twin.days[1].day)
    assert(Book.decode(Book.encode(twin)).all.future[1] == 1, "Sources of a newer server stay")

    local good = "flows1 3\nall\tpawn\t5\t0\nall\tshops\t0\t7\n20270310\tpawn\t5\t0\n20270310\tshops\t0\t7\n"
    assert(Book.encode(assert(Book.decode(good))) == good)
    for _, bad in ipairs({
        "", "flows1", "flows1 3", "flows2 3\n", "flows1 -3\n", "flows1 03\n", "flows1 x\n", "account1 1 5\n",
        good:sub(1, -2), good .. "\n", good .. "x", good:sub(1, -4),
        good:gsub("pawn\t5", "pawn\t-5"), good:gsub("pawn\t5", "pawn\t5.5"),
        good:gsub("pawn\t5", "pawn\t05"), good:gsub("pawn\t5", "Pawn\t5"), good:gsub("all\tpawn\t5\t0\n", "%0%0"),
        good:gsub("20270310", "today"), good:gsub("20270310", "0x10"), good:gsub("\t", " "), good:gsub("\n", "\r\n"),
        (good:gsub("all\tpawn\t5\t0\n(all[^\n]+\n)", "%1all\tpawn\t5\t0\n")), ("x"):rep(Profiles.limit + 1),
    }) do assert(not Book.decode(bad), bad:sub(1, 200)) end
    for _, source in ipairs(Flows) do assert(source.id:find("^%l+$") and Flows[source.id] == source) end
    assert(not pcall(Flows.change, {cash = 1}, "cash", 1, "nobody"))
end

-- The money in every format that a figure may still have on the disk.
do
    local function read(name, data, cash, bank, till)
        local worth = Worth.read(name, data)
        if not cash then return assert(worth == nil and Worth.total(worth) == 0, data:sub(1, 60)) end
        assert(worth.cash == cash and worth.bank == bank and worth.till == till, data:sub(1, 60))
        assert(Worth.total(worth) == cash + bank + till)
    end
    local data = assert(ledger:read("Emil"))
    local cash, bank = Money.cash + 12450, Money.bank - 29017
    read("Emil", data, cash, bank, 0)
    read("Emil", "linden8 2 " .. data, cash, bank, 0)
    for version = 1, 6 do read("Emil", legacy(data, version), version > 4 and cash or nil, bank, 0) end
    local economy = "999999999999:99999999:0:28800:14400:spark:210:10:0:2147483647:59:0:-:-"
    for _, head in ipairs({"linden5 ", "linden6 2 ", "linden7 0 ", "linden8 3 linden7 2 "}) do
        read("Emil", head .. economy .. " - 1 0 0 x\n", Money.limit, 0, 0)
    end
    for _, bad in ipairs({"", "x", "linden7 ", "linden9 0 1:2:3:4:", "linden7 0 1:-2:3:4:", "linden7 0 1:2", data:sub(2)}) do
        read("Emil", bad)
    end
    read("$city", "account1 1 5\n", 0, 0, 5)
    read("$12", ("account1 12 %.0f\nwage\tCem\t5\tCem\n"):format(Account.balance), 0, 0, Account.balance)
    read("$city", "account1 1 -5\n")
    read("$city", "account1 1 5x\n")
    read("$city", data)
end

-- Cut the server off before each step of publishing. After the restart all files together are the old or the new ones, so
-- the money, the goods, the cash book and the books agree. An old state can then do the same once more.
local function crash(label, base, ready, act)
    local function attempt(stop)
        local folder = directory(base)
        local run = start(folder)
        local player = ready(run)
        local old, step, rename, remove = image(folder), 0, os.replace, os.remove
        local function cut(action)
            return function(...)
                step = step + 1
                assert(step < stop, "crash")
                return action(...)
            end
        end
        os.replace, os.remove = cut(rename), cut(remove)
        local survived, reason = pcall(act, run, player)
        os.replace, os.remove = rename, remove
        assert(survived == (step < stop), reason)
        return folder, old, step
    end
    local folder, old, steps = attempt(math.huge)
    local new, results = image(folder), {}
    assert(steps >= 4 and new ~= old, label)
    for stop = 1, steps do
        folder = attempt(stop)
        local again = start(folder)
        for _, file in ipairs(files(folder)) do if file:find("%.tmp$") then os.remove(folder .. "/" .. file) end end
        local found = image(folder)
        local step = ("%s, before step %d of %d: "):format(label, stop, steps)
        assert(found == old or found == new, step .. told(again.sim.profiles.store:books().all))
        results[stop] = found == new and "new" or "old"
        if found == old then
            act(again, ready(again))
            assert(image(folder) == new, step .. "not the same the second time")
        end
    end
    assert(table.concat(results, " ") == "old" .. (" new"):rep(steps - 1), table.concat(results, " "))
    return folder
end

local function enter(run)
    local player = run:join(1, "Cem", true)
    run:visit(player, "threetides")
    ticket(run, player)
    return player
end

local function shop(run, player) run:action(player, "buy crowbar cash", "bought") end
local function fine(run, player) run:action(player, "fine 1", "paid") end

-- The last state of the cash book and the books after a crash.
local function result(folder, expected, purpose, cents, count)
    local _, books = start(folder)
    check(books, expected, purpose)
    local account, seen = Account.decode(books:read(City.key)), 0
    for _, entry in ipairs(account.entries) do
        if entry.purpose == purpose and entry.cents == cents then seen = seen + 1 end
    end
    assert(seen == count, purpose .. " is " .. seen .. " times in the cash book")
    return account
end

do
    local base = directory()
    local g, books = start(base)
    local p = g:join(1, "Cem")
    g.sim:leave(p.id)
    local folder = crash("a purchase", base, enter, shop)
    local _, after = start(folder)
    check(after, {welcome = {welcome, 0}, shops = {0, tool}}, "a purchase")
    local player = g:join(1, "Cem")
    assert(not City.change(g.sim.service, player, 3000))
    g.sim.service.accounts:earn(Payroll.city, "Cem", "Cem West", 15000 * Money.interval)
    assert(g.sim.service.accounts:flush())
    g.sim:leave(player.id)
    local funds = {welcome = {welcome, 0}, grant = {3000, 0}}
    check(books, funds, "the till before the crash")
    folder = crash("a fine", base, enter, fine)
    assert(result(folder, funds, "Bußgeld 1", 9000, 1).balance == 12000)

    -- The till pays 30 euros, 70 more come into being for the minimum, and 50 stay due.
    folder = crash("a pay day", base, enter, payday)
    funds.basic, funds.minimum = {Money.salary, 0}, {7000, 0}
    local account = result(folder, funds, "Lohn", -3000, 1)
    assert(account.balance == 0 and Account.due(account, "Cem") == 5000)
end

-- The same where the record of the figure or of the city does not exist yet, so only the journal knows about it.
do
    local base = directory()
    local folder = crash("a new figure", base, function() end, function(run) run:join(1, "Cem", true) end)
    local g, books = start(folder)
    check(books, {welcome = {welcome, 0}}, "a new figure")
    g.sim:leave(g:join(1, "Cem").id)
    folder = crash("the first fine", folder, enter, fine)
    assert(result(folder, {welcome = {welcome, 0}}, "Bußgeld 1", 9000, 1).balance == 9000)
end

-- A lost record takes its money along, once.
do
    local folder = directory(main)
    local _, books = start(folder)
    local gone = Worth.total(Worth.read("Nora", books:read("Nora")))
    assert(os.remove(books:path("Nora")))
    local found, sum = audit(books)
    assert(found == 1 and sum == -gone)
    assert(audit(books) == 0, "The audit found the lost record twice")
    local expected = {unknown = {0, gone}}
    for source, flow in pairs(want) do expected[source] = flow end
    check(books, expected, "a lost record")
end

-- Start while the disk does not answer for one record. Afterwards it does.
local function deaf(folder, name)
    local store = Profiles.new(folder)
    store.read = function(self, key)
        if key == name then return nil, "broken" end
        return Profiles.read(self, key)
    end
    local g = Fixture.new(store)
    store.read = nil
    return g, g.sim.profiles.store
end

-- Books that do not answer are not damaged. Nobody replaces them with new ones.
do
    local folder = directory(main)
    local g = deaf(folder, Ledger.key)
    local p = g:join(1, "Mira")
    g:visit(p, "threetides")
    g:action(p, "buy crowbar cash", "bought")
    local _, books = start(folder)
    local expected = {shops = {0, 4 * tool}, welcome = want.welcome, basic = want.basic, pawn = want.pawn,
                      admin = want.admin, grant = want.grant}
    check(books, expected, "books that did not answer")

    -- Without the money of somebody there is no count, until the disk answers.
    folder = directory(main)
    forge(folder, "Nora", 777)
    _, books = deaf(folder, "Nora")
    assert(not books.counted and told(books:books().all) == told(want))
    assert(audit(books) == 0)
    books:audit()
    assert(books.counted)
    expected = {unknown = {777, 0}}
    for source, flow in pairs(want) do expected[source] = flow end
    check(books, expected, "a figure that did not answer")
    _, books = start(folder)
    check(books, expected, "the start after that")

    -- Later each step of the audit reads at most one record, and the overview none at all.
    folder = directory(main)
    local store = Profiles.new(folder)
    store.read = function() return nil, "broken" end
    g = Fixture.new(store)
    local reads = 0
    store.read = function(self, key)
        if key ~= Ledger.key then reads = reads + 1 end
        return Profiles.read(self, key)
    end
    books = g.sim.profiles.store
    assert(not select(2, books:circulation()) and reads == 0)
    for i = 1, #books.names do
        books:audit()
        assert(not books.counted and reads == i, "The audit read " .. reads .. " records in " .. i .. " steps")
    end
    books:audit()
    assert(books.counted and select(2, books:circulation()) and reads == #books.names + 1)
    check(books, want, "a start without any record")
end

-- If the first count does not get to the disk, the next start opens the books.
do
    local folder = directory(main)
    local store = Profiles.new(folder)
    assert(os.remove(store:path(Ledger.key)))
    replace(store, function() return false end)
    local g = Fixture.new(store)
    replace(store, nil)
    local p = g:join(1, "Mira")
    g:visit(p, "threetides")
    g:action(p, "buy crowbar cash", "bought")
    local _, books = start(folder)
    check(books, {opening = {Book.net(want), 0}, shops = {0, tool}}, "a first count that failed")
end

-- The dead keep their money until the next figure of the account begins. Then it is gone, and the new one gets the welcome.
do
    local folder = directory(main)
    local g, books = start(folder)
    local function dead(id, name)
        local p = g:join(id, name)
        p.economy.rest, p.faint = 5, {lying = 0}
        local left = p.economy.cash + p.economy.bank
        assert(g.sim.service.fates:die(p, "consent"))
        return p, left
    end
    local p, left = dead(1, "Mira")
    check(books, want, "a dead figure")
    replace(g.store, function() return false end)
    assert(Characters.request(g.sim, p, "depart") == "error")
    replace(g.store, nil)
    g.sim.tick = g.sim.tick + 30
    assert(Characters.request(g.sim, p, "depart") == "departed" and not Flows.current)
    local expected = {estate = {0, left}}
    for source, flow in pairs(want) do expected[source] = flow end
    expected.welcome = {4 * welcome, 0}
    check(books, expected, "the next figure")
    g.sim.tick = g.sim.tick + 30
    local fresh = g.sim.players[1]
    assert(Holdings.start(g.sim, fresh, "start 29 " .. fresh.state.look .. " Mira Ost") == "saved")
    check(books, expected, "the registration of the next figure")
    assert(audit(books) == 0)
    _, books = start(folder)
    check(books, expected, "the next figure after a restart")

    -- Who leaves dead comes back as the next figure.
    g, books = start(folder)
    p, left = dead(2, "Emil")
    g.sim:leave(p.id)
    check(books, expected, "left dead")
    g, books = start(folder)
    assert(not g:join(2, "Emil", true).created)
    expected.estate[2], expected.welcome[1] = expected.estate[2] + left, 5 * welcome
    check(books, expected, "came back as the next figure")
end

clock.unix = unix
for i = 1, folders do
    local folder = root .. "-" .. i
    for _, name in ipairs(files(folder)) do assert(os.remove(folder .. "/" .. name)) end
    os.remove(folder)
end
print("PASS ledger | sources, census, audit, crash at every step, failing disk, damaged books, days and old formats")
