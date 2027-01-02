-- The till of the city and the page about the economy: grants, what the overview gives away, alerts, and a crash between a
-- payment and the database.
local Alerts = require("games.linden.treasury.alerts")
local Book = require("games.linden.treasury.book")
local City = require("games.linden.treasury.city")
local Flows = require("games.linden.treasury.flows")
local Record = require("games.linden.accounts.record")
local Scene = require("tests.treasury.rates_scene")

do -- Grants and withdrawals
    local s = Scene.new()
    for _, bad in ipairs({"0 0", "0 -0", "0", "", "0 1.5", "0 x", "-1 5", "0 " .. City.grant + 1, "0 " .. -City.grant - 1}) do
        s:ask("grant " .. bad, "invalid")
    end
    s:ask("grant 1 100", "changed")
    s:ask("grant 0 -1", "funds")
    assert(s:city().revision == 0 and s:city().balance == 0)
    s:ask("grant 0 " .. City.grant, "done")
    s:ask("grant 0 " .. City.grant, "changed")
    assert(s:city().revision == 1 and s:city().balance == City.grant)
    s:grant(-2500)
    s:grant(-City.grant, "funds")
    s.f.store.failed = true
    s:grant(100, "error")
    s.f.store.failed = nil
    assert(s:city().revision == 2 and s:city().balance == City.grant - 2500)
    local came = s:balanced().grant
    assert(came[1] == City.grant and came[2] == 2500)
    local rows = s:page("book")
    assert(#rows == 3 and rows[1][1] == "0")
    assert(table.concat(rows[2], "|") == ("2|%d|-2500|%d|Ada West|Entnahme"):format(Scene.now, City.grant - 2500))
    assert(table.concat(rows[3], "|") == ("1|%d|%d|%d|Ada West|Zuschuss"):format(Scene.now, City.grant, City.grant))

    for _ = 1, 53 do s:grant(1) end
    rows = s:page("book")
    assert(#rows == 51 and rows[1][1] == "1" and rows[2][1] == "55" and rows[51][1] == "6")
    rows = s:page("book 6")
    assert(#rows == 6 and rows[1][1] == "0" and rows[2][1] == "5" and rows[6][1] == "1")
end

do -- A booking of somebody else neither stops a grant nor lets the same one pass twice
    local s = Scene.new()
    s:grant(300)
    local seen = s:row("city")[1]
    assert(not s.service.accounts:book(City.key, function(account)
        return Record.post(account, 0, {figure = "Mila:0", name = "Kaffeekontor"}, "Abgabe auf einen Verkauf")
    end))
    s:ask("grant " .. seen .. " 700", "done")
    s:ask("grant " .. seen .. " 700", "changed")
    assert(s:city().balance == 1000)
end

do -- The overview counts money and names nobody
    local s = Scene.new()
    local cem, rank = s:join(2, "Zwirnhold"), s.sim.world.jobs.ranks[13]
    s:hire(cem, rank)
    s:grant(300)
    s:ask("set parcel 3600 4000", "done")
    cem.economy.online = 1799
    s.f:advance(60)
    local ticket = s.service.records.tickets:issue(cem.number, {tempo = 1}, 0, "Mira West", "1")
    s.f:action(cem, "fine " .. ticket.id, "paid")
    local numeric = {now = 1, city = 1, flow = 2, day = 1, alert = 3}
    local words = {unknown = true, city = true, came = true, went = true, [""] = true}
    for _, source in ipairs(Flows) do words[source.id] = true end
    local rows, text = s:page("view"), {}
    for _, row in ipairs(rows) do
        assert(numeric[row[1]], row[1])
        for i = 2, #row do
            assert(i <= numeric[row[1]] and words[row[i]] or row[i]:match("^%-?%d+$"), row[1] .. " has " .. row[i])
            for _, player in ipairs({cem, s.lead}) do assert(row[i] ~= player.number, "A phone number") end
        end
        text[#text + 1] = table.concat(row, "\t")
    end
    text = table.concat(text, "\n")
    for _, secret in ipairs({"Zwirnhold", "West", "Ada", "Mira", ":0"}) do assert(not text:find(secret, 1, true), secret) end

    -- It adds up, and the sums are those of the records.
    s:balanced()
    local now, sums = s:row("now"), s.sim.profiles.store:circulation()
    assert(table.concat(now, " ") == ("20270310 %d %d %d 0"):format(sums.cash, sums.bank, sums.till) and sums.till == s:city().balance)
    assert(table.concat(s:row("flow", "welcome"), " ") == ("1100000 0 "):rep(4):sub(1, -2))

    -- Who it was stands in the cash book and the log, for the leadership only. The figure behind a name stays out of both.
    local book, log = s:page("book"), s:page("log")
    assert(book[2][5] == "Zwirnhold West" and book[2][6] == "Bußgeld " .. ticket.id and log[2][4] == "Ada")
    for _, page in ipairs({book, log}) do
        for _, row in ipairs(page) do assert(not table.concat(row, "\t"):find(":0", 1, true)) end
    end

    -- Without books there is nothing to show.
    local books = s.sim.profiles.store.books
    s.sim.profiles.store.books = false
    s:ask("view", "offline")
    s.sim.profiles.store.books = books
end

-- Build books from sums per source, one list for each day up to today.
local function alerts(days, missing)
    local book = Book.new()
    for i, flows in ipairs(days) do
        for source, sides in pairs(flows) do
            Book.add(book, source, sides[1], Scene.now - (#days - i) * 86400)
            Book.add(book, source, -(sides[2] or 0), Scene.now - (#days - i) * 86400)
        end
    end
    local list = {}
    for i, alert in ipairs(Alerts.list(book, Scene.now, missing or 0)) do
        local parts = {alert.kind, alert.source or alert.day or "", alert.cents or alert.came, alert.usual or alert.went or ""}
        list[i] = table.concat(parts, " ")
    end
    return table.concat(list, ", ")
end

local function expect(days, missing, expected)
    local found = alerts(days, missing)
    assert(found == expected, ("'%s' instead of '%s'"):format(found, expected))
end

do -- What deserves a look
    local function past(count, cents, more)
        local days = {}
        for i = 1, count do days[i] = {parcels = {cents}} end
        days[count + 1] = more
        return days
    end
    expect({}, 0, "")
    expect({}, 1, "city  1 ")
    -- At least three times as much as usual, and at least 500 euros above it.
    expect(past(3, 20000, {parcels = {69999}}), 0, "")
    expect(past(3, 20000, {parcels = {70000}}), 0, "came parcels 70000 20000")
    expect(past(3, 40000, {parcels = {119999}}), 0, "")
    expect(past(3, 40000, {parcels = {120000}}), 0, "came parcels 120000 40000")
    -- Two days are too few to know what is usual. Something entirely new only has to be large enough.
    expect(past(2, 20000, {parcels = {900000}}), 0, "")
    expect(past(3, 20000, {pawn = {49999}, shops = {0, 50000}}), 0, "went shops 50000 0")
    -- Only the last seven days count, and a day without that source counts as nothing.
    local days = past(8, 20000, {parcels = {70000}})
    days[1].parcels[1] = 9000000
    expect(days, 0, "came parcels 70000 20000")
    expect({{shops = {0, 1}}, {shops = {0, 1}}, {parcels = {60000}}, {parcels = {70000}}}, 0, "came parcels 70000 20000")
    -- So does a day on which nothing moved at all, but not one before the books began.
    expect({{parcels = {30000}}, {}, {}, {}, {}, {}, {parcels = {60000}}}, 0, "came parcels 60000 5000")
    expect({{}, {}, {}, {parcels = {30000}}, {}, {parcels = {900000}}}, 0, "")
    -- A day on which nothing moved yet has no jumps, and yesterday does not count for today.
    days = past(3, 20000, {parcels = {900000}})
    days[5] = {}
    expect(days, 0, "")
    -- Money without a source always shows, the latest day first, but never as a jump. Jumps follow by their size.
    expect({{unknown = {5, 7}}, {parcels = {10}}, {parcels = {10}},
        {unknown = {80000}, parcels = {60000}, shops = {0, 70000}, pawn = {60000}}}, 300,
        "unknown 20270310 80000 0, unknown 20270307 5 7, city  300 , " ..
        "went shops 70000 0, came parcels 60000 6, came pawn 60000 0")
end

do -- Money that no source explains
    local s = Scene.new()
    local cem, tea = s:join(2, "Cem"), s:join(3, "Tea", {team = true})
    local function alarms(player)
        local list = {}
        for _, text in ipairs(s:heard(player, function() s:pass() end)) do
            list[#list + 1] = text:match("^money alarm (.+)$")
        end
        return table.concat(list, ", ")
    end
    local function appear(cents)
        cem.economy.cash = cem.economy.cash + cents
        assert(s.sim.profiles:save(cem))
    end
    assert(alarms(s.lead) == "" and not s:row("alert"))
    appear(777)
    assert(alarms(s.lead) == "20270310 777 0" and alarms(s.lead) == "")
    assert(table.concat(s:row("alert", "unknown"), " ") == "20270310 777 0" and s:row("now")[5] == "0")

    -- Somebody who comes later hears it as well, once, and nobody else with them.
    local nora = s:join(4, "Nora", {leadership = true})
    local first = #s.f.sent
    assert(alarms(nora) == "20270310 777 0" and alarms(nora) == "")
    for i = first + 1, #s.f.sent do assert(not s.f.sent[i][2]:find("^money") or s.f.sent[i][1] == nora.id) end

    -- More of it is news again, but not for somebody whose role has ended.
    s:roles(nora, {team = true})
    appear(-1000)
    assert(alarms(s.lead) == "20270310 777 1000" and alarms(s.lead) == "")
    for _, entry in ipairs(s.f.sent) do
        assert(not entry[2]:find("^money alarm") or entry[1] ~= cem.id and entry[1] ~= tea.id)
        assert(entry[2] ~= "money alarm 20270310 777 1000" or entry[1] == s.lead.id)
    end
end

do -- The fine is paid, but the server ends before the database hears of it
    local database = Scene.database()
    local s = Scene.new(nil, database)
    local cem, tickets = s:join(2, "Cem"), s.service.records.tickets
    local paid = tickets:issue(cem.number, {tempo = 1}, 0, "Mira", "1")
    local open = tickets:issue(cem.number, {rot = 1}, 0, "Mira", "1")
    Scene.now = Scene.now + 600
    database.lost = "UPDATE tickets"
    s.f:action(cem, "fine " .. paid.id, "paid")
    local bank = cem.economy.bank
    assert(bank == 500000 - 9000 and database.tables.tickets[paid.id][9] == "f" and s.sim:flush())
    database.lost = nil

    s = Scene.new(s.f.store, database)
    tickets = s.service.records.tickets
    assert(tickets.byID[paid.id].paid and database.tables.tickets[paid.id][9] == "t")
    assert(not tickets.byID[open.id].paid and database.tables.tickets[open.id][9] == "f")
    cem = s:join(2, "Cem")
    s.f:action(cem, "fine " .. paid.id, "settled")
    assert(cem.economy.bank == bank and s:city().balance == 9000)

    -- The same number on a later bill has nothing to do with that payment.
    database.tables.tickets = {[paid.id] = {tostring(paid.id), cem.number, "parken:1", "3500", "0", "Mira", "1",
        tostring(Scene.now + 60), "f", "t"}}
    Scene.now = Scene.now + 120
    assert(s.sim:flush())
    s = Scene.new(s.f.store, database)
    assert(not s.service.records.tickets.byID[paid.id].paid)
    cem = s:join(2, "Cem")
    s.f:action(cem, "fine " .. paid.id, "paid")
    assert(cem.economy.bank == bank - 3500 and s:city().balance == 12500)
    s:balanced()

    -- Nor has one with another sum, even within the same second.
    local sum = tickets.byID[paid.id].cents
    database.tables.tickets[paid.id][4], database.tables.tickets[paid.id][9] = tostring(sum), "f"
    database.tables.tickets[open.id] = {tostring(open.id), cem.number, "parken:1", "3500", "0", "Mira", "1", tostring(Scene.now), "f", "t"}
    local entry = s:city().entries[1]
    assert(entry.cents == 9000 and entry.purpose == "Bußgeld " .. paid.id)
    database.tables.tickets[paid.id][4], database.tables.tickets[paid.id][8] = "9100", tostring(entry.time)
    assert(s.sim:flush())
    s = Scene.new(s.f.store, database)
    assert(not s.service.records.tickets.byID[paid.id].paid, "A payment of 90 euros settled 91")

    -- Nothing is left to do after the next start.
    assert(s.sim:flush() and Scene.new(s.f.store, database):city().balance == 12500)
end

do -- The cash book cannot be read at the start, and only it knows that the fine is paid
    local database = Scene.database()
    local s = Scene.new(nil, database)
    local cem = s:join(2, "Cem")
    local paid = s.service.records.tickets:issue(cem.number, {tempo = 1}, 0, "Mira", "1")
    database.lost = "UPDATE tickets"
    s.f:action(cem, "fine " .. paid.id, "paid")
    local bank, store, read, now = cem.economy.bank, s.f.store, s.f.store.read, clock.now
    assert(s.sim:flush())
    database.lost = nil
    function store:read(name)
        if name == City.key then return nil, "broken" end
        return read(self, name)
    end
    s = Scene.new(store, database)
    cem = s:join(2, "Cem")
    s.f:action(cem, "fine " .. paid.id, "error")
    store.read = read
    s.f:action(cem, "fine " .. paid.id, "error")
    local later = now() + 61
    clock.now = function() return later end
    s.f:action(cem, "fine " .. paid.id, "settled")
    clock.now = now
    assert(cem.economy.bank == bank and s:city().balance == 9000 and database.tables.tickets[paid.id][9] == "t")
end
