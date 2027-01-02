-- Calls from public telephones on the server: money, silence about the caller, one person at a time, and every way in
-- which a call ends.
local Fixture = require("tests.economy.fixture")
local Booths = require("games.linden.payphone.booths")
local Economy = require("games.linden.economy.service")
local Flows = require("games.linden.treasury.flows")
local Record = require("games.linden.economy.record")
local Terms = require("games.linden.payphone.terms")
local shift = require("tests.shift")
local f = Fixture.new()
local sim, service = f.sim, f.sim.service
local nora, one = f:join(1, "Nora")
local emil, two = f:join(2, "Emil")
local mia, three = f:join(3, "Mia")
local log = service.payphones.log

local function put(p, x, z)
    p.x, p.z, p.state.floor = x, z, 0
    sim.interest:update(p)
    sim.world.occupants:update(p)
end

local function at(p, booth) put(p, booth.x, booth.z + 1.1) end

-- Send a request and return all answers to one person as one text.
local function ask(p, request, listener)
    local from, said = #f.sent, {}
    f:send(p, request)
    for i = from + 1, #f.sent do
        if f.sent[i][1] == (listener or p).id then said[#said + 1] = f.sent[i][2] end
    end
    return table.concat(said, "\n")
end

-- Put a sum into the purse through the books.
local function purse(p, cents)
    local draft = Record.copy(p.economy)
    Flows.change(draft, "cash", cents - draft.cash, "admin")
    assert(Economy.book(service, p, draft))
end

local function refused(p, number, reason)
    local cash = p.economy.cash
    local text = ask(p, "booth dial " .. number)
    assert(text:find("booth refused " .. reason, 1, true), number .. ": " .. text)
    assert(p.economy.cash == cash and not p.call, "A refused call costs nothing")
end

local home = {x = mia.x, z = mia.z}
local booth, far = Booths[1], Booths[2]
at(nora, booth)
local cash = nora.economy.cash
assert(cash > 3 * Terms.price)

-- Nobody hears who or where it was, neither on the wire nor in the list afterwards. The coin drops at the answer.
local from = #f.sent
ask(nora, "booth dial " .. emil.number)
assert(nora.call and two.call and nora.state.device == 3 and nora.economy.cash == cash)
assert(two.call.contact.name == "Telefonzelle" and two.call.contact.number == "0" and two.call.slot == 0)
assert(two.alert.title == "Telefonzelle" and two.alert.app == "call")
assert(one.call.booth and not one.contacts[emil.number])
ask(emil, "pick " .. two.call.key)
assert(one.line and two.line and not two.call.spot)
assert(nora.economy.cash == cash - Terms.price and nora.economy.cash == Record.decode(Record.encode(nora.economy)).cash)
ask(nora, "speaker 1")
assert(nora.state.device == 3, "A receiver has no loudspeaker")
ask(nora, "hang " .. one.call.key)
assert(not one.call and not two.call and not nora.state.device and nora.economy.cash == cash - Terms.price)
for i = from + 1, #f.sent do
    local id, text = f.sent[i][1], f.sent[i][2]
    if id == emil.id then
        assert(not text:find(nora.number, 1, true) and not text:find("Nora", 1, true) and not text:find(booth.name, 1, true), text)
    end
end
assert(two.calls[1].number == "0" and not two.calls[1].missed and not next(two.contacts) and #two.order == 0)
assert(#one.calls == 0 and not next(one.contacts) and #one.order == 0, "The own phone has nothing to do with it")
assert(one.payphone.text == "Anruf beendet")
local entry = log.list[#log.list]
assert(#log.list == 1 and entry.name == nora.characterName and entry.account == "Nora" and entry.number == nora.number)
assert(entry.dialled == emil.number and entry.reached == emil.characterName and entry.place == booth.name and entry.seconds >= 0)

-- Nobody can call back.
assert(ask(emil, "call 0"):find("error offline"))
assert(ask(emil, "ring 0"):find("error invalid"))

-- No answer, a rejection and everybody who cannot be reached cost nothing. The missed call is in the list.
ask(nora, "booth dial " .. emil.number)
sim.tick = sim.tick + 25 * 60
service:update()
assert(not nora.call and two.calls[1].missed and two.calls[1].number == "0")
ask(nora, "booth dial " .. emil.number)
ask(emil, "hang " .. two.call.key)
assert(not nora.call and not two.calls[1].missed and one.payphone.text == "Anruf abgelehnt")
assert(nora.economy.cash == cash - Terms.price and log.list[#log.list].seconds == -1)
refused(nora, "99", "invalid")
refused(nora, "1", "nobody")
refused(nora, nora.number, "offline")
refused(nora, "100000", "offline")
assert(ask(nora, "booth dial 12a"):find("booth refused invalid"))
assert(ask(nora, "booth dial 1234567"):find("booth refused invalid"))
assert(ask(nora, "booth steal 1"):find("booth refused invalid"))
emil.call = {}
refused(nora, emil.number, "busy")
emil.call = nil
put(nora, booth.x, booth.z + 4)
refused(nora, emil.number, "far")
at(nora, booth)

-- Without the money there is no call, also if it is gone by the time somebody answers, or if it cannot be saved.
purse(nora, Terms.price - 1)
refused(nora, emil.number, "coins")
purse(nora, Terms.price)
ask(nora, "booth dial " .. emil.number)
purse(nora, Terms.price - 1)
assert(ask(emil, "pick " .. two.call.key, nora):find("booth refused coins"))
assert(not nora.call and not emil.call and nora.economy.cash == Terms.price - 1 and not one.line and not two.line)
purse(nora, 10 * Terms.price)
ask(nora, "booth dial " .. emil.number)
f.store.failed = true
ask(emil, "pick " .. two.call.key)
f.store.failed = false
assert(not nora.call and not emil.call and nora.economy.cash == 10 * Terms.price)

-- The project lead can set the price, also to nothing.
Terms.price = 0
ask(nora, "booth dial " .. emil.number)
ask(emil, "pick " .. two.call.key)
assert(one.line and nora.economy.cash == 1000)
ask(nora, "hang " .. one.call.key)
Terms.price = 100

-- One person at a time. The next telephone is free.
ask(nora, "booth dial " .. emil.number)
at(mia, booth)
refused(mia, emil.number, "taken")
at(mia, far)
refused(mia, emil.number, "busy")
ask(nora, "hang " .. one.call.key)
ask(mia, "booth dial " .. emil.number)
assert(mia.call)
ask(mia, "hang " .. three.call.key)

-- The call ends with whoever walks away, falls, is bound or leaves, and with a booth that a car takes along.
local function talk()
    at(nora, booth)
    purse(nora, 1000)
    assert(not nora.call and not emil.call)
    ask(nora, "booth dial " .. emil.number)
    ask(emil, "pick " .. two.call.key)
    assert(one.line and two.line)
    service:update()
    assert(nora.call, "The call goes on")
end
local function over(what)
    service:update()
    assert(not nora.call and not emil.call and not one.line and not two.line and not two.call, what)
end
talk()
put(nora, booth.x, booth.z + 1.8)
service:update()
assert(nora.call, "The cord reaches a little further")
put(nora, booth.x, booth.z + 2.2)
over("walked away")
talk()
nora.state.cuffs = true
over("cuffed")
assert(ask(nora, "booth dial " .. emil.number):find("cuffed"))
nora.state.cuffs = nil
talk()
nora.state.ragdoll = true
over("fell")
nora.state.ragdoll = nil
talk()
sim.world.open[booth.id] = true
over("knocked over")
refused(nora, emil.number, "far")
sim.world.open[booth.id] = nil
talk()
service:interrupt(nora)
over("unconscious")
talk()
service:interrupt(emil)
over("the other side is gone")

-- Whoever leaves between the ring and the answer does not pay.
ask(nora, "booth dial " .. emil.number)
local key, before = two.call.key, nora.economy.cash
put(nora, booth.x, booth.z + 9)
ask(emil, "pick " .. key)
assert(not nora.call and not emil.call and nora.economy.cash == before)

-- The person who is called can turn off all booths at once. A single block holds from there as well.
at(nora, booth)
ask(emil, "booth allow 0")
assert(two.boothless and not next(two.contacts))
refused(nora, emil.number, "offline")
ask(emil, "booth allow 1")
assert(not two.boothless)
ask(emil, "block " .. nora.number .. " 1")
refused(nora, emil.number, "offline")
at(mia, booth)
ask(mia, "booth dial " .. emil.number)
assert(mia.call, "The block is for one person")
ask(mia, "hang " .. three.call.key)
ask(emil, "block " .. nora.number .. " 0")
assert(ask(emil, "booth allow 2"):find("invalid"))

-- An emergency call is free and works without any money. Only whoever answers learns the place, and never the name.
put(mia, home.x, home.z)
shift(emil, 1, sim.world.jobs)
shift(mia, 1, sim.world.jobs)
ask(emil, "desk 1")
assert(two.hotline)
at(nora, booth)
purse(nora, 0)
refused(nora, mia.number, "coins")
ask(nora, "booth dial 1")
assert(one.call.contact.name == "Polizei" and two.call.contact.name == "Telefonzelle" and not two.call.spot)
ask(mia, "desk 1")
from = #f.sent
ask(emil, "pick " .. two.call.key)
assert(one.line and nora.economy.cash == 0)
assert(two.call.spot.name == booth.name and two.call.spot.x == math.floor(booth.x + 0.5))
assert(two.alert.title == "Telefonzelle" and two.alert.detail == booth.name and #two.cases == 0 and #three.cases == 0)
for i = from + 1, #f.sent do
    local text = f.sent[i][2]
    assert(f.sent[i][1] ~= mia.id or not text:find(booth.name, 1, true), "Colleagues do not see the place")
    assert(f.sent[i][1] ~= emil.id or not text:find(nora.number, 1, true) and not text:find("Nora", 1, true), text)
end
ask(nora, "hang " .. one.call.key)
assert(two.calls[1].number == "0" and #two.contacts[nora.number].history == 0)
entry = log.list[#log.list]
assert(entry.dialled == "1" and entry.reached == emil.characterName and entry.name == nora.characterName)

-- The call list in the files of the police tells nothing either.
shift(mia, 5, sim.world.jobs)
service.records.units:update()
local rows = 0
for row in assert(ask(mia, "file calls " .. emil.number):match("file calls\n%d+\n(.+)")):gmatch("[^\n]+") do
    if row:find("Telefonzelle") then
        rows = rows + 1
        assert(row:find("^0 0 [01] %-?%d+ %d+ Telefonzelle$"), row)
    end
end
assert(rows > 3, "The list shows calls from booths")

-- Before the immigration is over nobody has a number, and a telephone at the airport does not change that.
local guest, four = f:join(4, "Ada", true)
put(guest, 81.06, 13073.29 + 1.1)
assert(not guest.phone and ask(guest, "booth dial " .. emil.number) == "" and not guest.call and not four.call)

-- The project lead reads the log, and only they do.
local function ledger(p, before)
    service.treasury:receive(p, "phones" .. (before and " " .. before or ""))
    return f.inbox[p.id].money.pages.phones
end
local page = ledger(mia)
assert(#page.items == #log.list and page.items[1].name == nora.characterName and page.items[1].dialled == "1")
assert(page.items[1].account == "Nora" and page.items[1].reached == emil.characterName and page.items[#page.items].id == 1)
assert(not ask(nora, "admin money phones"):find("money phones"), "Nobody else may ask for it")
print("Public telephones pass")
