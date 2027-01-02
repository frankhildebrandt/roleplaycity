local Boxes = require("games.linden.tenancy.boxes")
local Condition = require("games.linden.replication.condition")
local Fleet = require("games.linden.admin.fleet")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Protocol = require("engine.protocol")
local Recovery = require("games.linden.economy.recovery")
local Road = require("games.linden.ownership.road")
local Scene = require("tests.gamemaster.scene")
local Shelter = require("games.linden.ownership.shelter")
local Shutters = require("games.linden.tenancy.shutters")
local Tuning = require("games.linden.vehicles.tuning")
-- The door of a rented garage and the car behind it never give somebody hidden away, and neither a hidden figure nor a
-- guest role has any use of the keys of the own figure.
local s = Scene.new()
local sim, world = s.sim, s.sim.world
local garage = Boxes[1].units[1]
local lease = world.leases:sign("Ben:0", garage, math.floor(clock.unix()))
world.leases:grant(lease, "Test:0")
s.f:roles(s:player(3), {})

local function at(id, u, v) s:put(id, Boxes.point(garage, u, v)) end
local function use(id)
    sim.tick = sim.tick + 20
    return sim:action(s:player(id), "use")
end
local function raised() return world.open[garage.door] == true and not lease.locked end
local function within(id) return Boxes.holds(garage, s:player(id).x, s:player(id).z) end

-- What the client of somebody else sees: nobody, and a free door.
local function free(id)
    local players = assert(Protocol.readSnapshot(Protocol.snapshot(sim, s:player(id)), Game)).players
    return not players[1] and Shutters.clear(world, garage, players)
end

world.leases:lock(lease, false)
Shutters.follow(world, garage)
at(2, 1.8, 1.2)
at(1, 0, -.2)
assert(use(2) == false and raised(), "The door closes onto somebody")
at(1, 0, 3)
local start = {x = s:player(1).x, z = s:player(1).z}
s:direct("run hide", "started")
at(1, 0, -.2)
assert(free(2) and use(2) and not raised(), "The door gives the hidden figure away")
at(1, 0, 1.2)
assert(not use(1) and not raised(), "Somebody hidden opens a door")
at(1, 0, -1)
assert(not use(1) and not raised())

at(1, 0, 1.5)
local inward = {x = -garage.s, z = -garage.c}
for _ = 1, 90 do
    sim:input(s:player(1), inward)
    sim:step()
end
assert(within(1) and not raised(), "The closed door holds somebody hidden back")

-- The car comes and goes as if nobody was behind the door.
local deed = world.deeds:issue("Ben:0", 2, Tuning.stock, Condition.new, "osttor")
assert(use(2) and raised())
Road.bring(world, deed, {id = Fleet.available(world.vehicles, nil, deed.kind), pose = Fleet.clear(world, deed.kind, garage.bay)})
at(1, 0, -3.25)
assert(deed.car and use(2) and not raised() and not deed.car, "The car stays on the road for a hidden figure")
assert(use(2) and deed.car, "The car does not come back onto a hidden figure")
at(3, 1.5, -3)
assert(use(2) and deed.car, "Somebody visible keeps the car on the road")
at(3, 20, 1)
Shelter.update(sim.service)
assert(not deed.car and not raised())

-- No shelf opens either, and the figure appears again where it began.
at(1, 1.4, -3)
s:ask(1, "econ view cupboard-1")
assert(#s:heard(1, ".") == 0)
s:direct("stop hide", "ended")
assert(math.abs(s:player(1).x - start.x) < 1 and math.abs(s:player(1).z - start.z) < 1)
assert(s.f:action(s:player(1), "view", "ready"))

-- A guest role starts behind the door of the own figure. The keys stay with that one, so only the way out is left, like
-- for every visitor.
local role = "run role 30 " .. Holdings.basic(s:player(2).state.look) .. " Jonte Ahlers"
at(1, 1.4, -3)
assert(s.f:action(s:player(1), "view cupboard-1", "ready").ground)
local x, z = s:player(1).x, s:player(1).z
local function there(id) return math.abs(s:player(id).x - x) < .01 and math.abs(s:player(id).z - z) < .01 end
s:direct(role, "started")
assert(s:player(1).guest and there(1) and not next(s:inbox(1).homes.keys))
s.f:action(s:player(1), "view cupboard-1", "gone")
at(1, 0, 1.2)
assert(not use(1) and not raised(), "A guest opens the door from outside")
at(1, 1.4, -1)
assert(use(1) and raised(), "A guest is locked in")
assert(not use(1) and raised(), "A guest closes the door")
at(2, 1.8, 1.2)
at(1, 20, 1)
assert(use(2) and not raised())
s:direct("stop role", "ended")
assert(there(1) and not s:player(1).guest and not raised(), "The own figure has to stay behind its door")

-- Nobody comes back behind a door that somebody else has closed meanwhile, not even by fainting while hidden.
local function sign(name)
    if lease then
        world.leases:finish(lease)
        world.leases:forget(lease)
    end
    lease = world.leases:sign(name, garage, math.floor(clock.unix()))
    Shutters.follow(world, garage)
end
local function outside(what)
    local me = s:player(1)
    assert(not me.hidden and not me.guest and not within(1) and Boxes.near(me) == garage, what)
    assert(not world:blocked(me.x, me.z, Game.radius), what)
end
local ways = {
    role = {role, function() s:direct("stop role", "ended") end},
    hide = {"run hide", function() s:direct("stop hide", "ended") end},
    faint = {"run hide", function() Recovery.collapse(sim.service, s:player(1)) end},
}
for what, way in pairs(ways) do
    local function absent(start, change)
        world.leases:lock(lease, start)
        Shutters.follow(world, garage)
        at(1, 1.4, -3)
        s:direct(way[1], "started")
        at(1, 20, 1)
        change()
        way[2]()
        s:player(1).state.ragdoll = nil
        s:wait(1)
    end
    sign("Ben:0")
    absent(false, function() sign("Ida:0") end)
    outside(what .. " under a new contract")
    absent(false, function()
        world.leases:lock(lease, true)
        Shutters.follow(world, garage)
    end)
    outside(what .. " behind a door that was open")
    absent(true, function() end)
    assert(within(1), what .. " behind a door that was closed before")
end
