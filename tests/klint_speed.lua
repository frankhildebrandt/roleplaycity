local Game = require("games.linden")
local Belt = require("games.linden.klint.expressway.belt")
local Route = require("games.linden.klint.expressway.route")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
local lock = require("tests.steer")
local Protocol = require("engine.protocol")
local world = require("engine.world").new(Game.layout)

-- Join the lane centres at one-metre intervals in the direction of traffic.
local function lane(offset)
    local path, a = {}
    local direction = offset > 0 and 1 or -1
    for i = 0, #Belt.spans do
        local p = Belt.spans[i * direction % #Belt.spans + 1]
        local b = {x = p.x + p.s*offset, z = p.z + p.c*offset}
        if a then
            local dx, dz = b.x-a.x, b.z-a.z
            local n = math.ceil(math.sqrt(dx*dx + dz*dz))
            for j = 0, n-1 do
                path[#path+1] = {x = a.x + dx*j/n, z = a.z + dz*j/n}
            end
        end
        a = b
    end
    return path
end

local function distance(car, point)
    return math.sqrt((point.x-car.x)^2 + (point.z-car.z)^2)
end

-- Steer towards the next bend through the same quantized controls as a client.
local function steer(car, target)
    local bearing = math.atan2(car.x-target.x, car.z-target.z)
    local angle = math.atan(4 * Chassis.axle * math.sin(car.yaw-bearing) / distance(car, target))
    return math.max(-1, math.min(1, angle / lock(car)))
end

local function lap(offset)
    local path, fleet = lane(offset), Fleet.new(world)
    world.vehicles = fleet
    local car, player = fleet.list[25], Game.spawn(1, "Gast")
    car.x, car.y, car.z = path[1].x, 9, path[1].z
    car.yaw = math.atan2(car.x-path[2].x, car.z-path[2].z)
    player.x, player.z = Chassis.point(car, math.abs(offset) < 3 and 1.48 or -1.48, 0)
    player.state.floor = Route.level
    assert(fleet:use(player, {player}))
    local index, ticks, metres, peak = 1, 0, 0, 0
    while index <= #path do
        local target = path[(index+11) % #path + 1]
        local move = Protocol.readMove(Protocol.move(steer(car, target), car.speed < 20.5 and -1 or 0, false))
        assert(fleet:step(player, move, 1/60))
        ticks, metres = ticks+1, metres+car.speed/60
        if distance(car, path[index % #path + 1]) < distance(car, path[index]) then index = index + 1 end
        peak = math.max(peak, distance(car, path[index] or path[1]))
        if car.speed <= 0 or car.y ~= 9 or peak > 1.3 or ticks > 12000 then
            error(("Lane %+.1f at %.2f / %.2f, y %.2f, %.1f km/h, %.2f m deviation")
                :format(offset, car.x, car.z, car.y, 3.6*car.speed, peak))
        end
    end
    assert(metres > 2900 and metres*60/ticks > 19 and car.damage == 0)
    print(("Klint %+.1f m · %.2f km in %.1f s, %.1f km/h average, %.2f m max. target distance")
        :format(offset, metres/1000, ticks/60, metres*216/ticks, peak))
end

for _, offset in ipairs({-5.4, -2, 2, 5.4}) do lap(offset) end
