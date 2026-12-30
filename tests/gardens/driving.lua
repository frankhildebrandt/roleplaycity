local Game = require("games.linden")
local Fleet = require("games.linden.vehicles")
local Catalog = require("games.linden.vehicles.catalog")
local Collision = require("games.linden.vehicles.collision")
local Lanes = require("games.linden.island.lanes")
local Chassis = require("games.linden.vehicles.chassis")
local Steering = require("games.linden.vehicles.dynamics.steering")
local pitch = require("games.linden.island.gardens.garages").pitch
local abs = math.abs

local function road(site, x)
    local reach = site:edge(x)
    local gap, lane = Lanes.nearest(site:point(x, reach))
    return reach + gap + lane.radius
end

local function localPoint(site, car)
    local dx, dz = car.x-site.x, car.z-site.z
    return dx*site.c-dz*site.s, dz*site.c+dx*site.s
end

local function walk(world, player, x, z)
    world:move(player, x-player.x, z-player.z, Game.radius)
    assert(abs(x-player.x) < 0.001 and abs(z-player.z) < 0.001, "No walking route past the parked car")
end

-- Fill neighbouring bays with the widest passenger vehicle before turning off the road.
local function neighbours(fleet, site, offset)
    for i, state in ipairs(site.row.bays) do
        local u = (i-1)*pitch
        if state ~= "shut" and u ~= offset then
            local parked = fleet.list[i+1]
            parked.kind, parked.spec, parked.yaw = 6, Catalog[6], site.yaw
            parked.x, parked.z = site:point(u, -3.2)
            parked.y = fleet.world:height(parked.x,parked.z)
            assert(not Collision.blocked(fleet,parked,parked.x,parked.y,parked.z,parked.yaw))
        end
    end
end

-- Start parallel to the street, turn using the actual steering lock and park with ordinary input.
local function park(world, site, offset, sign, kind)
    local fleet = Fleet.new(world)
    world.vehicles = fleet
    neighbours(fleet,site,offset)
    local car, player = fleet.list[1], Game.spawn(1, "Gast")
    local spec = Catalog[kind]
    car.kind, car.spec = kind, spec
    local speed = 1.58
    local lock = Steering.stop
    local radius = 2*spec.axle/math.tan(lock)
    local start = road(site, offset) + 1.15
    car.x, car.z = site:point(offset-sign*(radius-spec.axle), start)
    car.yaw = site.yaw-sign*math.pi/2
    car.y = world:height(car.x, car.z)
    assert(not Collision.blocked(fleet, car, car.x, car.y, car.z, car.yaw))
    player.x, player.z = Chassis.point(car, -spec.halfWidth-0.445, spec.seatZ)
    assert(not world:blocked(player.x, player.z, Game.radius) and fleet:use(player, {player}))

    local function step(right, gas, brake)
        assert(fleet:step(player, not brake and {x = right, z = -gas} or nil, 1/60))
    end
    for _ = 1, 20 do step(-sign, 0, true) end
    for i = 1, 900 do
        local _, v = localPoint(site, car)
        if v < -3.04 then break end
        local angle = Chassis.angle(site.yaw-car.yaw)
        local right = -math.max(-1, math.min(1, angle*30))
        step(right, car.speed < speed and 1 or 0)
        assert(car.speed > 0 and i < 900, "Blocked on the way in")
    end
    for _ = 1, 24 do step(0, 0, true) end
    local u, v = localPoint(site, car)
    assert(abs(v+3.2) < 0.22 and abs(u-offset) < 0.1 and car.speed == 0)
    assert(fleet:use(player, {player}) and not player.state.car)
    local x, z = Chassis.point(car, -spec.halfWidth-0.445, spec.seatZ)
    assert(abs(x-player.x) < 0.001 and abs(z-player.z) < 0.001, "Blocked driver's door")
    walk(world, player, site:point(offset-1.6, start))
    walk(world, player, x, z)
    assert(fleet:use(player, {player}) and player.state.car == car.id, "Entered the wrong vehicle")
    for i = 1, 450 do
        step(0, -1)
        assert(car.speed < 0 and i < 450, "Blocked reversing")
        if Lanes.nearest(car.x, car.z) < -2 then break end
    end
end

return function(world, site, cars)
    local runs = 0
    for i, state in ipairs(site.row.bays) do
        local offset = (i-1)*pitch
        if state == "shut" then
            local x, z = site:point(offset, 1)
            local fleet = Fleet.new(world)
            assert(Collision.blocked(fleet, fleet.list[1], x, world:height(x,z), z, site.yaw))
        else
            if state == "open" then
                local x, z = site:point(offset,-1.47)
                local hit = world:trace({x=x, y=site.y+2, z=z}, {x=x, y=site.y+3, z=z})
                assert(abs(hit-0.39) < 0.001, "Missing raised shutter above the car")
            end
            for _, kind in ipairs(cars) do
                for sign = -1, 1, 2 do
                    local ok, err = pcall(park, world, site, offset, sign, kind)
                    assert(ok, ("%g,%g bay %d, kind %d, direction %d: %s"):format(
                        site.x, site.z, i, kind, sign, tostring(err)))
                    runs = runs+1
                end
            end
        end
    end
    world.vehicles = nil
    return runs
end
