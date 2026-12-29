local Game = require("games.linden")
local World = require("engine.world")
local Fleet = require("games.linden.vehicles")
local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Plan = require("games.linden.klint.plan")
local world = World.new(Game.layout)
local fleet = Fleet.new(world)
world.vehicles = fleet
local forward = {x = 0, z = -1}
local lanes, metres = 0, 0

-- Drive at street level with the parked cars in place. A low ramp must never capture through traffic.
local function drive(x, z, yaw, length)
    local car = fleet:add(1, 1, {x = x, z = z}, yaw)
    local driver = Game.spawn(1, "Gast")
    driver.x, driver.z = Chassis.point(car, -1.48, 0)
    assert(fleet:use(driver, {driver}) and driver.state.car == car.id)
    while (car.x-x)^2 + (car.z-z)^2 < length^2 do
        assert(fleet:step(driver, forward, 1/60))
        if car.speed <= 0 or car.y ~= 0 or driver.state.floor ~= 0 then
            error(("Blocked street in %s at %.2f / %.2f, height %.2f")
                :format(Plan.district(car.x, car.z), car.x, car.z, car.y))
        end
    end
    assert(car.speed == 14 and car.damage == 0)
    lanes, metres = lanes+1, metres+length
end

local function across(z, west, east, offset)
    offset = offset or 2.65
    drive(west, z+offset, -math.pi/2, east-west)
    drive(east, z-offset, math.pi/2, east-west)
end

local function along(x, north, south, offset)
    offset = offset or 2.65
    drive(x+offset, south, 0, south-north)
    drive(x-offset, north, math.pi, south-north)
end

-- Both side islands have three ramp mouths, signal posts and piers on the same street grid.
for _, x in ipairs({-168, 984}) do
    local north = x < 0 and 11688 or 11784
    local south = x < 0 and 12168 or 12264
    for z = north, south, 96 do across(z, x-96, x+96) end
    -- The eastern kerb at Slate Row ends at the water's edge.
    for u = x-96, x+96, 96 do along(u, north, south, u == -72 and 2 or nil) end
end

-- Stay between the Crosscut market counters and the columns. Cross at the side streets.
across(12168, 120, 696, 4.15)
for _, stand in ipairs(require("games.linden.klint.arcade")) do
    assert(Collision.blocked(fleet, fleet.list[1], stand.x, 0, stand.z, 0), stand.name)
end
across(11688, 120, 696)
across(11592, 216, 600)
for x = 216, 600, 96 do
    along(x, x == 408 and 11530 or 11592, 11784)
    along(x, 12072, 12264)
end
for _, x in ipairs({120, 696}) do along(x, 11688, 12264) end
for _, bridge in ipairs(Plan.bridges) do across(bridge.z, bridge.x-96, bridge.x+96) end
print(("Klint · %d street lanes, %.2f km at ground level"):format(lanes, metres/1000))

-- The sampled foot height must agree with the curb, including its driveway openings.
local height, sample = world.terrain.height, world.terrain.sampler()
for _,point in ipairs({{118,13024},{355,11776.5},{333,11777.75},{-220,11791.5},{408+7.5,12318}}) do
    local x,z=point[1],point[2]
    local h=height(x,z)
    assert(h>=0.145 and h<0.2 and sample(x,z)==h,("Missing sidewalk at %g, %g"):format(x,z))
end
assert(height(156,13027)<0.07 and height(149,13027)>0.15)
assert(height(224.7,11873.75)<0.075 and height(227,11873.75)>0.145)
for _,path in ipairs(require("games.linden.klint.expressway.feeds").paths) do
    local p=path[1].y==0 and path[1] or path[#path]
    local q=path[1].y==0 and path[2] or path[#path-1]
    local x,z=p.x+(p.x-q.x)*2.1,p.z+(p.z-q.z)*2.1
    assert(height(x,z)==0,("Curb across a ramp at %g, %g"):format(x,z))
end

require("tests.klint_bevel")
