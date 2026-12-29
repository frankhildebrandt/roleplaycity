local fixture = require("tests.partners.fixture")
local Catalog = require("games.linden.partners.catalog")
local Access = require("games.linden.partners.access")

-- Only the invited person can start a pair, and both can stop it without moving either player.
local f, a, b, one, two = fixture()
local c, other = f:join(3, "Lea")
local firstYaw, secondYaw = a.yaw, b.yaw
local key = f:offer("shake")
assert(one.current.name == b.characterName and two.current.name == a.characterName and not other.partners.current)
assert(not a.state.partner and not b.state.partner and a.yaw == firstYaw and b.yaw == secondYaw)
f:request(a, "accept " .. key)
f:request(c, "accept " .. key)
f:request(b, "accept " .. key .. "0")
f:request(c, f:payload(b, "hug"))
assert(not a.state.partner and not b.state.partner and not c.partnership)
f:request(b, "decline " .. key)
f:done()
f:update(180)
local nextKey = f:offer("hug")
assert(nextKey ~= key)
f:request(b, "accept " .. key)
assert(not a.state.partner)
f:request(b, "accept " .. nextKey)
assert(one.current.running and two.current.running)
local pair = f:snapshot()
assert(pair[1].state.partner.peer == b.id and pair[b.id].state.partner.peer == a.id)
assert(pair[1].state.partner.lead and not pair[b.id].state.partner.lead)
assert(a.x == 0 and b.x == 1 and a.z == 5 and b.z == 5 and math.sin(a.yaw) == -1 and math.sin(b.yaw) == 1)
f:request(c, "cancel " .. nextKey)
assert(b.state.partner)
f:request(a, "cancel " .. nextKey)
f:done()

for _, action in ipairs(Catalog.gestures) do
    f, a, b = fixture()
    f:start(action)
    f:update(Catalog.duration(action)-1)
    assert(a.state.partner.action == action and a.state.partner.start == b.state.partner.start)
    f:update(1)
    f:done()
end

-- No fresh input may revive an expired prompt. Movement remains free before and after consent.
for _, running in ipairs({false, true}) do
    f, a, b = fixture()
    key = f:offer("dance")
    if running then f:request(b, "accept " .. key) end
    f.sim:input(b, {x = 1, z = 0})
    f.sim:step()
    assert(b.x > 1 and a.x == 0)
    f:done()
end
f, a, b = fixture()
key = f:offer("shake")
f.sim.tick = f.sim.tick + Catalog.wait*60
f:request(b, "accept " .. key)
f:done()
f:offer("dance")
f:update(Catalog.wait*60)
f:done()

-- Test a real closed door as well as a low obstruction which leaves the eye ray open.
f, a, b = fixture()
a.z, b.z, b.x = -0.5, 0.5, 0
assert(not Access.distance(f.sim.world, a, b))
a.z, b.z, b.x = 5, 5, 1
local world = f.sim.world
for _, field in ipairs({"car", "device", "sitting", "activity", "lift", "carry", "bed", "climb", "ragdoll", "wave"}) do
    local old = b.state[field]
    b.state[field] = 1
    assert(not Access.ready(b), field)
    b.state[field] = old
end
assert(Access.distance(world, a, b))
local key = f:offer("hug")
world.trace = function(_, from) return from.y < 1.2 and 0.5 or 1 end
f:request(b, "accept " .. key)
f:done()
world.trace = nil
world.height = function(_, x) return x*0.13 end
assert(not Access.distance(world, a, b))
world.height, b.state.floor = nil, 1
assert(not Access.distance(world, a, b))
b.state.floor, b.x = 0, 1.16
assert(not Access.distance(world, a, b))
b.x = 0
assert(not Access.distance(world, a, b))
b.x = 1
f:update(180)
f:start("dance")
world.trace = function() return 0.25 end
f:update(6)
f:done()

-- A wall beside the pair still permits a handshake but leaves no space for the dance step.
f, a, b, one = fixture()
local previous = f.sim.world.solids
local wall = {x = 0.5, z = 5.41, w = 3, d = 0.10, h = 2.4}
function f.sim.world:solids(l, back, r, front, visit)
    if front >= wall.z - wall.d/2 and visit(wall) then return true end
    return previous(self, l, back, r, front, visit)
end
assert(Access.distance(f.sim.world, a, b, "shake"))
f:request(a, f:payload(b, "dance"))
f:done()
assert(one.notice.text:match("seitlich"))

-- Stale choices and approvals cannot attach to a new connection, even under the same name.
f, a, b = fixture()
local old = f:payload(b, "shake")
key = f:offer("dance")
f.sim:leave(b.id)
f:done()
local replacement = f:join(b.id, b.name)
replacement.x, replacement.z = 1, 5
f:update(180)
f:request(a, old)
f:request(replacement, "accept " .. key)
assert(not replacement.partnership and not a.partnership)
