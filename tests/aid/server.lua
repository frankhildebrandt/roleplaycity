local Game = require("games.linden")
local Measures = require("games.linden.aid.measures")
local Scene = require("tests.aid.scene")
local Weapons = require("games.linden.combat.weapons")
local Wounds = require("games.linden.combat.wounds")
local s = Scene.new()
local p, q, f, sim = s.helper, s.patient, s.f, s.sim
local exchange = sim.service

local function wound(id) Wounds.inflict(exchange, q, Weapons[id].damage, Weapons[id].wound) end

-- Nobody can examine somebody healthy, far away, behind a wall or themselves.
local function refused(message, reason)
    s:send(p, message)
    assert(s:last(p) == "stop " .. reason and not p.care, message .. ": " .. tostring(s:last(p)))
end
refused("look 2", "fine")
refused("look 1", "far")
refused("look 7", "far")
wound("knife")
s:run(1)
s:place(2.5)
refused("look 2", "far")
s:place(1)
q.state.floor = 1
refused("look 2", "far")
q.state.floor = 0
for _, message in ipairs({"look", "look 2 2", "do 1 2", "do look", "do name 2", "do pain 2", "do look 9999", "rise"}) do
    local count = #f.sent
    s:send(p, message)
    assert(not p.care and #f.sent == count, message)
end

-- Everybody sees blood. Only the clinic learns the kind of wound.
s:treat("look")
assert(s:last(p) == "patient 2 1 2 1 0 0 - 0 0 0 stanch:ok,bandage:item", s:last(p))
p.state.duty = 7
s:treat("look")
assert(s:last(p) == "patient 2 1 2 1 0 0 - 0 1 0 stanch:ok,bandage:item,treat:ward,relief:ok,seeruh:ok,windstille:ok,tiefblau:ok", s:last(p))
p.state.duty = nil

-- A bleeding wound does not heal. Afterwards it does, and twice as fast below a bandage.
local wounds = q.wounds
s:run(5)
assert(q.wounds == wounds and q.injury.bleeding < Wounds.bleeding)
s:treat("stanch")
assert(not q.injury.bleeding and s:last(q) == "stop over")
wounds = q.wounds
s:run(4)
assert(math.abs(wounds - q.wounds - 4 * Wounds.healing) <= Wounds.healing)
p.economy.pocket = {bandage = 2}
local revision = p.economy.revision
s:treat("bandage")
assert(p.economy.pocket.bandage == 1 and p.economy.revision == revision + 1 and q.injury.dressed)
wounds = q.wounds
s:run(4)
assert(math.abs(wounds - q.wounds - 8 * Wounds.healing) <= 2 * Wounds.healing)
refused("do bandage 2", "fine")
refused("do stanch 2", "fine")
-- A new stab opens the bandage.
wound("knife")
assert(q.injury.bleeding and not q.injury.dressed and q.injury.stab == 2)
s:run(1)

-- Helping kneels or bends down, holds the patient's place and puts the weapon away.
p.economy.pocket = {bandage = 2, knife = 1}
f:action(p, "use pocket knife", "drawn")
s:send(p, "do bandage 2")
assert(p.care and p.state.tend == 2 and not p.state.weapon and s:last(q) == "from bandage")
assert(Game.state.decode(Game.state.encode(p.state)).tend == 2)
for _, action in ipairs({"use", "jump", "wave", "take", "ride"}) do assert(not Game.action(sim.world, p, sim.players, action)) end
f:action(p, "use pocket knife", "busy")
s:run(3)
-- A step, a blow, the phone, the key or a patient who leaves ends the work without using anything up.
local function broken(cause, reason)
    if not p.care then
        s:run(1.5)
        s:place(1)
        s:send(p, "do bandage 2")
        assert(p.care, s:last(p))
    end
    cause()
    s:run(0.1)
    assert(not p.care and not p.state.tend and p.economy.pocket.bandage == 2 and not q.injury.dressed)
    assert(s:last(p) == "stop " .. reason and s:last(q) == "stop left", s:last(p))
    p.move, p.state.device = nil, nil
end
broken(function() sim:input(p, {x = 0, z = 1}) end, "moved")
broken(function() Wounds.inflict(exchange, p, 10, "blow") end, "moved")
broken(function() p.state.device = 1 end, "moved")
broken(function() assert(Game.action(sim.world, p, sim.players, "cancel")) end, "moved")
broken(function() s:at(q, Scene.x, Scene.z - 4) end, "gone")
broken(function() q.state.floor = 1 end, "gone")
q.state.floor = 0
p.wounds, p.injury = nil, nil

-- One patient, one helper.
local r = f:join(3, "Ida")
s:run(1.5)
s:place(1)
s:at(r, Scene.x, Scene.z - 2, math.pi)
s:send(p, "do stanch 2")
s:send(r, "do stanch 2")
assert(p.care and not r.care and s:last(r) == "stop taken")
s:run(5)
assert(not q.injury.bleeding)

-- The bag serves the own wounds, too. A bandage that vanishes meanwhile helps nobody.
wound("knife")
q.economy.pocket = {bandage = 1, defi = 1}
s:run(1)
f:action(q, "use pocket defi", "others")
f:action(q, "bind 1 bandage", "bound")
f:action(q, "quick 1", "bandaging")
assert(q.care and q.state.tend == 1 and q.economy.pocket.bandage == 1)
q.economy.pocket = {defi = 1}
s:run(Measures.bandage.seconds + 0.1)
assert(s:last(q) == "stop changed" and not q.injury.dressed)
q.economy.pocket = {bandage = 1}
f:action(q, "use pocket bandage", "bandaging")
s:run(Measures.bandage.seconds + 0.1)
assert(s:last(q) == "done bandage" and q.injury.dressed and not q.economy.pocket.bandage)
q.economy.pocket = {bandage = 1}
f:action(q, "use pocket bandage", "satisfied")

-- If the profile cannot be written, the bandage stays in the bag and the wound open.
wound("knife")
p.economy.pocket = {bandage = 1}
s:run(1)
s:send(p, "do bandage 2")
f.store.failed = true
s:run(Measures.bandage.seconds + 0.1)
f.store.failed = nil
assert(s:last(p) == "stop changed" and p.economy.pocket.bandage == 1 and not q.injury.dressed)

-- The clinic heals completely, but only inside its own buildings.
p.state.duty = 9
refused("do treat 2", "ward")
p.state.duty = 2
refused("do treat 2", "fine")
p.state.duty = 9
local home = require("games.linden.island.atlas").targets.krankenhaus.origin
s:at(p, home.x + 0.6, home.z - 1.7)
s:at(q, home.x - 0.6, home.z - 1.7)
s:treat("treat")
assert(not q.wounds and not q.injury and not q.state.influence and s:last(p) == "done treat")
p.state.duty = nil

-- Both clinics sell what first aid needs.
p.economy.cash, p.economy.pocket = 100000, {}
f:visit(p, "krankenhaus")
f:action(p, "buy bandage cash", "bought")
f:visit(p, "klinthospital")
f:action(p, "buy defi cash", "bought")
assert(p.economy.pocket.bandage == 1 and p.economy.pocket.defi == 1)
