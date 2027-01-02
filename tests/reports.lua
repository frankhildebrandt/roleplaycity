local Codec = require("games.linden.economy.codec")
local Fixture = require("tests.economy.fixture")
local Gravity = require("games.linden.gravity")
local Kit = require("tests.luggage")
local Incidents = require("games.linden.reports.incidents")
local Recovery = require("games.linden.economy.recovery")
local Scene = require("games.linden.reports.scene")
-- What the team reads about attacks, collapses and things that changed hands.
local f = Fixture.new()
local sim, exchange = f.sim, f.sim.service
local p, q, r = f:join(1, "Nora"), f:join(2, "Emil"), f:join(3, "Mika")
local events = {}
-- No exchange without a gateway writes a report.
exchange.reports:attack(p, q, {id = "knife"})
assert(not q.harm)
exchange.journal = {post = function(_, event) events[#events + 1] = event end}

local function place(player, x, z)
    player.x, player.z = x, z
    sim.interest:update(player)
end
place(p, -108, 80)
place(q, -108, 78)
place(r, -108, 77)

local function pass(seconds)
    sim.tick = sim.tick + seconds * 60
    exchange.reports:update()
end

local function take()
    local event = table.remove(events, 1)
    assert(event and #events == 0, "Expected one report")
    return event
end

-- A fight is one report with both directions, however many blows it takes.
for _ = 1, 20 do
    exchange.reports:attack(p, q, {id = "knife"})
    pass(1)
end
exchange.reports:attack(q, p, {id = "bat"})
exchange.reports:attack(p, r, {id = "knife"})
pass(Incidents.rest - 1)
assert(#events == 0)
pass(1)
local event = take()
assert(event.kind == "suspicion" and #event.blows == 3 and event.seconds == 20)
assert(event.place:find("^Lindenholm · ") and event.x == -108 and event.z == 78)
local blow = event.blows[1]
assert(blow.by.account == "Nora" and blow.of.account == "Emil" and blow.hits == 20 and not blow.down and not blow.speed)
assert(math.abs(blow.distance - 2) < 0.2 and blow.means ~= "")

-- A fight without a pause still reaches the team in time.
for _ = 1, 10 do
    exchange.reports:attack(p, q, {id = "knife"})
    pass(Incidents.longest / 10)
end
assert(take().blows[1].hits == 10)

-- A collapse names who caused it and marks the blow.
exchange.reports:attack(p, q, {id = "pistol"})
Recovery.asleep(exchange, q, "wound")
event = take()
assert(event.kind == "collapse" and event.reason == "wound" and event.culprit.account == "Nora" and event.person.figure == q.characterName)
assert(event.means and math.abs(event.culprit.distance - 2) < 0.2)
pass(Incidents.rest)
assert(take().blows[1].down)
exchange.reports:death(q, "consent")
event = take()
assert(event.kind == "death" and event.reason == "consent" and event.culprit.account == "Nora")
Recovery.asleep(exchange, r, "hunger")
event = take()
assert(event.reason == "hunger" and not event.culprit and not event.means)

-- Vehicles: a nudge is no case, speed, several victims or several hits are. Nobody is named without a driver.
local function reset(player)
    player.state.ragdoll, player.state.impact, player.down, player.faint = nil, nil, nil, nil
    player.state.activity, player.state.remaining, player.state.device = nil, nil, nil
end
local car = {driver = p.id, speed = 5, vx = 0, vz = -5, spec = {name = "Kombi"}}
local function hit(player, speed)
    reset(player)
    car.speed, car.vz = speed, -speed
    assert(Gravity.strike(sim.world, player, 0, -speed, car))
end
hit(q, 5)
pass(Incidents.rest)
assert(#events == 0)
hit(q, 15)
pass(Incidents.rest)
event = take()
assert(event.blows[1].speed == 54 and event.blows[1].means == "Kombi" and event.blows[1].hits == 1)
hit(q, 5)
hit(r, 5)
pass(Incidents.rest)
assert(#take().blows == 2)
for _ = 1, 3 do hit(q, 5) end
pass(Incidents.rest)
assert(take().blows[1].hits == 3)
car.driver = nil
hit(q, 30)
pass(Incidents.rest)
assert(#events == 0)

-- The server ends with an open case.
exchange.reports:attack(p, q, {id = "knife"})
exchange.reports:flush()
assert(take().kind == "suspicion")

-- A robbery: everything that was moved, down to the innermost bag, with numbers and cash.
local bag = Kit.fill("suitcase", {shopping = 1, water = 3})
for _, thing in pairs(bag.slots) do if thing.slots then thing.slots[1] = Kit.fill("pocket", {knife = 1}).slots[1] end end
exchange.reports:transfer({deed = "robbery", by = p, of = q, taken = {
    {kind = "item", good = "pistol", amount = 1, serial = "LH-104"},
    {kind = "cash", amount = 12345, serial = ""},
    {kind = "bag", good = "suitcase", amount = 1, content = Codec.encode(bag), serial = ""},
}})
event = take()
assert(event.kind == "transfer" and event.deed == "robbery" and event.culprit.account == "Nora" and event.person.account == "Emil")
assert(#event.given == 0 and event.taken[1].serial == "LH-104" and event.taken[2].name:find("123,45", 1, true))
local depths = {}
for _, item in ipairs(event.taken) do
    assert(item.name ~= "Gegenstand")
    depths[#depths + 1] = (item.depth or 0) .. "x" .. item.count
end
table.sort(depths)
assert(table.concat(depths, " ") == "0x1 0x1 0x1 1x1 1x1 1x1 1x1 2x1", table.concat(depths, " "))

-- Something slipped goes the other way. A failed attempt says so and moves nothing.
exchange.reports:transfer({deed = "slip", by = p, of = q, given = {{kind = "item", good = "water", amount = 2, serial = ""}}})
event = take()
assert(event.deed == "slip" and #event.taken == 0 and event.given[1].count == 2 and not event.reason)
exchange.reports:transfer({deed = "robbery", by = p, of = q, failed = "far"})
event = take()
assert(event.reason == "far" and #event.taken == 0 and #event.given == 0)

-- A broken report stays in the log of the server.
local stderr, log = io.stderr, {}
io.stderr = {write = function(_, text) log[#log + 1] = text end}
exchange.reports:transfer({deed = "robbery"})
io.stderr = stderr
assert(#log > 0 and #events == 0)

-- Heights count: somebody a few storeys up is not close.
local ground = sim.world.groundHeight
function sim.world.groundHeight(player, x, z) return ground(player, x, z) + (player == q and 30 or 0) end
place(q, p.x, p.z)
assert(Scene.distance(sim.world, p, q) > 29)
assert(#Scene.around(sim, p, 25) == 1)
sim.world.groundHeight = ground
assert(#Scene.around(sim, p, 25) == 2)
