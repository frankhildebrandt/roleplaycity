package.path = "./?.lua;./?/init.lua;" .. package.path

local Game = require("games.linden")
local World = require("engine.world")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local Protocol = require("engine.protocol")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
local lock = require("tests.steer")
local Collision = require("games.linden.vehicles.collision")
local world = World.new(Game.layout)
local fleet = Fleet.new(world)
Game.updateDoors(world, {}, 0, Game.radius)

-- Check the centreline of every paved road. Keep one-metre targets along the main route.
local path, samples = {}, 0
local probe = {spec = Chassis}
for _, road in ipairs(Atlas.roads) do
    if road.kind ~= "trail" then
        for i = 2, #road.points do
            local a, b = road.points[i-1], road.points[i]
            local dx, dz = b.x-a.x, b.z-a.z
            local length, yaw = math.sqrt(dx*dx + dz*dz), math.atan2(-dx, -dz)
            for d = 0, length, road.kind == "main" and 1 or 4 do
                local x, z = a.x + dx*d/length, a.z + dz*d/length
                if d % 4 == 0 then
                    assert(not Collision.blocked(fleet, probe, x, world:height(x, z), z, yaw), road.name)
                    samples = samples + 1
                end
                if road.kind == "main" then path[#path+1] = {x = x, z = z} end
            end
        end
    end
end
world.grid:prune({}, 0)

local car, driver = fleet.list[1], Game.spawn(1, "Gast")
car.x, car.z, car.yaw = path[1].x, path[1].z, math.pi
car.y = world:height(car.x, car.z)
driver.x, driver.z = Chassis.point(car, -1.48, 0)
assert(fleet:use(driver, {driver}))

-- Follow the road using only normalized steering and throttle, with no position corrections.
local index = 1
local function steer()
    local sight = math.max(7, car.speed * 0.7)
    while index < #path and (path[index].x-car.x)^2 + (path[index].z-car.z)^2 < sight*sight do
        index = index + 1
    end
    local target = path[index]
    local bearing = math.atan2(car.x-target.x, car.z-target.z)
    local angle = math.atan(4 * Chassis.axle * math.sin(car.yaw-bearing) / sight)
    return math.max(-1, math.min(1, angle / lock(car)))
end

local ticks, cpu, distance, margin = 0, 0, 0, math.huge
while index < #path do
    local move = Protocol.readMove(Protocol.move(steer(), car.speed < 20 and -1 or 0, false))
    local start = os.clock()
    fleet:step(driver, move, 1/60)
    cpu = cpu + os.clock() - start
    ticks, distance = ticks + 1, distance + car.speed / 60
    margin = math.min(margin, -Lanes.nearest(car.x, car.z))
    assert(car.speed > 0 and ticks < 60000 and margin > Chassis.halfWidth, "Left the main road")
    if ticks % 120 == 0 then world.grid:prune({driver}, 2) end
end
assert(distance > 12500 and fleet:leave(driver))
print(("PASS %d road samples, %.3f km, %d ticks, %.2f m minimum centre-to-verge, %.2f us/step")
      :format(samples, distance/1000, ticks, margin, 1000000 * cpu / ticks))
