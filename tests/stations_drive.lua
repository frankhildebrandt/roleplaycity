local Game = require("games.linden")
local Stations = require("games.linden.island.stations")
local Lanes = require("games.linden.island.lanes")
local Forecourts = require("games.linden.island.forecourts")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
local Seating = require("games.linden.vehicles.seating")
local lock = require("tests.steer")
local Protocol = require("engine.protocol")

-- Follow the right lane on the bend at Oststrand and both straight approaches.
local function aim(site, bay, z, direction)
    local u, v = Stations.point(site, -18, z)
    local _, road, along = Lanes.nearest(u, v)
    local middle = Stations.localPoint(site, road.x+along*road.tx, road.z+along*road.tz)
    local lane = middle + direction*1.5
    local t = math.max(0, math.min(1, (40-math.abs(z))/33))
    local x = lane + (bay.offset-lane) * t*t*(3-2*t)
    return Stations.point(site, x, z)
end

local function checkWheels(car, route)
    for i = -1, 1, 2 do
        for j = -1, 1, 2 do
            local x, z = Chassis.point(car, car.spec.track*i, car.spec.axle*j)
            assert(Lanes.nearest(x,z) <= 0 or Forecourts.verge(x,z) <= 0, "Off pavement " .. route)
        end
    end
end

local function steer(car, x, z, sight)
    local bearing = math.atan2(car.x-x, car.z-z)
    local angle = math.atan(4 * car.spec.axle * math.sin(car.yaw-bearing) / sight)
    return math.max(-1, math.min(1, angle / lock(car)))
end

-- Only place the vehicle at the start. Use ordinary control inputs, including the stop.
local function drive(world, site, kind, direction, id)
    local fleet, driver = Fleet.new(world), Game.spawn(1, "Gast")
    local car, bay = fleet.list[id], site.bays[kind]
    local route = site.id .. " " .. kind .. " " .. car.spec.name
    car.x, car.z = aim(site, bay, direction*42, direction)
    car.y = world:height(car.x, car.z)
    car.yaw = site.yaw + (direction == 1 and 0 or math.pi)
    local entry = Seating.door(car, 1)
    driver.x, driver.z = Chassis.point(car, entry.side*(car.spec.halfWidth+0.47), entry.z)
    assert(fleet:use(driver, {driver}), route)
    local sight, stopped = 5.5, false
    for tick = 1, 3000 do
        local _, z = Stations.localPoint(site, car.x, car.z)
        local remaining = direction*z
        if remaining < -42 then
            assert(stopped and Lanes.nearest(car.x, car.z) < 0 and fleet:leave(driver), route)
            return
        end
        local x, target = aim(site, bay, direction*(remaining-sight), direction)
        local brake = not stopped and remaining < 0.25 + car.speed^2/(2*car.spec.brake)
        local gas = car.speed < 3.25 and not brake
        local move = Protocol.move(steer(car, x, target, sight), gas and -1 or 0, brake)
        assert(fleet:step(driver, Protocol.readMove(move), 1/60), route)
        if tick % 5 == 0 then checkWheels(car, route) end
        if car.speed == 0 then
            local place, lane = Stations.nearest(car)
            assert(brake and place == site and lane == kind, route)
            assert(fleet:use(driver, {driver}) and fleet:use(driver, {driver}), route)
            stopped = true
        end
    end
    error("Could not leave " .. route)
end

return function(world)
    local count = 0
    for _, site in ipairs(Stations.list) do
        for _, kind in ipairs(Stations.lanes) do
            for direction = -1, 1, 2 do
                for _, id in ipairs({1, 11, 12}) do
                    drive(world, site, kind, direction, id)
                    count = count + 1
                end
            end
        end
        world.grid:prune({}, 0)
    end
    print(("PASS %d station approaches, stops and departures by car, bus and truck"):format(count))
end
