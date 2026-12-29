local Fixture = require("tests.housing.fixture")
local Game = require("games.linden")
local Homes = require("games.linden.housing.homes")
local Access = require("games.linden.housing.access")
local identity = require("games.linden.life.identity")
local f, flat = Fixture.new(), Homes[1]
local owner, peer = f:join(1, "Nora"), f:join(2, "Emil")
local world, players = f.world, f.sim.players
local function key()
    Fixture.connect(owner, peer)
    f:send(owner, flat, "grant " .. peer.number, "granted")
    return "revoke " .. f:lease(flat).keys[identity(peer)].ticket
end
local function use(p, verb)
    assert(Game.interaction(world, p, players) == verb, verb)
    assert(Game.action(world, p, players, "use"))
end
local function outside(p)
    assert(not p.state.bed and not p.state.sitting and not p.seatObject and not p.standing)
    assert(not Homes.at(p.x, p.z) and not world:blocked(p.x, p.z, Game.radius))
    assert(Access.restricted(f.service, p, flat))
end

f:at(owner, -3.72, -3.47)
f:send(owner, flat, "rent", "rented")
local revoke = key()
f:at(peer, -1.38, -3.05)
use(peer, "open")
f:advance(60)
Game.step(world, peer, nil, 1)
f:at(peer, -2.66, -1.68)
f:send(peer, flat, "set 1 table", "denied")
f:send(owner, flat, "set 1 table", "blocked")
assert(#world.dynamic.moved == 0)
f:at(peer, -3.6, -1.68)
for _, action in ipairs({"set 0 chair", "set 1 unknown", "set 4 stool", "set 01 chair", "set 1 table 42"}) do
    f:send(owner, flat, action, "invalid")
end
f:send(owner, flat, "set 1 chair", "placed")
local placed = f:lease(flat)
f:send(owner, flat, "set 1 chair", "placed")
f:send(owner, flat, "set 2 empty", "removed")
assert(f:lease(flat) == placed)
use(peer, "sit")
local chair = peer.seatObject
assert(chair.shape.id == "motel_sessel")
f:send(owner, flat, "set 1 empty", "blocked")
f:send(owner, flat, "set 1 music", "blocked")
f:send(owner, flat, "set 2 plant", "placed")
assert(peer.seatObject == chair and world.dynamic.moved[1] == chair)
local write = f.store.writeGroup
f.store.writeGroup = function() return false end
f:send(owner, flat, "set 2 lamp", "error")
f:send(owner, flat, revoke, "error")
f:send(owner, flat, "quit", "error")
assert(f:lease(flat).items[2] == "plant" and peer.seatObject == chair and Access.role(f.service, peer, flat) == "key")
f.store.writeGroup = write
f:send(owner, flat, revoke, "revoked")
outside(peer)
f:send(owner, flat, "set 1 empty", "removed")
assert(not world:blocked(chair.x, chair.z, Game.radius))

-- A reserved stand-up point is protected, even if the body is resting on the other side of a chair.
revoke = key()
f:at(peer, -3.6, -1.68)
peer.standing = {x = chair.x, z = chair.z, yaw = peer.yaw}
f:send(owner, flat, "set 1 stool", "blocked")
peer.standing = nil
f:at(peer, -6.82, -6.60)
use(peer, "rest")
f:send(owner, flat, revoke, "revoked")
outside(peer)

-- Restore an offline visitor's saved inside position only while their original grant is still valid.
revoke = key()
f:at(peer, -6.82, -6.60)
f:leave(peer)
peer = f:join(3, "Emil")
assert(Homes.at(peer.x, peer.z) == flat)
f:leave(peer)
f:send(owner, flat, revoke, "revoked")
peer = f:join(2, "Emil")
outside(peer)
key()
f:at(peer, -6.82, -6.60)
use(peer, "rest")
f:send(owner, flat, "set 1 chair", "placed")
f:at(owner, -3.6, -1.68)
use(owner, "sit")
f:send(owner, flat, "quit", "released")
assert(not owner.state.sitting and not owner.seatObject and not peer.state.bed and not peer.standing)
assert(not Homes.at(peer.x, peer.z) and not Homes.at(owner.x, owner.z))
assert(#world.dynamic.moved == 0 and not next(f:lease(flat).keys))
print("PASS housing furnishing, retained seats, conflict checks, revoked beds and saved positions")
