local Game = require("games.linden")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
local lock = require("tests.steer")
local Collision = require("games.linden.vehicles.collision")
local spec = require("games.linden.vehicles.transit.truck")
local Truck = {}

function Truck.place(world, site, x, z, reversed)
    if not world.vehicles then world.vehicles = Fleet.new(world) end
    for _, car in ipairs(world.vehicles.list) do
        if car.spec == spec then
            car.x, car.z = site:point(x,z)
            car.y, car.yaw = world:height(car.x,car.z), site.yaw + (reversed and math.pi or 0)
            assert(not Collision.blocked(world.vehicles,car,car.x,car.y,car.z,car.yaw))
            return car
        end
    end
    error("No freight truck in fleet")
end

local function enter(world, truck)
    local driver = Game.spawn(1,"Gast")
    driver.x, driver.z = Chassis.point(truck,-spec.halfWidth-0.45,spec.seatZ)
    assert(not world:blocked(driver.x,driver.z,Game.radius))
    assert(world.vehicles:use(driver,{driver}) and driver.state.car == truck.id)
    return driver
end

-- Follow the marked 6.71 m turn under power. Only steering and throttle move the truck.
local function customs(world, site)
    local truck = Truck.place(world,site,0,40)
    local driver = enter(world,truck)
    local angle = math.atan(2*spec.axle/6.71)
    local state = "entry"
    for _ = 1, 6000 do
        local dx, dz = truck.x-site.x, truck.z-site.z
        local x, z = dx*site.c-dz*site.s, dx*site.s+dz*site.c
        if state == "entry" and z <= -14 then state = "turn" end
        if state == "turn" and (site.yaw-truck.yaw)%(2*math.pi) >= math.pi-0.017 then state = "exit" end
        if state == "exit" and z >= 39 then
            assert(math.abs(x-13.42) < 0.6)
            return
        end
        Game.step(world,driver,{x = state == "turn" and angle / lock(truck) or 0, z = truck.speed < 1.5 and -1 or 0},1/60)
        assert(truck.speed > 0, "Truck hit the customs gate, hall or exit")
    end
    error("Could not return from the customs hall to the road")
end

local function parking(world, site)
    local truck
    local function clear(x, z, angle)
        local u, v = site:point(x,z)
        assert(not Collision.blocked(world.vehicles,truck,u,world:height(u,v),v,site.yaw+(angle or 0)))
    end
    for i = 0, 2 do
        truck = Truck.place(world,site,-12.64-i*4.42,0)
        local driver = enter(world,truck)
        assert(world.vehicles:use(driver,{driver}) and not driver.state.car)
        for z = -12, 13, 0.25 do clear(-12.64-i*4.42,z) end
    end
    for z = 12, 42, 0.25 do
        clear(0,z)
        clear(-22,z)
    end
    for x = -22, 0, 0.25 do clear(x,13.3,math.pi/2) end
end

function Truck.check(world, sites)
    parking(world,sites.kolben)
    customs(world,sites.zolltor)
    world.vehicles = nil
end

return Truck
