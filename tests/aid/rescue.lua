-- Unconscious with and without the clinic on duty.
local Needs = require("games.linden.economy.needs")
local Scene = require("tests.aid.scene")
local Wounds = require("games.linden.combat.wounds")
local Kit = require("tests.luggage")
local s = Scene.new()
local p, q, f, sim = s.helper, s.patient, s.f, s.sim
local inbox = f.inbox[q.id]

local function shoot()
    q.wounds, q.injury = nil, nil
    Wounds.inflict(sim.service, q, 50, "shot")
    Wounds.inflict(sim.service, q, 50, "shot")
    assert(q.economy.rest > 0 and q.state.ragdoll)
end

-- Without anybody on duty nothing changes: two minutes, no way to get up earlier and no lasting wounds.
shoot()
assert(q.economy.rest == Needs.recovery and not inbox.rise)
s:send(q, "rise")
f:advance(60)
s:send(q, "rise")
assert(q.economy.rest == 60)
f:advance(60)
assert(q.economy.rest == 0 and not q.wounds and not q.injury and not inbox.paused)

-- The patient does not count as help for themselves, and neither does an unconscious colleague.
q.state.duty = 8
shoot()
assert(q.economy.rest == Needs.recovery)
f:advance(Needs.recovery)
q.state.duty, p.state.duty, p.economy.rest = nil, 8, 30
shoot()
assert(q.economy.rest == Needs.recovery)
f:advance(Needs.recovery)
assert(p.economy.rest == 0)

-- With the clinic on duty ten minutes pass. After two of them the patient may get up, badly hurt.
shoot()
assert(q.economy.rest == Needs.rescue and inbox.paused and inbox.rise)
f:advance(Needs.recovery - 1)
s:send(q, "rise")
assert(q.economy.rest > 0)
f:advance(1)
s:send(q, "rise")
assert(q.economy.rest == 0 and not q.state.ragdoll and not inbox.paused and q.wounds == Wounds.severe)
assert(Wounds.speed(q) == 1.55 and q.state.influence and q.injury.shot == 2 and q.injury.bleeding)
-- The last part of the wounds waits for the clinic, yet not forever.
f:advance(Wounds.bleeding + 200)
assert(q.wounds == Wounds.hurt and Wounds.speed(q) == 3.25)
f:advance(Wounds.lasting)
assert(not q.wounds and not q.injury)

-- Somebody who waits wakes up after ten minutes. Leaving does not shorten it.
shoot()
f:advance(50)
sim:leave(q.id)
q, inbox = f:join(2, "Emil")
assert(q.economy.rest == Needs.rescue - 50 and inbox.rise and q.faint.lying == 50)
f:advance(70)
s:send(q, "rise")
assert(q.economy.rest == 0 and q.wounds == Wounds.severe and q.injury.shot == 2)
s.patient = q
shoot()
f:advance(Needs.rescue)
assert(q.economy.rest == 0 and q.wounds == Wounds.severe)

-- The defibrillator wakes at once. It stays in the bag, needs training and somebody unconscious.
shoot()
s:place(1)
p.economy.pocket, p.state.duty = Kit.fill("pocket", {defi = 1}), nil
s:send(p, "do defi 2")
assert(not p.care and s:last(p) == "stop fine")
s:treat("look")
assert(s:last(p) == "patient 2 0 3 1 0 0 - 0 0 0 stanch:ok,bandage:item", s:last(p))
p.state.duty = 8
s:treat("look")
assert(s:last(p) == "patient 2 0 3 1 0 0 wound 2 0 0 stanch:ok,bandage:item,defi:ok,treat:ward", s:last(p))
s:treat("stanch")
-- Everybody sees a bandage on somebody unconscious, too.
q.injury.dressed = true
s:run(0.1)
assert(q.economy.rest > 0 and q.state.dressed)
q.injury.dressed = nil
s:run(0.1)
assert(not q.state.dressed)
s:send(p, "do defi 2")
assert(p.state.tend == 1)
s:run(8.1)
assert(q.economy.rest == 0 and not q.state.ragdoll and q.wounds == Wounds.severe and not q.injury.bleeding)
assert(Kit.count(p.economy.pocket, "defi") == 1 and not inbox.paused and not p.state.tend)
q.wounds, q.injury, q.state.influence = nil, nil, nil
s:run(1.5)

-- An overdose: the clinic can stop it before or after the collapse. It leaves no wounds.
local function overdose(seconds)
    q.economy.effect, q.economy.remaining, q.economy.risk = "haze", 100, seconds
    s:run(1)
end
overdose(10)
s:treat("look")
assert(s:last(p):match("^patient 2 1 0 0 0 0 danger 0 0 0 detox:ok$"), s:last(p))
overdose(10)
s:treat("detox")
assert(q.economy.risk == 0 and not q.economy.effect and not q.state.influence and q.economy.rest == 0)
-- A collapse in between does not interrupt the treatment.
overdose(6)
s:send(p, "do detox 2")
assert(p.state.tend == 2)
s:run(6)
assert(q.economy.rest > 0 and p.care and p.state.tend == 1)
s:run(2.1)
assert(q.economy.rest == 0 and not p.care and not q.state.ragdoll)
q.economy.effect, q.economy.remaining, q.economy.risk = "haze", 100, 1
f:advance(1)
assert(q.economy.rest == Needs.rescue and q.faint.cause == "overdose")
s:place(1)
s:treat("look")
assert(s:last(p):match(" overdose 0 0 0 defi:ok,detox:ok$"), s:last(p))
s:treat("detox")
assert(q.economy.rest == 0 and not q.wounds and not q.injury)

-- Exhaustion looks different. Whoever wakes up is no longer starving.
q.economy.thirst = Needs.thirst - 1
f:advance(1)
assert(q.faint.cause == "hunger")
s:place(1)
s:treat("defi")
assert(q.economy.rest == 0 and q.economy.thirst <= Needs.thirst * 0.66 and not q.wounds)

-- A fainting helper drops everything.
q.economy.thirst = Needs.thirst - 1
f:advance(1)
s:place(1)
s:send(p, "do defi 2")
p.economy.thirst = Needs.thirst - 1
s:run(1.1)
assert(p.economy.rest == Needs.recovery and not p.care and not p.state.tend and q.economy.rest > 0)
assert(s:last(q) == "stop left" and not inbox.aid)

-- So does one who leaves the server, and the patient learns about it.
f:advance(Needs.recovery)
s:place(1)
s:send(p, "do defi 2")
assert(p.care and inbox.aid.patient)
sim.service:leave(p)
sim:leave(p.id)
assert(s:last(q) == "stop left" and not inbox.aid and q.economy.rest > 0)
