-- A new amount counts from the next moment on, without a restart: parcels, towing, transfers, fines, rent and new figures.
local Condition = require("games.linden.replication.condition")
local Errands = require("tests.errands.scene")
local Garages = require("games.linden.ownership.garages")
local Impound = require("games.linden.ownership.impound")
local Lots = require("games.linden.berth.lots")
local Money = require("games.linden.economy.money")
local Offences = require("games.linden.records.offences")
local Order = require("games.linden.ownership.order")
local Ownership = require("games.linden.ownership.service")
local Rent = require("games.linden.tenancy.rent")
local Road = require("games.linden.ownership.road")
local Scene = require("tests.treasury.rates_scene")
local Stock = require("games.linden.klint.homes.stock")
local Transfer = require("games.linden.berth.transfer")
local Tuning = require("games.linden.vehicles.tuning")
local shift = require("tests.shift")
local s = Scene.new()
local f, world = s.f, s.sim.world
local cem, chief = s:join(2, "Cem"), s:join(3, "Mira")

-- The sum leaves the account of the figure and lies in the till of the city.
local function pays(action, cents)
    local bank, till = cem.economy.bank, s:city().balance
    f:action(cem, action, "paid")
    assert(cem.economy.bank == bank - cents and s:city().balance == till + cents, action)
end

-- A parcel that is already on the way brings the new pay, and the board hands out more of them.
local errands = setmetatable({f = f}, Errands)
errands:board(cem)
errands:ask(cem, "look", "offers 3 ")
errands:take(cem, "kcpd", "taken kcpd")
s:ask("set parcel 3600 5000", "done")
s:ask("set parcels 3 5", "done")
errands:ask(cem, "look", "offers 4 ")
errands:visit(cem, "kcpd")
local cash = cem.economy.cash
errands:ask(cem, "deliver", "paid kcpd 1 5000")
assert(cem.economy.cash == cash + 5000 and s:balanced().parcels[1] == 5000)

-- A car in the yard: the old price is refused, the new one gets it back.
local deed = world.deeds:issue("Cem:0", 2, Tuning.stock, Condition.new, "osttor")
Road.bring(world, deed, assert(Road.room(world, Garages.osttor, 2)))
Ownership.tow(s.service, deed, "parken", false)
cem.x, cem.z = Impound.x, Impound.z

-- A payment screen of the client that is open while the price changes.
local inbox = f.inbox[cem.id]
local function screen(open, ...)
    local order = Order[open]({send = function(_, text) if text ~= "econ view" then f:send(cem, text) end end}, inbox, ...)
    order.waiting = nil
    return order
end
local function press(order)
    inbox.economy = {state = cem.economy}
    order:pay()
    order:sync()
    order.waiting = nil
end
local order = screen("redeem", inbox.cars:find(deed.plate))
s:ask("set tow.parken 8000 9500", "done")
press(order)
assert(not order.done and order.note:find("Preis") and order.fee == 9500)
local bank = cem.economy.bank

-- A price that was too high and falls is there with the next press.
cem.economy.bank = 9000
press(order)
assert(order.note:find("reicht nicht") and order.fee == 9500)
s:ask("set tow.parken 9500 8500", "done")
press(order)
assert(not order.done and order.note:find("Preis") and order.fee == 8500 and deed.impound)
cem.economy.bank = bank
s:ask("set tow.parken 8500 9500", "done")
press(order)
press(order)
assert(order.done and cem.economy.bank == bank - 9500 and not deed.impound)

-- Berth takes its new basic price for the same way.
Road.store(world, deed, "osttor")
Ownership.tell(s.service, cem)
local before = Transfer.quote(Garages.osttor, Lots.civic)
s:ask("set haul.base 1500 2500", "done")
f:action(cem, ("haul civic %d %s"):format(before, deed.plate), "changed")
order = screen("haul", inbox.cars:find(deed.plate), Lots.civic)
assert(order.fee == before + 1000)
s:ask("set haul.base 2500 2000", "done")
press(order)
assert(not order.done and order.fee == before + 500)
pays(order.request, before + 500)

-- A notice keeps the fine of its day, the next one has the new one.
shift(chief, 5)
s.service.records.units:update()
local tickets = s.service.records.tickets
local function ticket()
    f:send(chief, "file ticket " .. cem.number .. " 0 tempo:1")
    return tickets.list[#tickets.list]
end
local old = ticket()
s:ask("set fine.tempo 9000 12000", "done")
local new = ticket()
assert(old ~= new and old.cents == 9000 and new.cents == 12000)
pays("fine " .. old.id, 9000)
pays("fine " .. new.id, 12000)
f:action(cem, "fine " .. new.id, "settled")

-- However high the amounts are, an account can hold what a notice asks for.
local counts = {}
for id in pairs(Offences.byID) do counts[id] = 9 end
local usual = Offences.total(counts)
assert(usual < Money.limit)
for id, offence in pairs(Offences.byID) do counts[id], offence.cents = 9, offence.cents * 20 end
assert(Offences.total(counts) == Money.limit)
for _, offence in pairs(Offences.byID) do offence.cents = offence.cents / 20 end
assert(Offences.total(counts) == usual)

-- Only a fee of the yard sends the list of the cars again.
local function lists(request)
    local count = 0
    for _, text in ipairs(s:heard(cem, function() s:ask(request, "done") end)) do
        if text:find("^cars list") then count = count + 1 end
    end
    return count
end
assert(lists("set tow.parken 9500 9600") == 1 and lists("undo " .. #s.service.treasury.settings.log.list) == 1)
assert(lists("set parcel 5000 5100") == 0)

-- The next month of a flat costs what the city asks for now.
local flat
for _, building in ipairs(Stock.all()) do
    for _, unit in ipairs(building.units) do if unit.category == "mittel" then flat = unit end end
end
world.leases:sign("Cem:0", flat, Scene.now)
before = Rent.quote(flat)
s:ask("set rent.basic 6000 9000", "done")
s:ask("set rent.mittel 800 1200", "done")
f:action(cem, ("home %d extend %s"):format(before, flat.id), "changed")
local cents = Rent.quote(flat)
assert(math.abs(cents - 9000 - flat.area * 1200) <= Rent.step / 2 and cents > before)
pays(("home %d extend %s"):format(cents, flat.id), cents)

-- Only figures that come into being from now on get the new welcome, and the books know where it came from.
local welcome = s:balanced().welcome[1]
assert(welcome == 3 * (Money.cash + Money.bank))
s:ask("set welcome.cash 50000 70000", "done")
s:ask("set welcome.bank 500000 0 sure", "done")
local otto = s:join(4, "Otto")
assert(otto.economy.cash == 70000 and otto.economy.bank == 0)
assert(s:balanced().welcome[1] == welcome + 70000)

-- Who was here before gets nothing again after a new login.
local sum = cem.economy.cash + cem.economy.bank
s.sim:leave(cem.id)
local from = #f.sent
cem = s:join(2, "Cem")
assert(cem.economy.cash + cem.economy.bank == sum and s:balanced().welcome[1] == welcome + 70000)

-- A client that has just started hears the amounts before the list of its cars, which takes the fee of the yard from them.
local heard = {}
for i = from + 1, #f.sent do
    local kind = f.sent[i][1] == cem.id and f.sent[i][2]:match("^%l+")
    if kind then heard[kind] = heard[kind] or i end
end
assert(heard.rates < heard.cars)
