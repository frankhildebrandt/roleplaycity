local Fixture = require("tests.admin.fixture")
local Game = require("games.linden")
local Needs = require("games.linden.economy.needs")
local Gravity = require("games.linden.gravity")
local f, p, inbox = Fixture()
local sim, world = f.sim, f.sim.world

local function move(ticks, x, z, up, down)
    for _ = 1, ticks do
        sim:input(p, {x = x, z = z, run = up, control = down})
        sim:step()
    end
end

-- Keep the safe departure point through checkpoints, even when crossing a closed facade.
p.x, p.z, p.yaw = -1, 2, 0
local saved = assert(Game.profile.encode(p))
f:admin(p, "flight fly", "updated")
move(12, 0, -1)
assert(p.z > 0 and p.z < 1 and not world:blocked(p.x, p.z, Game.radius))
assert(not Game.action(world, p, sim.players, "jump") and not Game.action(world, p, sim.players, "use"))
f:admin(p, "flight noclip", "updated")
move(2, 0, -1)
assert(world:blocked(p.x, p.z, Game.radius))
f:admin(p, "flight fly", "space")
assert(inbox.admin.mode == "noclip" and not world.occupants.members[p])
move(5, 0, -1)
assert(p.z < -1)
local restored = Game.spawn(1, p.name)
assert(Game.profile.restore(world, restored, {}, Game.profile.encode(p), Game.radius))
assert(restored.x == -1 and restored.z == 2 and not restored.flight)
f:admin(p, "flight off", "landed")
assert(p.z < -1 and not p.flight and not p.state.lift and world.occupants.members[p])

p.x, p.z, p.yaw = -1, 2, 0
f:admin(p, "flight fly", "updated")
move(30, 0, 0, true)
assert(math.abs(p.state.lift-3) < 1e-6 and Game.state.decode(Game.state.encode(p.state)).lift == 3)
move(420, 0, 0, true)
assert(p.state.lift == 40 and Game.state.decode(Game.state.encode(p.state)).lift == 40)
move(10, 0, 0, false, true)
assert(math.abs(p.state.lift-39) < 1e-6)
move(20, 1, 0)
assert(p.x > 4)
f:roles(p, {})
assert(not p.flight and not p.admin and not inbox.admin and p.x == -1 and p.z == 2)
assert(not p.state.lift and not p.move and not p.vertical)
f:roles(p, {leadership = true})
f:admin(p, "flight noclip", "updated")
p.x, p.z = world.grid.edge - 0.4, 0
move(1, 1, 0)
assert(p.x < world.grid.edge)
f:admin(p, "flight off", "returned")
assert(p.x == -1 and p.z == 2 and not p.flight)
assert(saved ~= Game.profile.encode(p), "Time should still pass while flying")

-- Freeze needs and risks without clearing them or the salary clock. A hard landing stays upright.
local e = p.economy
e.hunger, e.thirst, e.effect, e.remaining, e.risk = 11, Needs.thirst-1, "beer", 4, 1
local before, online = Game.profile.encode(p), e.online
f:admin(p, "immortal 1", "updated")
assert(before == Game.profile.encode(p))
f:advance(8)
assert(inbox.conditions.frozen == 4 and inbox.conditions.effect == "beer")
assert(e.online == online+8 and e.hunger == 11 and e.thirst == Needs.thirst-1 and e.risk == 1 and e.rest == 0)
p.state.lift, p.vertical = 0.01, -8
Gravity.step(world, p, world:height(p.x,p.z), 1/60, Game.radius)
assert(not p.state.ragdoll and not p.state.lift)
f:admin(p, "immortal 0", "updated")
assert(not inbox.conditions.frozen and math.ceil(inbox.conditions.expires - clock.now()) == 4)
f:admin(p, "flight fly", "updated")
f:advance(1)
assert(e.rest == Needs.recovery and p.state.ragdoll and not p.flight and inbox.admin.mode == "off")
f:admin(p, "immortal 1", "busy")
f:advance(Needs.recovery)
f:admin(p, "immortal 1", "updated")
f:admin(p, "flight noclip", "updated")
move(3, 0, -1, true)
local x, z = p.flight.x, p.flight.z
sim:leave(p.id)
p, inbox = f:join(1, "Test")
assert(not p.admin and not p.flight and not p.state.lift and not inbox.admin and p.x == x and p.z == z)
f:advance(1)
assert(p.economy.hunger == e.hunger+1)

-- A model's actual roof height matters to both the car and the flying actor.
local Collision = require("games.linden.vehicles.collision")
local truck = world.vehicles.list[12]
f:roles(p, {leadership=true})
f:admin(p, "flight noclip", "updated")
p.x, p.z = truck.x, truck.z
p.state.lift = truck.y + truck.spec.height - 0.02 - world:height(p.x,p.z)
assert(not Collision.blocked(world.vehicles, truck, truck.x, truck.y, truck.z, truck.yaw))
f:admin(p, "flight fly", "space")
p.state.lift = p.state.lift+0.04
f:admin(p, "flight fly", "updated")
move(2, 0, 0, false, true)
assert(p.state.lift > truck.spec.height)
p.state.lift = p.state.lift-0.10
assert(Collision.blocked(world.vehicles, truck, truck.x, truck.y, truck.z, truck.yaw))
f:roles(p, {})
