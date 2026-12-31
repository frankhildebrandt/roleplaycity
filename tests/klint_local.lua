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
        if car.speed <= 0 or car.y < 0 or car.y > 0.06 or driver.state.floor ~= 0 then
            error(("Blocked street in %s at %.2f / %.2f, height %.2f")
                :format(Plan.district(car.x, car.z), car.x, car.z, car.y))
        end
    end
    assert(car.speed > 14 and car.damage == 0,car.speed)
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
    -- The centre avenue terminates at the south entrance. Its continuation is a park path.
    along(x, x == 408 and 12168 or 12072, 12264)
end
for _, x in ipairs({120, 696}) do along(x, 11688, 12264) end
for _, bridge in ipairs(Plan.bridges) do across(bridge.z, bridge.x-96, bridge.x+96) end
-- Drive out of Five Points on each right-hand lane and walk back over its crossing.
local centre = require("games.linden.klint.lanes.points")
local arms = require("games.linden.klint.lanes.roads").arms
assert(#arms==5)
for _,a in ipairs(arms) do
    local c,s = math.cos(a),math.sin(a)
    local function at(d,r)
        return centre.x+c*d-s*r,centre.z+s*d+c*r
    end
    local x,z = at(-6,1.7)
    drive(x,z,-math.pi/2-a,32)
    local walker = Game.spawn(1,"Gast")
    walker.x,walker.z = at(14,-4.6)
    world:move(walker,-9.2*s,9.2*c,Game.radius)
    local u,v = at(14,4.6)
    assert(math.abs(walker.x-u)<0.001 and math.abs(walker.z-v)<0.001)
    for side=-1,1,2 do
        for d=0,21 do assert(world:height(at(d,side*1.7))==0.049) end
        assert(world:height(at(14,side*3.65))<0.07)
        assert(world:height(at(16,side*3.65))>0.15)
        assert(world:height(at(18.1,side*5.35))>0.15)
    end
end
print(("Klint · %d street lanes, %.2f km at ground level"):format(lanes, metres/1000))

-- The sampled foot height must agree with the curb, including its driveway openings.
local height, sample = world.terrain.height, world.terrain.sampler()
local Profile = require("games.linden.klint.lanes.profile")

-- Cross both tile seams at every entrance. The two dropped kerbs must flank a continuous walk.
local function parkGate(x,z,sx,sz)
    local function at(u,v)
        return x+sz*u+sx*v,z-sx*u+sz*v
    end
    for i=-44,44 do
        local u = i/4
        local a,b = at(u,9.1)
        assert(height(a,b)==0.15 and sample(a,b)==height(a,b) and not world:blocked(a,b,Game.radius))
        assert(height(at(u,6.9))==0.03)
        if math.abs(u)<Profile.corner then assert(height(at(u,Profile.road+0.12))>0.15) end
    end
    for s=-1,1,2 do assert(height(at(s*Profile.crossing,Profile.road+0.35))<0.05) end
    for i=0,8 do
        local a,b = at(0,Profile.slab+i*(Profile.wall-Profile.slab)/8)
        local expected = 0.15+((sx==0 and 0.022 or 0.018)-0.15)*i/8
        assert(math.abs(height(a,b)-expected)<1e-6 and not world:blocked(a,b,Game.radius))
    end
end
for s=-1,1,2 do
    parkGate(408,11976-s*192,0,s)
    for z=11880,12072,96 do parkGate(408-s*96,z,s,0) end
end

for _,p in ipairs({{88.709,12804.503,0.049},{71.043,12784.806,0.172},{354,11784,0.03},
                   {88.75,13097.872,0.026},{84,13053,0.043},{248,12024,0.11},{-250,13031,0.049}}) do
    assert(math.abs(height(p[1],p[2])-p[3])<1e-6 and sample(p[1],p[2])==height(p[1],p[2]),p[1])
end
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    if b.number then
        for _,offset in ipairs({0.38,0.8,1.3,1.7}) do
            local d = b.d/2+offset
            local h = height(b.x+b.sin*d,b.z+b.cos*d)
            assert(h>=0.171 and h<=0.191,b.address)
        end
    end
end
for _,point in ipairs({{118,13024},{355,11775},{333,11776.25},{-220,11793},{408+9,12318}}) do
    local x,z=point[1],point[2]
    local h=height(x,z)
    assert(h>=0.145 and h<0.2 and sample(x,z)==h,("Missing sidewalk at %g, %g"):format(x,z))
end
assert(height(156,13027)<0.07 and height(149,13027)>0.15)
assert(height(226.2,11872.25)<0.075 and height(228.5,11872.25)>0.145)
for _,path in ipairs(require("games.linden.klint.expressway.feeds").paths) do
    local p=path[1].y==0 and path[1] or path[#path]
    local q=path[1].y==0 and path[2] or path[#path-1]
    local x,z=p.x+(p.x-q.x)*2.1,p.z+(p.z-q.z)*2.1
    assert(height(x,z)<=0.052,("Curb across a ramp at %g, %g"):format(x,z))
end

require("tests.klint_bevel")
