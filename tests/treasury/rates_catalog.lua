-- Each amount of the list is the very number the game counts with, stays within its bounds and fits into one request.
local Economy = require("games.linden.economy.record")
local Impound = require("games.linden.ownership.impound")
local Money = require("games.linden.economy.money")
local Offences = require("games.linden.records.offences")
local Protocol = require("engine.protocol")
local Rates = require("games.linden.treasury.rates")
local Record = require("games.linden.accounts.record")
local Phones = require("games.linden.payphone.terms")
local Rent = require("games.linden.tenancy.rent")
local Scene = require("tests.treasury.rates_scene")
local Stock = require("games.linden.klint.homes.stock")
local Tax = require("games.linden.treasury.tax")
local Terms = require("games.linden.errands.terms")
local Transfer = require("games.linden.berth.transfer")
local Units = require("games.linden.tenancy.units")

-- What the game works out with an amount. Ten metres of a flat, and ways without and with the ferry.
local here, far, over = {x = 0, z = 0}, {x = 2000, z = 0}, {x = 0, z = 20000}
local function haul(to) return (Transfer.quote(here, to)) end
local function flat(category) return Rent.quote({area = 10, category = category}) - Rent.quote({area = 0}) end
local reads = {
    basic = function() return Money.salary end,
    ["welcome.cash"] = function() return Economy.new().cash end,
    ["welcome.bank"] = function() return Economy.new().bank end,
    parcel = function() return Terms.pay end,
    parcels = function() return Terms.most end,
    phone = function() return Phones.cost("3") end,
    minimum = function() return Tax.minimum end,
    tax = function() return Tax.sales end,
    ["haul.base"] = function() return haul(here) end,
    ["haul.far"] = function() return (haul(far) - haul(here)) / 2 end,
    ["haul.ferry"] = function() return haul(over) - haul(here) - 20 * Rates.value(Rates.byID["haul.far"]) end,
    ["rent.basic"] = function() return Rent.quote({area = 0}) end,
}
for _, category in ipairs({"slum", "arm", "mittel", "gehoben", "reich", "garage", "container"}) do
    reads["rent." .. category] = function() return flat(category) / 10 end
end
for _, reason in ipairs(Impound.reasons) do
    reads["tow." .. reason.id] = function() return Impound.reasons[reason.id].fee end
end
for id in pairs(Offences.byID) do
    reads["fine." .. id] = function() return (Offences.total({[id] = 1}, 0)) end
end

-- Give all of them another value first, so two that share a field or two that are mixed up show.
Rates.reset()
local number, places = 0, {}
for i, rate in ipairs(Rates.list) do
    assert(reads[rate.id] and rate.id:match("^[%w.]+$") and Rates.byID[rate.id] == rate, rate.id)
    assert(#rate.title > 0 and #rate.group > 0 and Rates.value(rate) == rate.default, rate.id)
    places[rate.place] = places[rate.place] or {}
    assert(not places[rate.place][rate.field], rate.id .. " shares its field")
    places[rate.place][rate.field], number = true, number + 1
    local wanted = rate.unit == "cents" and math.min(rate.most, 500 * i) or rate.most - 1
    assert(Rates.apply(rate.id, wanted) and Rates.value(rate) == wanted, rate.id)
end
for i, rate in ipairs(Rates.list) do
    local wanted = rate.unit == "cents" and math.min(rate.most, 500 * i) or rate.most - 1
    assert(reads[rate.id]() == wanted, ("The game counts with %s for %s"):format(reads[rate.id](), rate.id))
end
for id in pairs(reads) do
    assert(Rates.byID[id], id .. " cannot be set")
    number = number - 1
end
assert(number == 0)

-- No flat, garage or container falls back on the price of another category, and the cash book has room for its name.
for _, houses in ipairs({Stock.all(), Units.stores}) do
    for _, building in ipairs(houses) do
        for _, unit in ipairs(building.units) do
            assert(Rates.byID["rent." .. unit.category] and #("Miete " .. unit.id) <= Record.text, unit.id)
        end
    end
end

-- Both bounds count, and nothing beyond them or in between two cents.
for _, rate in ipairs(Rates.list) do
    assert(rate.least >= 0 and rate.least < rate.most and Rates.apply(rate.id, rate.least) and Rates.apply(rate.id, rate.most))
    for _, bad in ipairs({rate.least - 1, rate.most + 1, rate.least + 0.5, -1, 0/0, 1/0, tostring(rate.most), {}}) do
        assert(not Rates.apply(rate.id, bad), rate.id)
    end
    assert(not Rates.apply(rate.id) and Rates.value(rate) == rate.most, rate.id)
end
assert(not Rates.apply("nothing", 5) and not Rates.apply("", 5))
Rates.reset()
for _, rate in ipairs(Rates.list) do assert(Rates.value(rate) == rate.default) end
assert(not Rates.far(100, 200) and Rates.far(100, 201) and not Rates.far(100, 50) and Rates.far(100, 49))
assert(Rates.far(0, 1) and Rates.far(1, 0))

-- The server drops a longer request unread. The longest one about each amount still gets its answer.
local s = Scene.new()
local head = "app admin money undo "
local function pad(size) return head .. ("0"):rep(size - #head) end
local function answers(text)
    return #s:heard(s.lead, function()
        s.sim.tick = s.sim.tick + 15
        s.server:receive(s.lead.id, Protocol.events, text)
    end) > 0
end
assert(answers(pad(66)) and not answers(pad(67)))
local longest = 0
for _, rate in ipairs(Rates.list) do
    Rates.apply(rate.id, rate.most)
    local request = ("set %s %d %d sure"):format(rate.id, rate.most, rate.most)
    longest = math.max(longest, #("app admin money " .. request))
    s:ask(request, "same")
end
assert(longest <= 66)
Rates.reset()
print(("rates %d amounts, the longest request has %d of 66 bytes"):format(#Rates.list, longest))
