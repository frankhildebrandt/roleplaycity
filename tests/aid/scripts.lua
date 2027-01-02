-- The clinic on duty writes prescriptions, the patient finds them in the bag.
local Carried = require("games.linden.economy.carried")
local Kit = require("tests.luggage")
local Scene = require("tests.aid.scene")
local Wounds = require("games.linden.combat.wounds")
local s = Scene.new()
local p, q = s.helper, s.patient
local inbox = s.f.inbox[q.id]

local function has(id) return Carried.count(q.economy, id) end

local function offers()
    s:run(1.1)
    s:treat("look")
    return s:last(p):match("%S+$")
end

local function refused(id, reason)
    s:send(p, "do " .. id .. " 2")
    assert(not p.care and s:last(p) == "stop " .. reason, id .. ": " .. tostring(s:last(p)))
end

-- Nobody else may prescribe, and a scratch needs nothing.
q.wounds, q.injury = Wounds.severe, {}
assert(not offers():find("relief"))
refused("relief", "fine")
p.state.duty = 7
q.wounds = Wounds.hurt - 1
refused("relief", "fine")

q.wounds, q.injury = Wounds.severe, {lasting = 600}
q.economy.pocket = Kit.fill("pocket", {water = 1})
assert(offers():find("relief:ok,seeruh:ok,windstille:ok,tiefblau:ok,germs:ok"))
local revision = q.economy.revision
s:treat("relief")
assert(has("painscript") == 1 and q.economy.revision == revision + 1 and inbox.economy == nil)
assert(not Carried.find(p.economy, "painscript"))
s:treat("germs")
assert(has("germscript") == 1)
s:treat("tiefblau")
assert(has("tiefblauscript") == 1 and has("windstillescript") == 0)
-- One of each is enough until it has been redeemed.
local list = offers()
assert(not list:find("relief") and not list:find("germs") and not list:find("tiefblau") and list:find("windstille"), list)
refused("relief", "fine")

-- Full bags, a failed save and somebody unconscious get no paper.
q.economy.pocket = Kit.fill("pocket", {apple = 32})
s:send(p, "do relief 2")
s:run(3.1)
assert(s:last(p) == "stop full" and has("painscript") == 0)
q.economy.pocket = Kit.fill("pocket", {})
s:send(p, "do relief 2")
s.f.store.failed = true
s:run(3.1)
s.f.store.failed = false
assert(s:last(p) == "stop changed" and has("painscript") == 0)

-- A painkiller hides the injury from strangers. The clinic still sees a bandage, and inside its own building it examines
-- everybody but colleagues.
local Reach = require("games.linden.aid.reach")
q.wounds, q.injury, q.relief = Wounds.severe, {}, {levels = 2, remaining = 600}
s:run(1.1)
assert(not q.state.influence and not Reach.needs(p, q))
q.injury.dressed = true
s:run(1.1)
assert(Reach.needs(p, q))
p.state.duty = nil
assert(not Reach.needs(p, q))
p.state.duty = 7
local Stations = require("games.linden.jobs.stations")
local at = Stations.at
Stations.at = function() return 2 end
q.injury.dressed, q.state.dressed = nil, nil
assert(Reach.needs(p, q))
q.state.duty = 7
assert(not Reach.needs(p, q))
q.state.duty, Stations.at = nil, at
q.relief = nil

q.economy.rest = 100
refused("relief", "fine")
