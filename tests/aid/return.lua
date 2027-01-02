-- Injuries wait for their owner: after leaving, after a broken connection and after a restart of the server.
local Extras = require("games.linden.character.extras")
local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Needs = require("games.linden.economy.needs")
local Save = require("games.linden.character.save")
local Scene = require("tests.aid.scene")
local Wounds = require("games.linden.combat.wounds")
local s = Scene.new()
local p, q, f, sim = s.helper, s.patient, s.f, s.sim
p.state.duty = 8

local function injuries(player)
    return (Extras.encode(player))
end

-- The findings of the clinic.
local function findings()
    s:place(1)
    s:treat("look")
    return s:last(p)
end

local function leave(player)
    sim.service:leave(player)
    sim:leave(player.id)
end

-- Come back to the same server, or to a fresh one that only has the profiles.
local function back(restart)
    if restart then
        leave(p)
        s.f = require("tests.economy.fixture").new(f.store)
        f, sim = s.f, s.f.sim
        s.sim = sim
        p = f:join(1, "Nora")
        p.state.duty = 8
        s.helper = p
    end
    q = f:join(2, "Emil")
    s.patient = q
end

-- The same wounds and the same findings, whichever way the connection ended.
local function returns(label)
    local seen = findings()
    for _, restart in ipairs({false, true}) do
        local before = injuries(q)
        local look, speed, influence = q.state.look, Wounds.speed(q), q.state.influence
        leave(q)
        back(restart)
        assert(injuries(q) == before, label .. ": " .. before .. " became " .. injuries(q))
        assert(findings() == seen, label .. ": " .. s:last(p))
        assert(q.state.look == look and Wounds.speed(q) == speed and q.state.influence == influence, label)
    end
end

-- Somebody healthy keeps the record that older servers read.
assert(injuries(q) == "" and not Save.encode(q):find("@", 1, true))

Wounds.inflict(sim.service, q, 45, "stab")
Wounds.inflict(sim.service, q, 20, "shot")
f:advance(7)
assert(q.injury.bleeding == Wounds.bleeding - 7)
returns("bleeding")

q.injury.bleeding, q.injury.dressed = nil, true
q.wounds = 90.5
returns("dressed")
s:run(.1)
assert(q.state.dressed)
local wounds = q.wounds
f:advance(10)
assert(q.wounds == wounds - 20 * Wounds.healing)

q.relief, q.remedy = {levels = 1, remaining = 90}, {times = 3, remaining = 40}
returns("treated")
local relief, salve = q.relief.remaining, q.remedy.remaining
f:advance(1)
assert(q.relief.remaining == relief - 1 and q.remedy.remaining == salve - 1)

-- The rest that waits for the clinic.
q.wounds, q.injury, q.relief, q.remedy = Wounds.hurt, {lasting = 300, shot = 2}, nil, nil
returns("lasting")

-- Unconscious: countdown, cause and the time on the ground stay.
Wounds.inflict(sim.service, q, 100, "shot")
assert(q.economy.rest == Needs.rescue and q.faint.cause == "wound")
f:advance(50)
returns("unconscious")
assert(q.faint.lying >= 50 and q.economy.rest == Needs.rescue - q.faint.lying and q.faint.served and q.state.ragdoll)
f:advance(Needs.recovery - q.faint.lying)
s:send(q, "rise")
assert(q.economy.rest == 0 and q.wounds == Wounds.severe and q.injury.shot == 3 and q.injury.lasting == Wounds.lasting)
returns("awake")

-- An overdose stays one, so the clinic can still treat it.
q.wounds, q.injury = nil, nil
q.economy.effect, q.economy.remaining, q.economy.risk = "haze", 100, 1
f:advance(1)
assert(findings():find(" overdose ", 1, true))
returns("overdose")
s:treat("detox")
assert(q.economy.rest == 0 and injuries(q) == "")

-- Without the clinic the countdown is the short one, and nothing remains.
p.state.duty = nil
Wounds.inflict(sim.service, q, 100, "blow")
p.state.duty = 8
returns("alone")
assert(q.economy.rest <= Needs.recovery and not q.faint.served)
f:advance(Needs.recovery)
assert(q.economy.rest == 0 and not q.wounds and injuries(q) == "")

-- What a treatment has changed is in the profile at once, so even a crash cannot give back the wound without the article.
local function stored() return (Extras.encode(q)) == select(2, Extras.split(f.store:read("Emil"))) end
Wounds.inflict(sim.service, q, 50, "stab")
p.economy.pocket = Kit.fill("pocket", {bandage = 1})
s:place(1)
s:treat("bandage")
assert(q.injury.dressed and stored())
Wounds.inflict(sim.service, q, 60, "shot")
s:place(1)
s:send(p, "do stanch 2")
s:run(30)
assert(stored())
f:advance(Needs.recovery)
s:send(q, "rise")
assert(q.wounds == Wounds.severe and stored())
q.injury, q.state.activity, q.state.remaining = {lasting = 60}, nil, nil
q.economy.pocket = Kit.fill("pocket", {salve = 1})
f:action(q, "use " .. Kit.at(q.economy.pocket, "salve"), "tended")
assert(q.remedy and stored())

-- A record from before loads unchanged, also one of somebody unconscious whose cause nobody has written down.
Wounds.inflict(sim.service, q, 100, "shot")
local record = Save.encode(q)
local old = Extras.split(record)
assert(old ~= record and not old:find("@", 1, true))
leave(q)
f.store:write("Emil", old)
back()
assert(q.economy.rest == Needs.rescue and q.faint.served and not q.faint.cause and not q.wounds)
assert(Save.encode(q):match("\n@health served 1\n$"))

-- What a record cannot be: unknown or unordered fields, impossible numbers, half a remedy.
local function loads(text)
    return Save.restore(sim.world, {name = "Emil", state = {}}, {}, old .. text, sim.game.radius)
end
assert(loads("") and loads("@health wounds 12.5 bleeding 3 cause wound served 1\n"))
for _, text in ipairs({"@health\n", "@health wounds 0\n", "@health wounds -1\n", "@health wounds nan\n", "@health wounds inf\n",
    "@health wounds 1e9\n", "@health bleeding 3 wounds 12.5\n", "@health wounds 5 wounds 5\n", "@health cause murder\n",
    "@health levels 1\n", "@health times 2\n", "@health wounds 5", "@other 1\n", "@health wounds 5\n@health wounds 5\n"}) do
    assert(not loads(text), text)
end

-- Whoever starts over begins healthy.
q.economy.rest, q.faint, q.state.ragdoll = 0, nil, nil
q.wounds, q.injury, q.resetGranted = 80, {bleeding = 60}, true
local Characters = require("games.linden.character.service")
assert(Characters.request(sim, q, "reset 30 " .. Holdings.basic(q.state.look) .. " Emil Nord") == "reset")
q = sim.players[2]
assert(injuries(q) == "" and Wounds.speed(q) == 7.6 and not q.state.influence and stored())

-- Something that no profile can hold costs the wound, never the money.
q.wounds = math.huge
local data, wrong = Save.encode(q)
assert(data and wrong == "health wounds")
-- A broken remedy goes as a whole, since half of one would keep the profile from loading.
q.wounds = 50
for _, broken in ipairs({{relief = {levels = 1, remaining = math.huge}}, {relief = {levels = 0, remaining = 9}},
    {remedy = {times = 2, remaining = 0}}, {remedy = {times = 2, remaining = -1}}}) do
    q.relief, q.remedy = broken.relief, broken.remedy
    data, wrong = Save.encode(q)
    assert(wrong == "health " .. next(broken) and data:find("\n@health wounds 50\n", 1, true))
    assert(Save.restore(sim.world, {name = "Emil", state = {}}, {}, data, sim.game.radius))
end
