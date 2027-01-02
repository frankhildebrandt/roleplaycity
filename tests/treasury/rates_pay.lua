-- Changes in the middle of a half hour on duty: each second counts at the pay of that second, the half hour is paid exactly
-- once at the amounts of the pay day, and an empty till of the city defers what the minimum does not cover.
local Money = require("games.linden.economy.money")
local Payroll = require("games.linden.jobs.payroll")
local Scene = require("tests.treasury.rates_scene")
local s = Scene.new()
local cem, rank = s:join(2, "Cem"), s.sim.world.jobs.ranks[13]
local half = Money.interval
s:hire(cem, rank)
s:grant(200000)

-- The lead changes the rank in the job app.
local function pay(cents)
    local request = "jobs rank %d %d %d\tMechaniker\t%d\t3\tduty,doors,cars"
    s.f:send(s.lead, request:format(rank.job.id, rank.job.revision, rank.id, cents))
    assert(rank.pay == cents and cem.rank == rank and cem.state.duty)
end

-- Time passes without hunger. Returns what reached the account, and each pay day that Cem heard of.
local function work(seconds)
    local bank, days = cem.economy.bank, {}
    cem.economy.hunger, cem.economy.thirst = 0, 0
    for _, text in ipairs(s:heard(cem, function() s.f:advance(seconds) end)) do
        days[#days + 1] = text:match("^econ salary (.+)$")
    end
    return cem.economy.bank - bank, days
end

local function paid(seconds, basic, wage)
    local sum, days = work(seconds)
    assert(sum == basic + wage and #days == 1 and days[1] == basic .. " " .. wage, tostring(days[1]) .. ", " .. sum)
end

local function idle(seconds)
    local sum, days = work(seconds)
    assert(sum == 0 and #days == 0)
end

local function due()
    local wage = s:city().wages.Cem
    return wage and wage.sum or 0
end

-- Basic pay, rank and minimum change along the way. None of that pays anything by itself or starts the half hour again.
pay(10007)
for second = 1, 3 do
    idle(1)
    assert(due() == second * 10007)
end
idle(597)
pay(27013)
assert(due() == 600 * 10007)
idle(1)
assert(due() == 600 * 10007 + 27013)
idle(599)
s:ask("set basic 10000 13000", "done")
s:ask("set minimum 10000 15000", "done")
idle(599)
local earned, till = 600 * 10007 + 1200 * 27013, s:city().balance
local wage = math.floor(earned / half)
paid(1, 13000, wage)
assert(due() == earned % half and due() > 0 and s:city().balance == till - wage)
local line = s:page("book")[2]
assert(line[3] == tostring(-wage) and line[5] == "Cem West" and line[6] == "Lohn")

-- The next one is due exactly half an hour later, with the fraction of a cent from before.
idle(half - 1)
earned = earned % half + half * 27013
paid(1, 13000, math.floor(earned / half))
assert(due() == earned % half and not s:balanced().minimum)
assert(s:balanced().basic[1] == 4 * 13000, "Ada and Cem had two pay days each")

-- An empty till pays the minimum, which comes into being. The rest stays due and the overview says how much is missing.
local function short(cents)
    local city, alert = s:row("city"), s:row("alert", "city")
    assert(tonumber(city[2]) == s:city().balance and tonumber(city[3]) == Payroll.owed(s:city()))
    assert(cents == 0 and not alert or tonumber(alert[2]) == cents, "The shortfall is wrong")
end
s:grant(-s:city().balance)
pay(27000)
local rest = due()
paid(half, 13000, 15000)
assert(due() == rest + half * 12000 and s:balanced().minimum[1] == 15000)
short(12000)

-- A minimum from the middle of the half hour counts on the pay day. What the city still has goes first.
idle(half / 2)
s:ask("set minimum 15000 20000", "done")
s:grant(5000)
short(12000 + 13500 - 5000)
paid(half / 2, 13000, 20000)
assert(due() == rest + half * 19000 and s:city().balance == 0 and s:balanced().minimum[1] == 15000 + 15000)
short(19000)

-- Without a minimum everything waits, only the basic pay comes.
s:ask("set minimum 20000 0 sure", "done")
paid(half, 13000, 0)
assert(due() == rest + half * 46000 and s:balanced().minimum[1] == 30000)

-- Once the city has money again it pays everything that is due, also to somebody off duty, and nothing twice.
cem.state.duty = nil
s:grant(50000)
short(0)
paid(half, 13000, 46000)
assert(due() == rest and s:city().balance == 4000)
paid(half, 13000, 0)

-- The minimum never gives more than somebody has earned.
s:grant(-4000)
s:ask("set minimum 0 1000000 sure", "done")
s:work(cem, rank)
idle(100)
cem.state.duty = nil
paid(half - 100, 13000, 1500)
assert(due() == rest and s:balanced().minimum[1] == 31500)
s:balanced()
