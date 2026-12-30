local Game = require("games.linden")
local Chassis = require("games.linden.vehicles.chassis")
local Fleet = require("games.linden.vehicles")
local Lanes = require("games.linden.island.lanes")
local lock = require("tests.steer")
local Plan = require("games.linden.island.streets.plan")
local Protocol = require("engine.protocol")
local Refuges = require("games.linden.island.streets.refuges")
local abs, min, max = math.abs, math.min, math.max

-- Aim down the middle of the available lane. Start merging before the nose of the refuge.
local function path(r, direction, z)
    local f = max(0, min(1, (25 - abs(z - r.refuge)) / 17))
    local start = -direction * 2.02
    local endX = Refuges.offset - direction * (r.radius + Refuges.half)
    if direction < 0 then endX = endX + Refuges.flare(0) end
    return r.axis + start + f*f*(3 - 2*f) * (endX / 2 - start)
end

local function drive(world, r, direction, speed)
    local fleet, driver = Fleet.new(world), Game.spawn(1, "Gast")
    world.vehicles = fleet
    local car = fleet.list[1]
    car.z = r.refuge - direction * 31
    car.x = path(r, direction, car.z)
    car.yaw = direction == 1 and math.pi or 0
    car.y = world:height(car.x, car.z)
    driver.x, driver.z = Chassis.point(car, -1.48, 0)
    assert(fleet:use(driver, {driver}))
    local ticks, road, island = 0, math.huge, math.huge
    while (car.z - r.refuge) * direction < 30 do
        local sight = max(4.5, car.speed * 0.52)
        local z = car.z + sight * direction
        local bearing = math.atan2(car.x - path(r, direction, z), car.z - z)
        local angle = math.atan(4 * Chassis.axle * math.sin(car.yaw - bearing) / sight)
        local steer = max(-1, min(1, angle / lock(car)))
        local move = Protocol.readMove(Protocol.move(steer, car.speed < speed and -1 or 0, false))
        ticks = ticks + 1
        assert(fleet:step(driver, move, 1/60) and car.speed > 0 and ticks < 900, "Blocked bypass")
        for sx = -1, 1, 2 do
            for sz = -1, 1, 2 do
                local x, v = Chassis.point(car, sx * Chassis.halfWidth, sz * Chassis.halfLength)
                road = min(road, -Lanes.nearest(x, v))
            end
        end
        if abs(car.z - r.refuge) < Refuges.tip + Chassis.halfLength then
            local rx = abs(math.cos(car.yaw)) * Chassis.halfWidth + abs(math.sin(car.yaw)) * Chassis.halfLength
            island = min(island, abs(car.x - r.axis - Refuges.offset) - Refuges.half - rx)
        end
    end
    assert(fleet:leave(driver) and road > 0.30 and island > 0.35, r.road.name)
    return road, island
end

return function(world)
    local runs, edge, head = 0, math.huge, math.huge
    for _, r in ipairs(Plan.roads) do
        if r.refuge then
            for sign = -1, 1, 2 do
                for _, speed in ipairs({6, 9, 11, 14}) do
                    local road, island = drive(world, r, sign, speed)
                    edge, head = min(edge, road), min(head, island)
                    runs = runs + 1
                end
            end
        end
    end
    assert(runs >= 16)
    print(("%d steering runs, minimum margins %.3f m to kerb, %.3f m to refuge"):format(runs, edge, head))
end
