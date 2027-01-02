-- Whatever happens in between, no parcel stays behind and none pays twice.
local Bags = require("games.linden.economy.bags")
local Kit = require("tests.luggage")
local Profiles = require("engine.profiles")
local Record = require("games.linden.economy.record")
local Scene = require("tests.errands.scene")
local Terms = require("games.linden.errands.terms")

local directory = os.tmpname()
os.remove(directory)
assert(os.ensureDirectory(directory))

-- Nora carries one in her hand and one in the backpack, a third lies on the ground inside a sports bag.
local function load(s, p)
    s:board(p)
    p.economy.worn = Bags.new("worn")
    Kit.wear(p.economy, "back", Kit.pack(p.economy, {}))
    for _ = 1, 3 do s:take(p, "kcpd", "taken kcpd") end
    assert(Scene.count(p.economy) == 3)
end

local s = Scene.new(Profiles.new(directory))
local nora = s.f:join(1, "Nora")
load(s, nora)
s:put(nora, 84, 13044)
s.f:action(nora, "lay worn 3", "laid")
s:put(nora, 80, 13044)
s.f:action(nora, "lay worn 1", "laid")
assert(Scene.count(nora.economy) == 1 and s:total() == 3)

-- A lost connection keeps the order. The same parcel still pays.
s.f.sim:leave(nora.id)
nora = s.f:join(1, "Nora")
s:pass()
assert(Scene.count(nora.economy) == 1 and s.f.inbox[1].errands.carried.kcpd == 1)
local cash = nora.economy.cash
s:visit(nora, "kcpd")
s:ask(nora, "deliver", "paid kcpd 1")
assert(nora.economy.cash == cash + Terms.pay)

-- The server ends without a goodbye. Afterwards the ground is empty apart from the backpack, which lost its parcel.
s = Scene.new(Profiles.new(directory))
nora = s.f:join(1, "Nora")
assert(nora.economy.cash == cash + Terms.pay)
s:put(nora, 84, 13044)
s.f.sim.service:look()
s:pass()
assert(s:total() == 0)
local bags = 0
s.f.sim.service.ground:around(nora.x, nora.z, 20, function(_, entry)
    assert(entry.bag.id == "pack" and not next(entry.bag.slots))
    bags = bags + 1
end)
assert(bags == 1)

-- What somebody held at the end of the server vanishes as they come back, also from the locker, and pays nothing.
load(s, nora)
nora.economy.locker = Bags.new("locker")
local hand = Kit.worn(nora.economy, "left")
nora.economy.worn.slots[3], nora.economy.locker.slots[1] = nil, hand
assert(s.f.sim.profiles:save(nora))
s = Scene.new(Profiles.new(directory))
nora = s.f:join(1, "Nora")
assert(Scene.count(nora.economy) == 0 and nora.economy.locker and Kit.worn(nora.economy, "back"))
cash = nora.economy.cash
s:visit(nora, "kcpd")
s:ask(nora, "deliver", "refused recipient")
assert(nora.economy.cash == cash)

-- While saving fails the void parcel stays worthless and goes with the next look.
load(s, nora)
s.f.sim.service.errands.open = {}
nora.parcels = nil
s = {f = s.f}
setmetatable(s, Scene)
local write = os.replace
os.replace = function() return false end
s:pass()
assert(Scene.count(nora.economy) == 3)
-- It holds nobody back either.
local Errands, said = require("games.linden.errands.service"), #s.f.sent
assert(not Errands.holds(s.f.sim.world, nora) and #s.f.sent == said)
s:visit(nora, "kcpd")
s:ask(nora, "deliver", "refused recipient")
os.replace = write
s:pass()
assert(Scene.count(nora.economy) == 0)

-- Half an hour later everything is over: on the person, in a bag and on the ground, also for those who watch.
s:pass(Terms.time)
load(s, nora)
s:put(nora, 84, 13040)
s.f:action(nora, "lay worn 3", "laid")
local emil, inbox = s.f:join(2, "Emil")
s:put(emil, 86, 13040)
s.f.sim.service:look()
assert(next(inbox.ground))
local known = 0
for _, item in pairs(inbox.ground) do if item.id == "parcel" then known = known + 1 end end
assert(known == 1)
s:pass(Terms.time)
s.f.sim.service:look()
for _, item in pairs(inbox.ground) do assert(item.id ~= "parcel") end
assert(s:total() == 0 and not next(s.f.sim.service.errands.open))
assert(s.f.inbox[1].alert.detail:find("zurück im Lager"))
assert(Record.decode(Record.encode(nora.economy)))
