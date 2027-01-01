local Kit = require("tests.luggage")
local Catalog = require("games.linden.influence.catalog")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Needs = require("games.linden.economy.needs")
local Weapons = require("games.linden.combat.weapons")
local Wounds = require("games.linden.combat.wounds")
local f = Fixture.new()
local sim = f.sim
local p, q = f:join(1, "Nora"), f:join(2, "Emil")

-- A long, level street. The attacker looks towards -z.
local field = {x = -108, z = 80}
local function place(distance, side)
    p.x, p.z, p.yaw, q.x, q.z, q.yaw = field.x, field.z, 0, field.x + (side or 0), field.z - distance, 0
    sim.interest:update(p)
    sim.interest:update(q)
end

local function run(seconds)
    for _ = 1, math.ceil(seconds * 60 - 1e-6) do sim:step() end
end

local function arm(id)
    p.economy.pocket = Kit.fill("pocket", {[id] = 1})
    p.state.weapon = nil
    f:action(p, "use pocket 1", "drawn")
    assert(Weapons[p.state.weapon].id == id and Kit.count(p.economy.pocket, id) == 1)
end

local function send(message) sim.service:receive(p, "arm " .. message) end

-- Let every wound heal and every pause end before the next case.
local function rest()
    run(1.5)
    q.wounds, q.state.activity, q.state.remaining = nil, nil, nil
end

-- A second of healing may pass before the test looks.
local function hurt(damage) return q.wounds and math.abs(q.wounds - damage) <= Wounds.healing end

local function strike(yaw, pitch, side)
    send(("strike %d %d %d 150"):format((yaw or 0) * 1000, (pitch or 0) * 1000, side or 0))
end

-- Drawing uses nothing up, changes no revision and works from a key. Both hands have to be free.
arm("knife")
local revision = p.economy.revision
f:action(p, "use pocket 1", "holstered")
f:action(p, "bind 3 knife", "bound")
f:action(p, "quick 3", "drawn")
assert(p.economy.revision == revision + 1 and Kit.count(p.economy.pocket, "knife") == 1)
f:action(p, "risk pocket 1", "changed")
p.device, p.state.device = 1, 1
run(0.05)
assert(not p.state.weapon)
f:action(p, "quick 3", "busy")
p.device, p.state.device = nil, nil
f:action(p, "quick 3", "drawn")
f:action(p, "drop pocket 1 worn 4", "moved")
run(0.05)
assert(Weapons[p.state.weapon].id == "knife" and p.state.gear.right == "knife")
assert(not Game.state.decode(Game.state.encode(p.state)).gear, "A drawn weapon is not in the hand twice")

-- Taking something else in a hand puts the weapon away. It needs both hands again afterwards.
Kit.wear(p.economy, "left", Kit.fill("suitcase", {}))
f:action(p, "bind 5 knife", "bound")
run(0.05)
assert(not p.state.weapon and p.state.gear.left == "suitcase")
f:action(p, "quick 5", "hands")
f:action(p, "use worn 4", "hands")
assert(Kit.worn(p.economy, "left").id == "suitcase" and Kit.worn(p.economy, "right").id == "knife")
p.economy.worn.slots = {}
f:action(p, "bind 3 knife", "missing")
f:action(p, "quick 5", "missing")
p.economy.quick = {}

-- Zero walks along the weapons on the bar, skips what is not in the bags and ends with empty hands.
local function draw(status, key)
    f:send(p, "econ " .. p.economy.revision .. " draw")
    local answer = f.inbox[p.id].economy
    assert(answer.status == status and answer.key == key, answer.status)
end
draw("unarmed", 0)
p.economy.pocket = Kit.fill("pocket", {knife = 1, pistol = 1, water = 1})
for key, id in ipairs({"water", "bat", "knife", "pistol"}) do p.economy.quick[key] = id end
draw("drawn", 3)
assert(Weapons[p.state.weapon].id == "knife")
draw("drawn", 4)
assert(Weapons[p.state.weapon].id == "pistol")
draw("holstered", 0)
assert(not p.state.weapon and Kit.count(p.economy.pocket, "water") == 1)
p.economy.quick = {}
f:action(p, "use " .. Kit.at(p.economy.pocket, "knife"), "drawn")
draw("holstered", 0)

-- A blow lands at its moment, only within reach and in front, and costs the victim the same everywhere.
for _, weapon in ipairs(Weapons) do
    if weapon.reach then
        arm(weapon.id)
        place(weapon.reach - 0.1)
        strike()
        assert(p.state.activity == 6 and not q.wounds)
        run(weapon.strike[2] - 0.05)
        assert(not q.wounds, "The blow came too early")
        run(0.08)
        assert(hurt(weapon.damage) and q.state.activity == Wounds.flinch)
        assert(Catalog[q.state.influence].id == "hurt" and Wounds.speed(q) == 3.25)
        rest()
        for _, miss in ipairs({{weapon.reach + 0.1}, {-1}, {0.3, 1}}) do
            place(unpack(miss))
            strike()
            rest()
            assert(not q.wounds, weapon.id .. " hit out of reach")
        end
    end
end

-- The pause between two attacks holds even if other gestures or messages try to shorten it.
arm("knife")
place(1)
strike()
for _ = 1, 30 do
    strike()
    sim:action(p, "wave")
    sim:step()
end
assert(hurt(Weapons.knife.damage), "One attack hurt twice")
rest()

-- A shot needs a raised pistol, a line through the body and nothing in between.
arm("pistol")
place(30)
strike()
run(0.1)
assert(not p.state.activity and not q.wounds, "Fired from the hip")
send("aim 0 0")
strike(0, 0, 0)
run(0.05)
assert(hurt(50) and p.state.aim and p.yaw == 0)
for _, miss in ipairs({{0.03, 0, 0}, {0, 0.05, 0}, {0, -0.08, 0}, {0, 0, 45}, {3.1, 0, 0}}) do
    rest()
    send("aim 0 0")
    strike(unpack(miss))
    run(0.05)
    assert(p.state.activity == 6 and not q.wounds, "Hit beside the crosshair")
end
rest()
send("aim 0 0")
strike(math.atan2(0.45, 30), 0, 45)
run(0.05)
assert(hurt(50), "The view over the shoulder misses")
rest()
local trace = sim.world.trace
sim.world.trace = function() return 0.5 end
send("aim 0 0")
strike()
run(0.05)
sim.world.trace = trace
assert(p.state.activity == 6 and not q.wounds, "Shot through a wall")
rest()
q.state.floor = 1
send("aim 0 0")
strike()
run(0.05)
q.state.floor = 0
assert(not q.wounds, "Shot through a ceiling")

-- The body follows the aim, walks slowly in any direction and lowers the weapon of a silent client.
place(8)
send("aim 1571 200")
run(0.3)
assert(math.abs(p.yaw - 1.571) < 1e-6 and math.abs(p.state.aim - 0.2) < 1e-6)
sim:input(p, {x = 1, z = 0, run = true, control = true})
run(0.25)
assert(math.abs(p.yaw - 1.571) < 1e-6 and p.speed > 1 and p.speed <= 1.56, "An aim must hold the heading")
p.move = nil
run(1.1)
assert(p.state.weapon and not p.state.aim)
send("aim 0 0")
send("lower")
assert(not p.state.aim)

-- Malformed and foreign messages change nothing.
for _, bad in ipairs({"", "aim", "aim 0", "aim 9999 0", "aim 0 1001", "aim 0 0 0", "aim 0 0 0 150", "strike 0 0", "strike 0 0 61 150",
                      "strike 0 0 0 999", "strike 0 0 -5 150", "kick 0 0 0 150", "aim 1e3 0"}) do
    send(bad)
    assert(not p.state.aim and not p.state.activity, "Accepted " .. bad)
end

-- Whoever cannot be hurt stays untouched.
place(8)
for _, case in ipairs({{"ragdoll", true}, {"car", 1}, {"depth", 1}}) do
    local key, value = unpack(case)
    q.state[key] = value
    assert(not Wounds.vulnerable(q), key)
    q.state[key] = nil
end
q.admin = {immortal = true}
assert(not Wounds.vulnerable(q))
q.admin = nil
assert(Wounds.vulnerable(q))

-- Wounds slow down, add up to a collapse without any loss of property and heal on their own.
rest()
q.economy.effect, q.economy.remaining = "beer", 100
Wounds.inflict(sim.service, q, 65)
assert(Wounds.speed(q) == 1.55 and Catalog[q.state.influence].id == "hurt")
f:advance(80)
assert(q.wounds == 25 and not q.state.ragdoll and Catalog[q.state.influence] == nil and Wounds.speed(q) == 7.6)
f:advance(60)
assert(not q.wounds)
local cash, pocket = q.economy.cash, Kit.count(q.economy.pocket, "water")
Wounds.inflict(sim.service, q, 50)
Wounds.inflict(sim.service, q, 50)
assert(q.state.ragdoll and q.economy.rest == Needs.recovery and not q.wounds and not q.state.influence)
assert(f.inbox[q.id].paused and not Wounds.vulnerable(q))
assert(q.economy.cash == cash and Kit.count(q.economy.pocket, "water") == pocket)
sim:leave(q.id)
q = f:join(2, "Emil")
assert(q.state.ragdoll and q.economy.rest > 0, "Reconnecting must not wake anybody up")
f:advance(Needs.recovery)
assert(not q.state.ragdoll and Wounds.vulnerable(q))

-- A blow to the attacker stops the attack that has not landed yet.
arm("crowbar")
place(1)
strike()
run(0.1)
Wounds.inflict(sim.service, p, 10)
run(1)
assert(not q.wounds, "A stopped blow landed")

-- Climbing into a seat, a bed or the water puts the weapon away.
for _, key in ipairs({"sitting", "bed", "depth", "climb", "carry", "car"}) do
    p.state.weapon, p.state.aim = 2, 0
    p.state[key] = 1
    require("games.linden.combat").step(sim.service, p, 1 / 60)
    p.state[key] = nil
    assert(not p.state.weapon and not p.state.aim, key)
end
p.state.sitting = false
