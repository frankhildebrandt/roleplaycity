local Fixture = require("tests.housing.fixture")
local Game = require("games.linden")
local Homes = require("games.linden.housing.homes")
local Access = require("games.linden.housing.access")

-- Walk through the actual moving panel and test membership independently of its global open bit.
local function cross(f, player, flat, entering)
    local side = flat.door.x < 0 and -1 or 1
    local x, z = Homes.point(flat.site, flat.door.x + (entering and side or -side)*.82, flat.door.z)
    f.world:move(player, x-player.x, z-player.z, Game.radius)
    f.world.occupants:update(player)
    return (player.x-x)^2+(player.z-z)^2 < .0001
end

for _, flat in ipairs(Homes) do
    local f = Fixture.new()
    local tenant, guest, third = f:join(1, "Nora"), f:join(2, "Emil"), f:join(3, "Mira")
    local door = assert(f.service.doors[flat.id])
    local side = flat.door.x < 0 and -1 or 1
    local function mat(p) f:at(p, side*1.36, flat.door.z) end
    local function use(p) return Game.action(f.world, p, f.sim.players, "use") end
    mat(tenant)
    f:at(guest, side*4.2, flat.door.z)
    f:send(tenant, flat, "rent", "rented")
    assert(not Homes.at(guest.x, guest.z) and not f.world:blocked(guest.x, guest.z, Game.radius))
    f:at(guest, 0, -11.3)
    assert(use(tenant) and f.world.open[door.id])
    f:advance(60)
    assert(cross(f, tenant, flat, true))
    f:at(tenant, side*4.2, flat.door.z)
    Game.step(f.world, tenant, nil, 2)
    mat(guest)
    assert(not cross(f, guest, flat, true) and not Homes.at(guest.x, guest.z))
    mat(guest)
    assert(not use(guest) and f.world.open[door.id])
    local ticket = assert(f.service.bell.visits[guest]).ticket
    f:send(guest, flat, "ring", "pending")
    f:send(third, flat, "admit " .. ticket, "denied")
    f:send(tenant, flat, "admit " .. ticket, "opened")
    f:send(tenant, flat, "admit " .. ticket, "expired")
    assert(cross(f, guest, flat, true))
    f:advance(6)
    mat(third)
    assert(not cross(f, third, flat, true))
    f:at(third, 0, -11.3)
    f:advance(46*60)
    assert(Access.role(f.service, guest, flat) == "guest" and not f.world.open[door.id])
    assert(use(guest))
    f:advance(60)
    assert(cross(f, guest, flat, false))
    assert(not cross(f, guest, flat, true))
    f:advance(6)
    assert(not f.service.bell.visits[guest])
    mat(guest)
    Game.step(f.world, guest, nil, 2)
    f:advance(6*60)
    assert(not f.world.open[door.id])
    assert(not use(guest) and not f.world.open[door.id])
    ticket = f.service.bell.visits[guest].ticket
    f:send(tenant, flat, "admit " .. ticket, "opened")
    f:advance(60)
    assert(f.world.open[door.id] and cross(f, guest, flat, true))
    f:advance(6)
    f:send(tenant, flat, "quit", "released")
    assert(not f:lease(flat).tenant and not f.service.bell.visits[guest])
    for _, p in ipairs({tenant, guest}) do
        assert(not Homes.at(p.x, p.z) and not f.world:blocked(p.x, p.z, Game.radius))
        assert(not f.world.occupants:occupied(p, p.x, p.z, f.world:height(p.x, p.z)))
    end
    assert(not f.world.open[door.id] and not f.world.restricted(third, door.x, door.z))
end

-- A ringing caller has to stay at the door. Losing a connection or advancing the clock invalidates a ticket.
local f, flat = Fixture.new(), Homes[1]
local owner, peer = f:join(1, "Nora"), f:join(2, "Mira")
f:at(owner, -.4, -1.32)
f:send(owner, flat, "rent", "rented")
f:send(peer, flat, "ring", "door")
f:at(peer, 1.34, -3.05)
f:send(peer, flat, "ring", "door")
f:at(peer, -1.34, -3.05)
f:send(peer, flat, "ring", "rang")
local ticket = f.service.bell.visits[peer].ticket
f:at(peer, 0, -11.3)
f:send(owner, flat, "admit " .. ticket, "expired")
f:at(peer, -1.34, -3.05)
f:send(peer, flat, "ring", "wait")
f:advance(10*60)
f:send(peer, flat, "ring", "rang")
ticket = f.service.bell.visits[peer].ticket
f:send(owner, flat, "decline " .. ticket, "declined")
assert(not f.service.bell.visits[peer])
f:advance(10*60)
f:send(peer, flat, "ring", "rang")
ticket = f.service.bell.visits[peer].ticket
f:advance(45*60)
f:send(owner, flat, "admit " .. ticket, "expired")
f:send(peer, flat, "ring", "rang")
ticket = f.service.bell.visits[peer].ticket
f:leave(peer)
peer = f:join(2, "Emil")
f:at(peer, -1.34, -3.05)
f:send(owner, flat, "admit " .. ticket, "expired")
f:send(peer, flat, "ring", "rang")
f:leave(owner)
assert(not f.service.bell.visits[peer])
f:advance(10*60)
f:send(peer, flat, "ring", "silent")
print("PASS housing doors, tailgating, entry, timed closure, ringing, consent and safe exit")
