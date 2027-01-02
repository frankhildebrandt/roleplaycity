-- Slipping somebody a thing. Nobody but the sender hears of it, and nothing anybody receives tells who it was.
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Combat = require("games.linden.combat")
local Kit = require("tests.luggage")
local Scene = require("tests.handover.scene")
local Service = require("games.linden.slip.service")
local State = require("games.linden.state")
local Weapons = require("games.linden.combat.weapons")
local s = Scene.new()
local sim, ben, ida, doctor = s.sim, s.ben, s.ida, s.doctor

-- Try without the pause and without the reach of the last attempt. "bag" is a container or a place like "pocket 1".
local function slip(player, peer, bag, id, count)
    id = id or "haze"
    s.f.sent, player.nextSlip, player.state.activity = {}, nil, nil
    s.sim.service:receive(player, ("slip %d %s %d %s"):format(peer.id, type(bag) == "string" and bag or Kit.at(bag, id), count or 0, id))
    local answer = s.f.sent[#s.f.sent]
    assert(answer[1] == player.id)
    return answer[2]
end

-- The map of the officers goes on, and apart from that only the sender hears anything.
local function silent()
    for _, entry in ipairs(s.f.sent) do assert(entry[1] == ben.id or entry[2]:find("^police crew"), entry[2]) end
end

local entries = {}
sim.service.witness = function(entry) entries[#entries + 1] = entry end
s:put(ben, ida.x, ida.z + 1)
s:stock(ben, {haze = 5, apple = 1, pistol = 1})
s:stock(ida, {bread = 1})
local revision, before, seen = ida.economy.revision, Codec.content(ida.economy.pocket), State.encode(ida.state)

-- A part of a stack. The other one gets no message, and their client asks on with the revision it knows.
assert(slip(ben, ida, ben.economy.pocket, "haze", 2) == "slip done 2 × Hafennebel")
silent()
local entry = entries[1]
assert(#entries == 1 and entry.kind == "slip" and entry.culprit.number == ben.number and entry.victim.number == ida.number)
assert(entry.cash == 0 and #entry.items == 1 and entry.items[1].good == "haze" and entry.items[1].count == 2)
assert(Scene.total("haze", ben) == 3 and Scene.total("haze", ida) == 2 and ida.economy.revision == revision)
assert(State.encode(ida.state) == seen and ben.state.activity == 1 and not ben.state.pass)
assert(Codec.content(ida.economy.pocket):sub(1, #before) == before)
s:run(3)
silent()
s.f.sent = {}
s.f:send(ida, "econ " .. revision .. " use " .. Kit.at(ida.economy.pocket, "bread"))
assert(s.f.sent[#s.f.sent][2]:find("state started", 1, true), s.f.sent[#s.f.sent][2])
s.sim.players[ida.id].meal = nil
ida.state.consume, ida.state.consumeAge, ida.state.consumeLeft = nil, nil, nil

-- The state everybody else sees says neither what nor to whom.
assert(slip(ben, ida, ben.economy.pocket, "apple") == "slip done Apfel")
local one = State.encode(ben.state)
s:run(1)
require("games.linden.activities").begin(ben, 1)
assert(State.encode(ben.state) == one)
s:run(1)

-- Somebody in cuffs, asleep, busy or on a chair can be slipped something, but hands in cuffs slip nothing.
for field, value in pairs({cuffs = 2, device = 1, sitting = true}) do
    local old = ida.state[field]
    ida.state[field] = value
    assert(slip(ben, ida, ben.economy.pocket, "haze", 1) == "slip done Hafennebel", field)
    assert(slip(ida, ben, ida.economy.pocket, "haze", 1) == (field == "sitting" and "slip done Hafennebel" or "slip refused busy"), field)
    ida.state[field] = old
    s:run(1)
    s:stock(ben, {haze = 5, pistol = 1})
end

-- Refusals tell nothing about the bags of the other one and change nothing.
local mine, hers = Scene.content(ben), Scene.content(ida)
local function refused(reason, ...)
    local noted, answer = #entries, slip(...)
    assert(answer == "slip refused " .. reason, answer .. " instead of " .. reason)
    silent()
    assert(Scene.content(ben) == mine and Scene.content(ida) == hers and #entries == noted)
end
refused("changed", ben, ida, "pocket 30")
refused("changed", ben, ida, "locker 1")
refused("changed", ben, ida, ben.economy.pocket, "haze", 9)
refused("offline", ben, {id = 99}, "pocket 1")
refused("far", ben, ben, "pocket 1")
s:put(ben, ida.x, ida.z + 1.8)
refused("far", ben, ida, "pocket 1")
s:put(ben, ida.x, ida.z + 1)
ida.state.car = 3
refused("far", ben, ida, "pocket 1")
ida.state.car = nil
s.f.store.failed = true
refused("error", ben, ida, ben.economy.pocket, "haze")
s.f.store.failed = nil
slip(ben, ida, "pocket 30")
s:change(ben, function(e) Kit.pack(e, {apple = 1}) end)
mine = Scene.content(ben)
refused("bag", ben, ida, ben.economy.worn, "pack")
s.sim.service:receive(ben, "slip nonsense")
assert(s.f.sent[#s.f.sent][2] == "slip refused invalid")
-- A failed attempt costs a moment as well, so nobody can flood the server with them.
assert(slip(ben, ida, "pocket 30") == "slip refused changed")
s.sim.service:receive(ben, ("slip %d pocket 30 0 haze"):format(ida.id))
assert(s.f.sent[#s.f.sent][2] == "slip refused wait")
assert(slip(ben, ida, Kit.worn(ben.economy, "back"), "apple") == "slip done Apfel")
s.sim.service:receive(ben, ("slip %d pocket 1 0 haze"):format(ida.id))
assert(s.f.sent[#s.f.sent][2] == "slip refused wait")

-- Full means no room in pockets and closed bags. Neither a hand nor the open holster gives anything away.
s:change(ida, function(e)
    e.pocket, e.worn = Kit.fill("pocket", {spirit = 16}), Bags.new("worn")
    Kit.wear(e, "hip", Kit.fill("holster", {}))
end)
s:stock(ben, {pistol = 1, haze = 5})
mine, hers = Scene.content(ben), Scene.content(ida)
refused("full", ben, ida, ben.economy.pocket, "pistol")
refused("full", ben, ida, ben.economy.pocket, "haze")

-- What everybody sees in a hand or in the open holster has to go into a bag first. A holster inside a bag shows nothing.
s:stock(ida, {})
s:stock(ben, {})
s:change(ben, function(e)
    Kit.wear(e, "hip", Kit.fill("holster", {pistol = 1}))
    Kit.wear(e, "left", Bags.article("apple"))
    assert(not Bags.stow(Kit.pack(e, {}), Kit.fill("holster", {pistol = 1})))
end)
mine, hers = Scene.content(ben), Scene.content(ida)
refused("seen", ben, ida, Kit.worn(ben.economy, "hip"), "pistol")
refused("seen", ben, ida, ben.economy.worn, "apple")
local inner = Kit.worn(ben.economy, "back")
for _, thing in pairs(inner.slots) do inner = thing.slots and thing or inner end
assert(inner.id == "holster" and slip(ben, ida, inner, "pistol") == "slip done Pistole")

-- A drawn pistol keeps its place in the pocket, but everybody sees it in the hand. Anything else can go meanwhile.
s:stock(ida, {})
s:stock(ben, {pistol = 1, apple = 1})
s:run(1)
assert(Combat.toggle(ben, "pistol") == "drawn")
mine, hers = Scene.content(ben), Scene.content(ida)
refused("seen", ben, ida, ben.economy.pocket, "pistol")
assert(Weapons[ben.state.weapon].id == "pistol" and slip(ben, ida, ben.economy.pocket, "apple") == "slip done Apfel")
s:run(1)
Combat.holster(ben)
assert(slip(ben, ida, ben.economy.pocket, "pistol") == "slip done Pistole")

-- Another article has come into the place since the other one looked.
s:stock(ben, {spark = 2})
mine, hers = Scene.content(ben), Scene.content(ida)
refused("changed", ben, ida, "pocket 1", "haze", 1)

-- Two people and one last free field: one of them gets rid of the thing, the other one keeps it.
s:change(ida, function(e)
    e.pocket = Kit.fill("pocket", {spirit = 16})
    e.pocket.slots[next(e.pocket.slots)] = nil
end)
s:change(ida, function(e) assert(not Bags.stow(e.pocket, Bags.article("apple"))) end)
s:stock(ben, {haze = 5})
s:stock(doctor, {spark = 3})
s:put(doctor, ida.x, ida.z - 1)
local first, second = slip(ben, ida, ben.economy.pocket, "haze"), slip(doctor, ida, doctor.economy.pocket, "spark")
assert(first == "slip done 5 × Hafennebel" and second == "slip refused full")
assert(Scene.total("haze", ida) == 5 and Scene.total("haze", ben) == 0 and Scene.total("spark", doctor) == 3 and Scene.total("spark", ida) == 0)

-- Nobody changes a table on which things are being traded.
s:stock(ben, {haze = 5})
s:stock(ida, {haze = 1})
ida.trade = {}
assert(slip(ben, ida, ben.economy.pocket, "haze", 1) == "slip refused busy")
ida.trade = nil

-- The receiver saves or leaves right before and right after.
assert(sim.profiles:save(ida) and slip(ben, ida, ben.economy.pocket, "haze", 1) == "slip done Hafennebel" and sim.profiles:save(ida))
sim:leave(ida.id)
assert(slip(ben, ida, ben.economy.pocket, "haze", 1) == "slip refused offline" and Scene.total("haze", ben) == 4)
ida = s.f:join(4, "Ida")
assert(Scene.total("haze", ida) == 2 and Scene.total("haze", ben) == 4)
s:close()
