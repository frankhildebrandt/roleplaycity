local Game = require("games.linden")
local Measures = require("games.linden.aid.measures")
local Scene = require("tests.aid.scene")
local Weapons = require("games.linden.combat.weapons")
local Wounds = require("games.linden.combat.wounds")
local Kit = require("tests.luggage")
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
p.economy.pocket = Kit.fill("pocket", {bandage = 2})
local revision = p.economy.revision
s:treat("bandage")
assert(Kit.count(p.economy.pocket, "bandage") == 1 and p.economy.revision == revision + 1 and q.injury.dressed)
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
p.economy.pocket = Kit.fill("pocket", {bandage = 2, knife = 1})
f:action(p, "use " .. Kit.at(p.economy.pocket, "knife"), "drawn")
s:send(p, "do bandage 2")
assert(p.care and p.state.tend == 2 and not p.state.weapon and s:last(q) == "from bandage")
assert(Game.state.decode(Game.state.encode(p.state)).tend == 2)
for _, action in ipairs({"use", "jump", "wave", "take", "ride"}) do assert(not Game.action(sim.world, p, sim.players, action)) end
f:action(p, "use " .. Kit.at(p.economy.pocket, "knife"), "busy")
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
    assert(not p.care and not p.state.tend and Kit.count(p.economy.pocket, "bandage") == 2 and not q.injury.dressed)
    assert(s:last(p) == "stop " .. reason and s:last(q) == "stop left", s:last(p))
    p.move, p.state.device = nil, nil
end
broken(function() sim:input(p, {x = 0, z = 1}) end, "moved")
broken(function() Wounds.inflict(exchange, p, 10, "blow") end, "moved")
-- Whoever is knocked over lies there at once, as every client can read it.
broken(function()
    assert(require("games.linden.gravity").strike(sim.world, p, 0, 9))
    assert(Game.state.decode(Game.state.encode(p.state)).ragdoll)
end, "moved")
p.state.ragdoll, p.state.impact, p.down = nil, nil, nil
s:place(1)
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
q.economy.pocket = Kit.fill("pocket", {bandage = 1, defi = 1})
s:run(1)
f:action(q, "use " .. Kit.at(q.economy.pocket, "defi"), "others")
f:action(q, "bind 1 bandage", "bound")
f:action(q, "quick 1", "bandaging")
assert(q.care and q.state.tend == 1 and Kit.count(q.economy.pocket, "bandage") == 1)
q.economy.pocket = Kit.fill("pocket", {defi = 1})
s:run(Measures.bandage.seconds + 0.1)
assert(s:last(q) == "stop changed" and not q.injury.dressed)
q.economy.pocket = Kit.fill("pocket", {bandage = 1})
f:action(q, "use " .. Kit.at(q.economy.pocket, "bandage"), "bandaging")
s:run(Measures.bandage.seconds + 0.1)
assert(s:last(q) == "done bandage" and q.injury.dressed and Kit.count(q.economy.pocket, "bandage") == 0)
q.economy.pocket = Kit.fill("pocket", {bandage = 1})
f:action(q, "use " .. Kit.at(q.economy.pocket, "bandage"), "satisfied")

-- If the profile cannot be written, the bandage stays in the bag and the wound open.
wound("knife")
p.economy.pocket = Kit.fill("pocket", {bandage = 1})
s:run(1)
s:send(p, "do bandage 2")
f.store.failed = true
s:run(Measures.bandage.seconds + 0.1)
f.store.failed = nil
assert(s:last(p) == "stop changed" and Kit.count(p.economy.pocket, "bandage") == 1 and not q.injury.dressed)

-- The article counts wherever it is on the person, and the same one may move meanwhile. It is used up once at the end.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local function empty(player)
    player.economy.pocket, player.economy.worn = Kit.fill("pocket", {}), Kit.fill("worn", {})
end
local function hold(player) Kit.wear(player.economy, "right", Bags.article("bandage", 2)) end
local function nest(player)
    assert(not Bags.stow(Kit.pack(player.economy), Kit.fill("shopping", {bandage = 2, defi = 1})))
end
local function put(player) player.economy.pocket = Kit.fill("pocket", {bandage = 2}) end
local function reopen()
    q.injury.dressed = nil
    empty(p)
    s:run(1)
end
for _, before in ipairs({hold, nest, put}) do
    for _, after in ipairs({hold, nest, put}) do
        reopen()
        before(p)
        s:send(p, "do bandage 2")
        s:run(Measures.bandage.seconds - 0.1)
        assert(p.care and Carried.count(p.economy, "bandage") == 2, "Used up before the end")
        empty(p)
        after(p)
        s:run(0.2)
        assert(s:last(p) == "done bandage" and q.injury.dressed and Carried.count(p.economy, "bandage") == 1)
        s:run(1)
        assert(Carried.count(p.economy, "bandage") == 1, "Used up twice")
    end
end
-- Whoever gives it away or lays its bag down in between has nothing left to put on, and nobody loses anything.
reopen()
nest(p)
empty(r)
s:send(p, "do bandage 2")
s:run(3)
r.economy.worn, p.economy.worn = p.economy.worn, r.economy.worn
s:run(Measures.bandage.seconds)
assert(s:last(p) == "stop changed" and not q.injury.dressed and Carried.count(r.economy, "bandage") == 2)
-- The own inventory rests while both hands help.
nest(p)
s:send(p, "do bandage 2")
f:action(p, "lay worn 1", "busy")
f:action(p, "drop worn 1 pocket 0", "busy")
assert(Game.action(sim.world, p, sim.players, "cancel"))
f:action(p, "use " .. Kit.at(Kit.worn(p.economy, "back").slots[1], "defi"), "others")
-- The own bandage works from the hand, too.
f:advance(q.economy.rest)
wound("knife")
empty(q)
hold(q)
s:run(1)
f:action(q, "use " .. Kit.at(q.economy.worn, "bandage"), "bandaging")
s:run(Measures.bandage.seconds + 0.1)
assert(q.injury.dressed and Carried.count(q.economy, "bandage") == 1)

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
p.economy.cash, p.economy.pocket = 100000, Kit.fill("pocket", {})
f:visit(p, "krankenhaus")
f:action(p, "buy bandage cash", "bought")
f:visit(p, "klinthospital")
f:action(p, "buy defi cash", "bought")
assert(Kit.count(p.economy.pocket, "bandage") == 1 and Kit.count(p.economy.pocket, "defi") == 1)
