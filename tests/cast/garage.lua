local Bags = require("games.linden.economy.bags")
local Boxes = require("games.linden.tenancy.boxes")
local Containers = require("games.linden.tenancy.containers")
local Cupboard = require("games.linden.tenancy.cupboard")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Scene = require("tests.cast.scene")
local Shutters = require("games.linden.tenancy.shutters")
-- What one figure rents and stores, and whatever waits for it at the City Hall, is closed to every other figure of the
-- account. Whoever leaves behind the door of a garage comes back to a place where nobody is stuck.
local s = Scene.new()
local sim, world = s.sim, s.sim.world
local service, leases = sim.service.tenancy, world.leases
local second = s:create("Mila Sand", 41)
assert(s:figure("play 1") == nil)
local garage, container = Boxes[1].units[1], Containers[1].units[1]
local lease = leases:sign("Test:0", garage, math.floor(clock.unix()))

local function use()
    sim.tick = sim.tick + 20
    return sim:action(s:player(1), "use")
end
local function look(status) return s.f:action(s:player(1), "view cupboard-1", status).ground end
local function fill(unit, place) assert(not Bags.stow(service.cupboards:of("Test", unit.id, place).bag, Bags.article("salve"))) end
local function counter()
    s:put(1, Cupboard.counter.x, Cupboard.counter.z + 1)
    assert(Cupboard.collects(s:player(1)))
end
local function at(u, v) s:put(1, Boxes.point(garage, u, v)) end

-- The first figure has a garage with something on the shelf. Another thing waits since the contract of a container ended.
fill(garage, "garage1")
fill(container, "container1")
Shutters.follow(world, garage)
service:tell(s:player(1))
assert(#s:inbox(1).homes.waiting == 1 and s:inbox(1).homes.keys[garage.id].mine)
counter()
assert(next(look("ready").slots))
at(1.4, -3)
assert(next(look("ready").slots))

-- The second one has nothing of all that, neither on the phone nor on the spot.
assert(s:figure("play 2") == nil)
local homes = s:inbox(1).homes
assert(#homes.waiting == 0 and not next(homes.keys) and homes.city[garage.id] == "locked")
assert(#service.cupboards:waiting(second.name) == 0 and #leases:all(second.name .. ":0") == 0)
counter()
look("gone")
at(0, 1.2)
assert(not use() and lease.locked)
for _, request in ipairs({"lend " .. garage.id .. " " .. s:player(2).number, "quit " .. garage.id}) do s:ask(1, "homes " .. request) end
assert(leases:of("Test:0", garage.id) == lease and not next(lease.keys))
at(1.4, -3)
look("gone")

-- Both come back behind the closed door: the first one has its key, the second one is a stranger and stands outside.
local function inside() return Boxes.holds(garage, s:player(1).x, s:player(1).z) end
local function outside()
    local me = s:player(1)
    return not inside() and Boxes.near(me) == garage and not world:blocked(me.x, me.z, Game.radius)
end
assert(s:figure("play 1") == nil and inside() and next(look("ready").slots) and lease.locked)
assert(s:figure("play 2") == nil and outside(), "A figure is back behind the door of another one")
assert(s:figure("play 1") == nil)
s:rejoin(1)
assert(inside() and lease.locked)
at(1.4, -1)
assert(use() and not lease.locked and use() and lease.locked and inside(), "The own door does not move from inside")

-- Meanwhile somebody else rents the garage. The first figure also comes back in front of it, by a change or a login.
for _, back in ipairs({function() assert(s:figure("play 1") == nil) end, function() s:rejoin(1) end}) do
    lease = leases:sign("Test:0", garage, math.floor(clock.unix()))
    at(1.4, -3)
    assert(s:figure("play 2") == nil)
    leases:finish(lease)
    leases:forget(lease)
    lease = leases:sign("Ida:0", garage, math.floor(clock.unix()))
    back()
    assert(s:player(1).name == "Test" and outside(), "The figure is locked in")
    leases:finish(lease)
    leases:forget(lease)
end

-- The picture of the client follows the doors through every change of the figure, without a new connection.
local picture = {}
s:inbox(1):enter(picture)
s:grant(1, {team = true, gamemaster = true})
lease = leases:sign("Ben:0", garage, math.floor(clock.unix()))
Shutters.follow(world, garage)
s:put(2, Boxes.point(garage, 0, 1.2))
local function moves(what)
    for _ = 1, 2 do
        sim.tick = sim.tick + 20
        assert(sim:action(s:player(2), "use") and Shutters.raised(picture, garage) == not lease.locked, what)
    end
end
at(20, 1)
moves("connection")
assert(s:figure("play 2") == nil)
moves("figure")
s:direct("run role 30 " .. Holdings.basic(s:player(2).state.look) .. " Jonte Ahlers", "started")
moves("role")
s:direct("stop role", "ended")
moves("return")
