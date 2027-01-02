-- Nobody dies without consent or the permadeath flag, and what a death leaves behind.
local Characters = require("games.linden.character.service")
local Dealers = require("games.linden.ownership.dealers")
local Economy = require("games.linden.economy.record")
local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Lineage = require("games.linden.character.lineage")
local Needs = require("games.linden.economy.needs")
local Scene = require("tests.fate.scene")
local Wounds = require("games.linden.combat.wounds")
local s = Scene.new()
local p, q, boss, f, sim = s.helper, s.patient, s.boss, s.f, s.sim
local function inbox() return f.inbox[2] end

local function alive(player)
    return not player.dead and player.economy.rest == 0 and not player.state.ragdoll
end

-- Without either of them every attack ends with waking up.
for _ = 1, 3 do
    s:shoot(q)
    assert(not q.faint.doomed)
    f:advance(Needs.rescue)
    assert(alive(q) and q.wounds == Wounds.severe)
end

-- Only somebody unconscious can decide it, only for the own figure, and only with a second answer.
s:consent(q)
assert(alive(q))
s:shoot(q)
s:fate(p, "end ask")
s:consent(p)
s:consent(boss)
assert(not q.dead and alive(p) and alive(boss))
s:fate(q, "end yes")
assert(not q.dead and s:heard(q, "fate") == "failed", "One answer is not enough")
sim.tick = sim.tick + 60
s:fate(q, "end yes")
assert(not q.dead, "A refused answer must not open a question")
s:fate(q, "end ask")
s:fate(q, "end yes")
assert(not q.dead and s:heard(q, "fate") == "failed", "A double click must not decide")
sim.tick = sim.tick + 60
s:fate(q, "end yes")
assert(not q.dead, "An answer uses up its question")
s:fate(q, "end ask")
sim.tick = sim.tick + 61 * 60
s:fate(q, "end yes")
assert(not q.dead, "The question has expired")
s:fate(q, "end ask")
s:fate(q, "end no")
sim.tick = sim.tick + 120
local rest = q.economy.rest
s:fate(q, "end yes")
assert(not q.dead and q.economy.rest == rest, "A cancelled question changes nothing")
-- A question of the last unconsciousness does not count for the next one.
s:fate(q, "end ask")
f:advance(Needs.rescue)
assert(alive(q))
s:shoot(q)
sim.tick = sim.tick + 120
s:fate(q, "end yes")
assert(not q.dead)
f:advance(Needs.rescue)

-- Under the flag the player knows it, and only an injury is dangerous.
s:flag(q)
assert(s:heard(q, "fate") == "flag 1" and inbox().permadeath)
q.economy.thirst = Needs.thirst - 1
f:advance(1)
assert(q.faint.cause == "hunger" and q.faint.served and not q.faint.doomed)
f:advance(Needs.rescue)
assert(alive(q))
q.economy.effect, q.economy.remaining, q.economy.risk = "haze", 100, 1
f:advance(1)
assert(q.faint.cause == "overdose" and not q.faint.doomed)
f:advance(Needs.rescue)
assert(alive(q))

-- Without the clinic it has no effect, also not with a doctor who lies unconscious.
p.state.duty = nil
s:shoot(q)
assert(not q.faint.doomed)
f:advance(Needs.recovery)
assert(alive(q))
p.state.duty, p.economy.rest = 8, 20
s:shoot(q)
assert(not q.faint.doomed)
f:advance(Needs.recovery)
assert(alive(q) and alive(p))

-- A rescue in time prevents the death, also one that is still going on at the last moment.
local function doom()
    q.wounds, q.injury = nil, nil
    s:shoot(q)
    assert(q.faint.doomed and q.economy.rest == Needs.rescue and inbox().doomed and not inbox().rise)
end
doom()
f:advance(Needs.recovery + 5)
s:send(q, "rise")
assert(q.economy.rest > 0, "Nobody gets up alone under the flag")
p.economy.pocket = Kit.fill("pocket", {defi = 1})
s:place(1)
s:treat("defi")
assert(alive(q) and q.wounds == Wounds.severe)
assert(not f.store:read("Emil"):find("doomed", 1, true), "The rescue is not in the profile")
doom()
s:wait(3)
s:place(1)
s:send(p, "do defi 2")
s:run(8.1)
assert(alive(q))
-- An interrupted one does not.
doom()
s:wait(3)
s:place(1)
s:send(p, "do defi 2")
s:run(4)
assert(not q.dead and q.economy.rest == 1)
require("games.linden.aid").stop(sim.service, p, "moved")
-- A flag that is taken back in time saves as well, and the usual rules hold again.
s:lift(q)
assert(not q.faint.doomed and s:heard(q, "fate") == "flag 0" and not inbox().permadeath and inbox().rise and not inbox().doomed)
f:advance(1)
assert(alive(q))
-- A flag that comes during an unconsciousness counts for the next one.
s:shoot(q)
s:flag(q)
assert(not q.faint.doomed)
f:advance(Needs.rescue)
assert(alive(q))

-- A full disk never leaves half a death.
doom()
s:wait(1)
f.store.failed = true
f:advance(5)
assert(not q.dead and q.economy.rest == 1)
f.store.failed = nil

-- The estate: money, things, cars with lent and borrowed keys, a job and a contact.
local deeds, jobs = sim.world.deeds, sim.service.jobs
local figure, number = Lineage.figure(q), q.number
local function issue(owner) return deeds:issue(owner, 1, "-", Dealers.condition(Dealers[1]), Dealers[1].id) end
local own, other = issue(figure), issue(Lineage.figure(p))
deeds:grant(own, Lineage.figure(p))
deeds:grant(other, figure)
for _, rank in ipairs({jobs.jobs.ranks[2], jobs.jobs.ranks[7]}) do
    jobs:assign(figure, rank, "Emil", {name = "Test", account = "-"})
end
assert(q.rank == jobs.jobs.ranks[2] and q.others[1] == jobs.jobs.ranks[7])
q.state.duty = q.rank:dress()
sim.service.directory:keep(p.phone, number, "Emil")
f:advance(1)
assert(q.dead and q.dead.cause == "wound" and q.economy.rest == 1 and inbox().dead and s:heard(q, "fate") == "dead")
assert(deeds.plates[own.plate].owner == figure and not next(own.keys) and not next(other.keys))
assert(#jobs.roster:ranks(figure) == 0 and not q.rank and #q.others == 0 and q.state.duty == 2, "The body keeps its uniform")
local entry = sim.service.fates.register:death(figure)
assert(entry.person == "Emil West" and entry.cause == "wound" and sim.service.directory.numbers[number].dead == entry)

-- Time has stopped, nothing wakes the dead and nobody settles it twice.
local count = #sim.service.fates.register.list
f:advance(Needs.rescue)
s:send(q, "rise")
s:consent(q)
s:place(1)
s:treat("look")
assert(s:last(p):match("^patient 2 0 %d 1 0 0 dead %d 0 0 %-$"), s:last(p))
s:send(p, "do defi 2")
assert(s:last(p) == "stop fine" and q.dead and q.economy.rest == 1 and #sim.service.fates.register.list == count)
assert(Characters.request(sim, q, "start 30 " .. Holdings.basic(q.state.look) .. " Emil Neu") == "denied")
assert(not sim.service:reach(p, number), "Nobody reaches the dead by phone")

-- The next figure: another number, the normal starting money, nothing of the old one, and the reset is still free.
q.resetGranted = true
q.economy.bank = 987654321
sim.tick = sim.tick + 10
f.inbox[2] = sim.game.inbox.new()
local bookings = q.economy.revision
assert(Characters.request(sim, q, "depart") == "departed")
q = sim.players[2]
assert(not q.created and not q.dead and not q.phone and Lineage.figure(q) == "Emil:1" and not q.resetUsed)
assert(not Characters.packet(q, "ready"):find("West"))
assert(q.economy.revision > bookings, "A sale before the death must still count as paid")
sim.tick = sim.tick + 10
assert(Characters.request(sim, q, "depart") == "denied")
sim.tick = sim.tick + 10
assert(Characters.request(sim, q, "start 41 " .. Holdings.basic(q.state.look) .. " Mika Ost") == "saved")
q = sim.players[2]
s.patient = q
local normal = Economy.new()
assert(q.number ~= number and q.economy.bank == normal.bank and q.economy.cash == normal.cash and not q.resetUsed)
assert(#deeds:of(Lineage.figure(q)) == 0 and not next(q.keys) and not q.rank and not next(q.phone.contacts))
assert(sim.service.directory.numbers[number].figure == figure and sim.service.directory.figures[figure].name == "Emil West")
assert(alive(q) and not sim.service.fates.register:flag(Lineage.figure(q)), "A flag does not pass on")
s:shoot(q)
assert(not q.faint.doomed)
f:advance(Needs.rescue)

-- The reset still works afterwards. It takes the money and the cars along, but never those of the dead.
q.economy.bank, q.resetGranted = 12345, true
s:flag(q)
local car = issue(Lineage.figure(q))
sim.tick = sim.tick + 10
local previous = q.number
assert(Characters.request(sim, q, "reset 33 " .. Holdings.basic(q.state.look) .. " Mika Nord") == "reset")
q = sim.players[2]
s.patient = q
local lifted = sim.service.fates.register.last["Emil:1"]
assert(lifted.deed == "lifted" and lifted.reason == "Neuanfang der Figur" and s:heard(q, "fate") == "flag 0")
assert(Lineage.figure(q) == "Emil:2" and q.resetUsed and q.economy.bank == 12345 and car.owner == "Emil:2" and own.owner == figure)
assert(not sim.service.directory.numbers[previous] and sim.service.directory.numbers[number])

-- Leaving neither prevents the death nor lets it happen twice. Time stands still meanwhile.
local function returns(restart)
    if restart then s:restart() f, sim, p, boss = s.f, s.sim, s.helper, s.boss else s:leave(s.patient) end
    q = f:join(2, "Emil", true)
    s.patient = q
end
s:flag(q)
s:shoot(q)
f:advance(100)
returns()
assert(q.faint.doomed and q.economy.rest == Needs.rescue - 100 and inbox().doomed and not inbox().rise)
f:advance(Needs.rescue - 101)
assert(not q.dead)
returns()
assert(not q.dead and q.economy.rest == 1)
f:advance(1)
assert(q.dead)
count = #sim.service.fates.register.list
number = q.number
-- Whoever loses the connection after the death finds the next figure, and the old record lies beside it.
returns()
assert(not q.created and not q.dead and Lineage.figure(q) == "Emil:3" and q.resetUsed and q.economy.rest == 0)
assert(#sim.service.fates.register.list == count and not q.former)
returns()
assert(not q.created and Lineage.figure(q) == "Emil:3", "A second visit must not skip a number")
-- The database can lose a death that the profile no longer knows either. The next visit finds the gap.
local register, lost = sim.service.fates.register, sim.service.directory.figures["Emil:2"]
register.last["Emil:2"], lost.dead = nil, nil
returns()
assert(register:death("Emil:2").cause == "" and lost.dead and Lineage.figure(q) == "Emil:3")

-- A house on the place of the body keeps nobody out.
local function walled(x, z)
    for along = -4, 4 do
        for across = -4, 4 do if not sim.world:blocked(x + along, z + across, sim.game.radius) then return false end end
    end
    return true
end
local function house()
    for x = -300, 300, 7 do for z = -300, 300, 7 do if walled(x, z) then return x, z end end end
end
local moved = Scene.new()
moved:shoot(moved.patient)
moved:consent(moved.patient)
moved:leave(moved.patient)
local record = moved.f.store:read("Emil")
moved.f.store:write("Emil", (record:gsub("\n[^\n]+\n%-\n", ("\n%d %d 0\n-\n"):format(house()), 1)))
assert(Lineage.figure(moved.f:join(2, "Emil", true)) == "Emil:1")

-- Without a database a restart forgets the flag, so nobody dies from one that nobody can look up any more.
sim.tick = sim.tick + 10
assert(Characters.request(sim, q, "start 41 " .. Holdings.basic(q.state.look) .. " Mika Ost") == "saved")
q = sim.players[2]
s.patient = q
s:flag(q)
s:shoot(q)
assert(q.faint.doomed)
returns(true)
assert(not q.faint.doomed and q.economy.rest == Needs.rescue and inbox().rise)

-- Nobody dies from a flag that came while they already lay there, also not if they were away meanwhile.
f:advance(Needs.rescue)
s:flag(q)
s:shoot(q)
s:leave(q)
s:lift(q)
s:flag(q)
q = f:join(2, "Emil", true)
s.patient = q
assert(not q.faint.doomed and inbox().permadeath and inbox().rise)

-- The death by consent, with a server that ends before it could write anything down.
s:consent(q)
assert(q.dead.cause == "consent" and inbox().dead)
returns(true)
assert(not q.created and Lineage.figure(q) == "Emil:4")
local late = sim.service.fates.register:death("Emil:3")
assert(late and late.cause == "consent" and late.author == "Mika Ost" and late.account == "Emil")
