local Chassis = require("games.linden.vehicles.chassis")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Needs = require("games.linden.economy.needs")
local Plan = require("games.linden.walkways.plan")
local Rest = require("games.linden.rest")
local f = Fixture.new()
local p = f:join(1, "Nora")
local sim, world = f.sim, f.sim.world

local function fall()
    p.economy.thirst, p.economy.ticks = Needs.thirst-1, 59
    sim:input(p, {x = 0, z = -1})
    sim:step()
    assert(p.economy.rest == Needs.recovery and p.state.ragdoll and not p.move and p.speed == 0)
    assert(not p.state.car and not p.state.sitting and not p.state.bed and not p.standing and not p.seatObject)
    assert(not p.state.carry and not p.state.activity and not p.state.lift and not p.state.climb and not p.transfer)
    assert(not world:blocked(p.x, p.z, Game.radius) and not world.vehicles:blocked(p.x, p.z, Game.radius))
    assert(Game.state.decode(Game.state.encode(p.state)).ragdoll and Game.profile.encode(p))
    f:advance(Needs.recovery)
    assert(not p.state.ragdoll and p.economy.rest == 0)
end

local car = world.vehicles.list[1]
p.x, p.z = Chassis.point(car, -1.48, 0)
assert(Game.action(world, p, sim.players, "ride") and car.driver == p.id)
car.speed = 6
fall()
assert(not car.driver and car.speed == 0 and car.steer == 0)
p.x, p.z = -2.1, -2.6
assert(Game.action(world, p, sim.players, "use") and p.state.sitting)
local guest = f:join(2, "Emil")
guest.x, guest.z = p.standing.x, p.standing.z
fall()
assert((p.x-guest.x)^2 + (p.z-guest.z)^2 >= (2*Game.radius)^2)
sim:leave(guest.id)

local bed = Rest.get(world, 1)
p.x, p.z = bed:point(0, bed.halfLength + .45)
assert(Rest.use(world, p, sim.players) and p.state.bed)
fall()
local site = Plan.sites[1]
p.x, p.z = Plan.point(site, .62, 1.44)
sim:step()
assert(Game.action(world, p, sim.players, "use") and p.state.climb)
for _ = 1, 200 do sim:step() end
assert(p.state.grip == 1)
fall()

local chair
for _, body in ipairs(world.dynamic.list) do
    if body.item.shape.id == "bugholzstuhl" and math.abs(body.x + 5.06) < .02 and body.z > 2 then
        chair = body
        break
    end
end
p.x, p.z, p.yaw = chair.x, chair.z + 1.05, 0
sim:step()
assert(Game.action(world, p, sim.players, "take"))
for _ = 1, 100 do sim:step() end
assert(p.state.carry == chair.id and chair.held == p.id)
fall()
assert(not chair.held and not world.props.holds[p])
