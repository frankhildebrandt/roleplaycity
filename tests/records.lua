-- Duty files on the server: departments, ranks, revisions, fines, custody and resets.
local Wire = require("games.linden.records.wire")
local Money = require("games.linden.economy.money")
local Fixture = require("tests.economy.fixture")
local shift = require("tests.shift")
local f = Fixture.new()
local now, unix = 1000000, clock.unix
clock.unix = function() return now end

local function join(id, name, duty)
    local player = f:join(id, name)
    if duty then shift(player, duty) end
    return player
end

local chief, officer = join(1, "Mira", 5), join(2, "Emil", 1)
local doctor, civilian = join(3, "Nora", 8), join(4, "Ben")
f.sim.service.records.units:update()

local function send(player, message)
    f.sent = {}
    f:send(player, "file " .. message)
end

-- The last answer of this kind, split into its lines.
local function answer(player, verb)
    for i = #f.sent, 1, -1 do
        local lines = f.sent[i][1] == player.id and Wire.split(f.sent[i][2], "\n")
        if lines and lines[1] == "file " .. verb then return lines end
    end
end

local function refused(player, message, reason)
    send(player, message)
    local lines = assert(answer(player, "refused"), message .. " was accepted")
    assert(lines[2] == reason, message .. " refused with " .. lines[2] .. " instead of " .. reason)
end

local function record(parts)
    local head = {parts.id or 0, parts.revision or 0, parts.form, parts.private and 1 or 0, parts.subject or "",
                  parts.plate or "", parts.tags or "", parts.people or "", parts.links or ""}
    return "save " .. Wire.row(unpack(head)) .. "\n" .. parts.title .. "\n" .. table.concat(parts.values, "\n")
end

local function save(player, parts)
    send(player, record(parts))
    return assert(answer(player, "saved"), "Not saved: " .. ((answer(player, "refused") or {})[2] or "no answer"))[2]
end

-- Without a uniform there are no files, and nobody learns that they exist.
send(civilian, "open")
assert(#f.sent == 0)
send(civilian, "list report ")
assert(#f.sent == 0)

send(officer, "open")
assert(answer(officer, "chat") and #f.inbox[officer.id].files.units == 2)

-- Records keep long text, everything that is attached and the name of the author.
local long = ("Möwe "):rep(170)
local theft = save(officer, {form = "einsatz", title = "Diebstahl am Kai", values = {long, "", "Täter flüchtig"},
    subject = civilian.number, tags = "Diebstahl,Flucht", people = doctor.number, plate = "LH-07"})
send(chief, "read " .. theft)
local read = answer(chief, "record")
local head = Wire.split(read[2], "\t")
assert(head[2] == "report" and head[6] == "1" and head[9] == "1" and head[10] == officer.characterName)
assert(head[12] == civilian.number .. ":" .. civilian.characterName and head[13] == "LH-07")
assert(read[3] == "Diebstahl am Kai" and read[4]:match(doctor.number) and #read[7] > 800 and read[9] == "Täter flüchtig")
local other = save(chief, {form = "ermittlung", title = "Serie am Hafen", values = {"Vier Boote", ""}, links = theft})
send(officer, "read " .. theft)
assert(answer(officer, "record")[6] == other .. ":Serie am Hafen", "A linked case must appear on both sides")

-- Searching ignores case and umlauts keep their letter.
for query, total in pairs({["MÖWE kai"] = "1", ["lh-07"] = "1", ["zebra"] = "0", [""] = "1"}) do
    send(officer, "list report " .. query)
    local list = answer(officer, "list")
    assert(Wire.split(list[2], "\t")[2] == total and #list == 2 + total, query)
end

-- The clinic has its own stock, in both directions.
refused(doctor, "read " .. theft, "gone")
refused(doctor, "delete " .. theft, "gone")
refused(doctor, record({form = "festnahme", title = "Nein", values = {"", "", ""}}), "invalid")
local chart = save(doctor, {form = "untersuchung", title = "Kontrolle", values = {"Husten", "", ""}, subject = civilian.number})
refused(chief, "read " .. chart, "gone")
send(chief, "person " .. civilian.number)
assert(not table.concat(answer(chief, "person"), "\n"):find("Kontrolle"))
send(doctor, "jail")
assert(#f.sent == 0, "Custody belongs to the police")

-- Ranks: a rookie changes only the own work, a private record stays with its author and the command.
refused(officer, record({id = other, revision = 1, form = "ermittlung", title = "Anders", values = {"", ""}}), "rights")
refused(officer, record({form = "aushang", title = "Kaffee", values = {"Leer"}}), "rights")
refused(officer, "delete " .. theft, "rights")
refused(officer, "log ", "rights")
local secret = save(chief, {form = "ermittlung", title = "Verdeckt", values = {"Im Haus", ""}, private = true})
refused(officer, "read " .. secret, "gone")
refused(officer, "mark " .. secret .. " 2", "gone")
refused(officer, record({form = "einsatz", title = "Trick", values = {"", "", ""}, links = secret}), "invalid")

-- Whoever edits a record without seeing one of its links leaves that link in place.
local mixed = save(officer, {form = "einsatz", title = "Kai", values = {"", "", ""}, links = other})
save(chief, {id = mixed, revision = 1, form = "einsatz", title = "Kai", values = {"", "", ""}, links = other .. "," .. secret})
save(officer, {id = mixed, revision = 2, form = "einsatz", title = "Kai neu", values = {"", "", ""}})
local kept = f.sim.service.records.store.records[tonumber(mixed)].links
assert(#kept == 1 and kept[1] == tonumber(secret))
send(chief, "delete " .. mixed)

-- Two editors: the second one learns about the change instead of overwriting it.
save(chief, {id = theft, revision = 1, form = "einsatz", title = "Diebstahl am Kai", values = {"Kurz", "", ""}})
refused(officer, record({id = theft, revision = 1, form = "einsatz", title = "Alt", values = {"", "", ""}}), "changed")
send(officer, "read " .. theft)
assert(answer(officer, "record")[4] == "" and Wire.split(answer(officer, "record")[2], "\t")[11] == chief.characterName)

-- Nothing malformed gets in.
for _, draft in ipairs({
    {form = "einsatz", title = "", values = {"", "", ""}}, {form = "einsatz", title = "x", values = {"", ""}},
    {form = "einsatz", title = "x", values = {("x"):rep(901), "", ""}}, {form = "einsatz", title = "x\ty", values = {"", "", ""}},
    {form = "einsatz", title = "x", values = {"", "", ""}, plate = "ABC"}, {form = "untersuchung", title = "x", values = {"", "", ""}},
    {form = "einsatz", title = "x", values = {"", "", ""}, tags = "Quatsch"}, {form = "nichts", title = "x", values = {""}},
    {form = "einsatz", title = "x", values = {"", "", ""}, people = "000000"},
}) do refused(chief, record(draft), "invalid") end
send(chief, record({form = "einsatz", title = "x", values = {("x"):rep(9000), "", ""}}))
assert(#f.sent == 0, "An oversized message must not be read at all")
for _, message in ipairs({"read", "read x", "mark 1", "list", "list nothing", "person", "note", "ticket", "release x", "void", "save", "status 9", "chat"}) do
    send(chief, message)
    assert(not answer(chief, "record") and not answer(chief, "saved"))
end

-- A warrant warns everywhere until it is done.
local warrant = save(chief, {form = "person", title = "Ben gesucht", values = {"", "", ""}, subject = civilian.number})
assert(answer(officer, "news")[2] == "warrant\tBen gesucht" and not answer(doctor, "news") and not answer(chief, "news"))
send(officer, "people ben")
assert(Wire.split(answer(officer, "people")[3], "\t")[2] == "1")
send(officer, "mark " .. warrant .. " 2")
send(officer, "people ben")
assert(Wire.split(answer(officer, "people")[3], "\t")[2] == "0")
send(officer, "note " .. civilian.number .. "\tZeuge\tKennt den Hafen")
local person = answer(officer, "person")
assert(person[2]:find("Zeuge") and person[3] == "Kennt den Hafen")
send(doctor, "person " .. civilian.number)
assert(answer(doctor, "person")[3] == "", "The clinic must not see notes of the police")

-- A fine reaches the phone, is paid from the account once and shows in the file.
refused(officer, "ticket " .. civilian.number .. " 0 tempo:1", "rights")
refused(chief, "ticket " .. chief.number .. " 0 tempo:1", "self")
refused(chief, "ticket " .. civilian.number .. " 10 tempo:1", "invalid")
refused(chief, "ticket " .. civilian.number .. " 0 tempo:0", "invalid")
send(chief, "ticket " .. civilian.number .. " 50 tempo:1,widerstand:1")
assert(answer(chief, "issued"))
local records = f.sim.service.records
local bill = records.tickets.list[1]
assert(bill.cents == (9000 + 50000) / 2 and bill.minutes == 10 and records.tickets:bill(civilian.number, bill.id))
f:action(officer, "fine " .. bill.id, "settled")
local balance = civilian.economy.bank
civilian.economy.bank = bill.cents - 1
f:action(civilian, "fine " .. bill.id, "funds")
civilian.economy.bank = balance
f.store.failed = true
f:action(civilian, "fine " .. bill.id, "error")
assert(not bill.paid and civilian.economy.bank == balance)
f.store.failed = false
f:action(civilian, "fine " .. bill.id, "paid")
f:action(civilian, "fine " .. bill.id, "settled")
assert(bill.paid and civilian.economy.bank == balance - bill.cents and civilian.economy.cash == Money.cash)
refused(chief, "void " .. bill.id, "paid")

-- Custody runs on the clock of the wall and ends early on release.
send(chief, "jail")
assert(#answer(chief, "jail") == 2 and Wire.split(answer(chief, "jail")[2], "\t")[7] == "600")
now = now + 599
send(chief, "jail")
assert(Wire.split(answer(chief, "jail")[2], "\t")[7] == "1")
refused(officer, "release " .. bill.id, "rights")
now = now + 1
send(chief, "jail")
assert(#answer(chief, "jail") == 1)
send(chief, "ticket " .. civilian.number .. " 0 raub:9")
local robbery = records.tickets.list[2]
assert(robbery.minutes == 120)
send(chief, "release " .. robbery.id)
refused(chief, "release " .. robbery.id, "gone")
send(chief, "void " .. robbery.id)
assert(#records.tickets.list == 1)

-- From the third rank on the police reads the call list of a person, and the log names the reader.
f:send(civilian, "call " .. doctor.number)
f:send(doctor, "hang " .. doctor.call.key)
refused(officer, "calls " .. civilian.number, "rights")
send(doctor, "calls " .. civilian.number)
assert(#f.sent == 0)
send(chief, "calls " .. civilian.number)
local seen = f.inbox[chief.id].files.answers.calls.rows
assert(#seen == 1 and seen[1].out and not seen[1].seconds and seen[1].name == doctor.characterName)

-- A call to a hotline shows its name, not who answered.
f:send(doctor, "desk 1")
f:send(civilian, "ring 2")
f:send(doctor, "hang " .. doctor.call.key)
send(chief, "calls " .. civilian.number)
seen = f.inbox[chief.id].files.answers.calls.rows
assert(#seen == 2 and seen[1].number == "2" and seen[1].name == "Klinik")
send(chief, "log")
assert(answer(chief, "log")[2]:find("Anrufliste gelesen\t" .. civilian.characterName))

-- Status and chat stay in the department. Whoever loses the uniform loses the files.
send(officer, "status 3")
assert(answer(chief, "units") and not answer(doctor, "units"))
send(officer, "chat Bin am Kai")
assert(answer(chief, "say")[2]:find("Bin am Kai") and not answer(doctor, "say") and not answer(civilian, "say"))
send(chief, "log")
assert(#answer(chief, "log") > 10)
shift(officer)
f.sent = {}
records.units:update()
assert(answer(officer, "off") and #answer(chief, "units") == 2)
send(officer, "list report ")
assert(#f.sent == 0)
chief.economy.rest = 5
send(chief, "list report ")
assert(#f.sent == 0, "Nobody reads files while unconscious")
chief.economy.rest = 0

-- Even the longest files fit into one message, which holds 16 KB.
local widest = ("Ö"):rep(900)
for i = 1, 70 do
    save(chief, {form = i % 2 == 0 and "aushang" or "einsatz", title = ("Ä"):rep(80), values = i % 2 == 0 and {widest} or {widest, widest, widest},
        subject = civilian.number, links = other})
    records.tickets:issue(civilian.number, {rot = 9, raub = 9, geisel = 9, tempo = 9, betrug = 9}, 0, "Mira", chief.number)
    send(chief, "chat " .. ("Ü"):rep(180))
end
for _, message in ipairs({"open", "list notice ", "list report ", "read " .. other, "person " .. civilian.number, "jail", "log", "people "}) do
    send(chief, message)
    assert(#f.sent == 1 and #f.sent[1][2] < 16000 and #f.sent[1][2] > 60, message .. " sent " .. #f.sent[1][2])
end
records:bills(civilian)
assert(#f.sent[#f.sent][2] < 16000 and #f.inbox[civilian.id].bills > 30)
local talk = f.inbox[chief.id].files.answers.chat
assert(talk[#talk].text == ("Ü"):rep(180) and #talk > 20)

-- A figure that starts over takes everything about it along.
local fine = records.tickets:issue(civilian.number, {rot = 1}, 0, "Mira", chief.number)
records:purge(civilian.number)
assert(not records.store.records[tonumber(warrant)] and not records.store.records[tonumber(chart)])
assert(#records.tickets.list == 0 and not records.tickets.byID[fine.id])
assert(not next(records.store.persons[1]) and records.store.records[tonumber(other)])
send(chief, "delete " .. theft)
assert(answer(chief, "deleted"))
send(chief, "read " .. other)
assert(answer(chief, "record")[5] == "")
clock.unix = unix
