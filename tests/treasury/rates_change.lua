-- Changing an amount: what is refused, who hears of it, what the log keeps, and what a restart remembers.
local Rates = require("games.linden.treasury.rates")
local Scene = require("tests.treasury.rates_scene")
local Settings = require("games.linden.treasury.settings")
local Wire = require("games.linden.records.wire")
local database = Scene.database()
local s = Scene.new(nil, database)
local basic, log = Rates.byID.basic, s.service.treasury.settings.log
local cem, eva = s:join(2, "Cem"), s:join(4, "Eva")

-- The amounts in a message to all clients.
local function told(list)
    local found
    for _, text in ipairs(list) do
        local body = text:match("^rates\n(.+)$")
        if body then
            assert(not found, "Told twice")
            found = {}
            for _, line in ipairs(Wire.split(body, "\n")) do
                local id, value = line:match("^(%S+)\t(%d+)$")
                found[id] = tonumber(value)
            end
        end
    end
    return found
end

local function refused(request, reason)
    local value, entries, stored = Rates.value(basic), #log.list, database.tables.economy_rates.basic
    local heard = s:heard(cem, function() s:ask(request, reason) end)
    assert(#heard == 0 and Rates.value(basic) == value and #log.list == entries, request)
    assert(database.tables.economy_rates.basic == stored, request)
end

-- Whoever connects learns all amounts of this server, even before there is a figure.
local draft
local all = told(s:heard({id = 3}, function() draft = s:join(3, "Neu", nil, true) end))
for _, rate in ipairs(Rates.list) do assert(all[rate.id] == rate.default, rate.id) end

-- Each of these leaves everything as it was.
refused("set basic 10000 10000", "same")
refused("set basic 9999 12000", "changed")
refused("set basic 10000 99", "invalid")
refused("set basic 10000 100001", "invalid")
refused("set basic 10000 999999999999999999999999", "invalid")
refused("set basic 10000 -5", "invalid")
refused("set basic 10000 120.5", "invalid")
refused("set basic 10000", "invalid")
refused("set basic", "invalid")
refused("set", "invalid")
refused("set nothing 10000 12000", "invalid")
refused("set __index 10000 12000", "invalid")
refused("set basic 10000 20001", "sure")
refused("set basic 10000 4999", "sure")
refused("set basic 10000 20001 yes", "sure")
refused("set basic 9999 20001 sure", "changed")

-- Twice and half as much need no second look. Everybody hears of it at once, also who has no figure yet.
local heard, others, new
heard = s:heard(cem, function()
    others = s:heard(eva, function()
        new = s:heard(draft, function() s:ask("set basic 10000 20000", "done") end)
    end)
end)
for _, list in ipairs({heard, others, new}) do
    local amounts = assert(told(list), "Nobody told a client")
    assert(amounts.basic == 20000 and amounts.parcel == Rates.byID.parcel.default)
end
assert(Rates.value(basic) == 20000)
s:ask("set basic 20000 10000", "done")
s:ask("set basic 10000 20001 sure", "done")
s:ask("set basic 20001 12000", "done")

-- Of two people who saw the same value only the first one gets through.
local nora = s:join(5, "Nora", {leadership = true})
s:ask("set basic 12000 13000", "done", nora)
refused("set basic 12000 14000", "changed")

-- The log tells person, account, time, before and after, the latest first.
Scene.now = Scene.now + 90
s:ask("set tow.parken 8000 9000", "done")
local rows = s:page("log")
assert(rows[1][1] == "0" and #rows == 7)
local function entry(row, ...)
    for i, value in ipairs({...}) do assert(row[i] == tostring(value), ("%s instead of %s"):format(row[i], value)) end
end
entry(rows[2], 6, Scene.now, "Ada West", "Ada", "tow.parken", 8000, 9000, 0)
entry(rows[3], 5, Scene.now - 90, "Nora West", "Nora", "basic", 12000, 13000, 0)
entry(rows[7], 1, Scene.now - 90, "Ada West", "Ada", "basic", 10000, 20000, 0)

-- Taking a change back is a change as well, and the log names the one it belongs to.
heard = s:heard(cem, function() s:ask("undo 5", "done") end)
assert(Rates.value(basic) == 12000 and told(heard).basic == 12000)
entry(s:page("log")[2], 7, Scene.now, "Ada West", "Ada", "basic", 13000, 12000, 5)
refused("undo 5", "changed")
refused("undo 99", "gone")
refused("undo", "gone")
refused("undo x", "gone")

-- A change that somebody else followed up stays, until that one is taken back as well.
s:ask("set basic 12000 15000", "done")
s:ask("set basic 15000 16000", "done", nora)
refused("undo 8", "changed")
s:ask("undo 9", "done")
s:ask("undo 8", "done")
assert(Rates.value(basic) == 12000)

-- While the database is away nothing changes, as a restart would forget it.
database.failed = true
refused("set basic 12000 13000", "offline")
refused("undo 6", "offline")
refused("set basic 12000 90000", "sure")
assert(Rates.value(Rates.byID["tow.parken"]) == 9000)
database.failed = nil

-- A restart reads values and log again, and an old change can still be taken back.
local count = #log.list
s = Scene.new(nil, database)
log = s.service.treasury.settings.log
assert(Rates.value(basic) == 12000 and Rates.value(Rates.byID["tow.parken"]) == 9000 and #log.list == count)
entry(s:page("log")[2], count, Scene.now, "Ada West", "Ada", "basic", 15000, 12000, 8)
s:ask("undo 6", "done")
assert(Rates.value(Rates.byID["tow.parken"]) == 8000 and log.list[count + 1].reverts == 6)

-- Another version may know other amounts and allow more.
database.tables.economy_rates.basic = {"basic", "999999999"}
database.tables.economy_rates.parcel = {"parcel", "1"}
database.tables.economy_rates.later = {"later", "5"}
Settings.new(database)
assert(Rates.value(basic) == basic.most and Rates.value(Rates.byID.parcel) == Rates.byID.parcel.least and not Rates.byID.later)

-- Without a database everything works until the server ends.
s = Scene.new()
assert(Rates.value(basic) == basic.default and #s:page("log") == 1)
s:ask("set basic 10000 11000", "done")
s:ask("undo 1", "done")
assert(Rates.value(basic) == 10000 and #s:page("log") == 3)

-- A long log comes in pages.
for i = 1, 60 do s:ask(("set basic %d %d"):format(9999 + i, 10000 + i), "done") end
rows = s:page("log")
assert(rows[1][1] == "1" and #rows == 51 and rows[2][1] == "62" and rows[51][1] == "13")
rows = s:page("log 13")
assert(rows[1][1] == "0" and #rows == 13 and rows[2][1] == "12" and rows[13][1] == "1")
Scene.new()
assert(Rates.value(basic) == basic.default)
