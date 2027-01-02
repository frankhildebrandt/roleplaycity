local Protocol = require("engine.protocol")
local Rescue = require("games.linden.tickets.rescue")
local Tickets = require("games.linden.tickets")
-- Whoever is stuck gets back to where they walked a moment ago, once for each ticket, and the team reads about it.
local f, p, _, server = require("tests.admin.fixture")()
local sim, events, said, now = f.sim, {}, nil, 100
local service = Tickets.new({post = function(_, event) events[#events + 1] = event end})
server.tickets = service
server.host = {send = function(_, _, _, _, data) said = data end}
local clockNow = clock.now
clock.now = function() return now end
sim:step()

local function place(x, z)
    p.x, p.z = x, z
    sim.interest:update(p)
end
-- A walk along a clear street, northwards from here.
local street = {x = -108, z = 80}
local function walk()
    p.trail = nil
    for i = 0, 20 do
        place(street.x, street.z - i)
        Rescue.follow(p)
    end
end
local function free(expected)
    said, p.rescue = nil, now + 10
    server:receive(p.id, Protocol.events, "ticket free")
    assert(said == "ticket free " .. expected, said)
    local event = table.remove(events)
    assert(event.kind == "release" and event.person.account == p.name and event.reason == (expected ~= "done" and expected or nil))
    return event
end

-- Without a ticket there is no offer, and each one allows a single attempt.
server:receive(p.id, Protocol.events, "ticket free")
assert(said == "ticket free late" and #events == 0)
walk()
assert(#p.trail == 11)
local event = free("done")
assert(p.x == street.x and math.abs(p.z - street.z) < 1 and not p.state.ragdoll)
assert(event.z == street.z - 20 and math.abs(event.person.distance - 20) < 1 and event.count == 1)
server:receive(p.id, Protocol.events, "ticket free")
assert(said == "ticket free late" and #events == 0)

-- The trail has an end, and nobody jumps back to where a journey began.
for i = 1, 60 do
    place(street.x, street.z - i)
    Rescue.follow(p)
end
assert(#p.trail == Rescue.most)
place(street.x, street.z + 200)
Rescue.follow(p)
assert(#p.trail == 1)
assert(free("none").count == 2 and p.z == street.z + 200)

-- Cuffs, an unconscious rest and a car end the trail for good.
for _, state in ipairs({"cuffs", "car", "depth"}) do
    walk()
    p.state[state] = 1
    Rescue.follow(p)
    p.state[state] = nil
    Rescue.follow(p)
    assert(#p.trail == 1, state)
    local z = p.z
    free("none")
    assert(p.z == z, "Nobody leaves a cell this way")
end
walk()
p.state.cuffs = 1
free("busy")
p.state.cuffs = nil
p.economy.rest = 30
free("busy")
p.economy.rest = 0

-- Nobody escapes from a fight.
walk()
local q = f:join(2, "Emil")
sim.service.journal = {post = function() end}
sim.service.reports:attack(q, p, {id = "knife"})
free("fight")
assert(p.z == street.z - 20)
sim.tick = sim.tick + Rescue.peace * 60
free("done")

-- A control separates two places, even if somebody walked through it.
local Arrivals = require("games.linden.klint.airport.arrivals")
local zone = Arrivals.zone
walk()
Arrivals.zone = function(_, z) return z > street.z - 10 and "secure" or nil end
free("done")
assert(p.z < street.z - 9, "Nobody gets back behind a control")
Arrivals.zone, clock.now = zone, clockNow
