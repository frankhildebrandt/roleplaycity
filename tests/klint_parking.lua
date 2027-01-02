local Chassis = require("games.linden.vehicles.chassis")
local lock = require("tests.steer")
local Collision = require("games.linden.vehicles.collision")
local Fleet = require("games.linden.vehicles")
local Drive = require("games.linden.vehicles.drive")
local Levels = require("games.linden.levels")
local Motion = require("games.linden.doors.motion")
local Lift = require("games.linden.klint.kcpd.lift")
local Look = require("games.linden.character.look")
local Parking = require("games.linden.klint.parking")
local Sites = require("games.linden.klint.parking.sites")
local Bays = require("games.linden.klint.parking.bays")

-- Fill both banks before testing the aisle. Cars stacked at the same X/Z must stay independent.
local function occupy(fleet,p,first)
    local count = 0
    local function bay(x,z,yaw,level)
        local u,v = Sites.point(p,x,z)
        count = count+1
        local car = fleet:add(first+count,1,{x=u,y=p.y+3.1*(level or 0),z=v},p.yaw+yaw)
        assert(not Collision.blocked(fleet,car,u,car.y,v,car.yaw),p.address or "Belmont Drive")
    end
    for s=-1,1,2 do
        if p.floors then
            for i=1,4 do bay(s*(i-0.5)*2.65,-5.87,0) end
            for j=-1,1,2 do bay(s*6.92+j*1.66,5.87,math.pi) end
            for n=1,p.floors-1 do
                for i=-3,3 do bay(i*2.83,5.87*s,s==1 and math.pi or 0,n) end
            end
        elseif not p.wide then
            for i=1,p.pairs do bay(6.16*s,(i-(p.pairs+1)/2)*3.04,-s*math.pi/2) end
        end
    end
    for _,r in ipairs(p.wide and Bays.of(p) or {}) do
        local u,v = Sites.localPoint(p,r.x,r.z)
        bay(u,v,r.yaw-p.yaw)
    end
    local car = fleet.list[1]
    for v=p.road,0,-0.25 do
        local x,z = Sites.point(p,0,v)
        local y = fleet.world:height(x,z)
        assert(math.abs(y-p.y)<0.02,p.address or "Belmont Drive")
        assert(not Collision.blocked(fleet,car,x,y,z,p.yaw),p.address or "Belmont Drive")
    end
    return count
end

-- Steer the rear axle through the four corners, mirroring the full circuit for descent.
local function circuit(fleet,p,s)
    local top = p.floors-1
    local start = {x=p.x,z=p.z+(s==1 and 23 or 0),y=p.y+(s==1 and 0 or top*3.1)}
    local car = fleet:add(999,1,start,s==1 and 0 or -math.pi/2)
    local function aim(u,v)
        for _=1,1200 do
            local x,z = Chassis.point(car,0,car.spec.axle)
            local dx,dz = p.x+s*u-x,p.z+v-z
            local d = dx*dx+dz*dz
            if d<2.5^2 then return end
            local lateral = dx*math.cos(car.yaw)-dz*math.sin(car.yaw)
            local steer = math.atan(4*car.spec.axle*lateral/d)/lock(car)
            local y = car.y
            Drive.step(fleet,car,{right=math.max(-1,math.min(1,steer)),forward=car.speed<1.8 and 1 or car.speed>2.1 and -1 or 0},1/60)
            assert(math.abs(car.y-y)<0.05 and car.damage==0,p.address)
        end
        error("Blocked approach at "..p.address)
    end
    if s==1 then aim(0,10) aim(0,6) aim(-1.5,1.5) aim(-5,0) end
    for i=1,top do
        aim(-8.5,0) aim(-12,-1.5) aim(-13.5,-5) aim(-13.5,-7.4) aim(-12,-11) aim(-8.5,-12.4)
        aim(8.5,-12.4) aim(12,-11) aim(13.5,-7.4) aim(13.5,-5) aim(12,-1.5) aim(8.5,0)
        if i<top or s==1 then aim(0,0) end
        local n = s==1 and i or top-i
        assert(math.abs(car.y-p.y-3.1*n)<0.001 and Parking.layer(car.x,car.y,car.z)==n,p.address)
    end
    if s==-1 then aim(5,0) aim(1.5,1.5) aim(0,5) aim(0,8) aim(0,12) aim(0,22) end
    fleet.list[999] = nil
end

local function pedestrian(world,p)
    assert(world:blocked(p.x-14.44,p.z+15.12,0.32))
    assert(world:blocked(p.x-8.28,p.z+13.72,0.32))
    for s=-1,1,2 do
        local visitor = {x=p.x+s*5,z=p.z+19,state={}}
        world:move(visitor,0,-9.5,0.32)
        assert(math.abs(visitor.z-p.z-9.5)<0.001,p.address)
    end
    for n=0,p.floors-2 do
        local walker = {x=p.x+5,z=p.z+13,state={floor=n}}
        for s=1,-1,-2 do
            for i=1,80 do
                local x = walker.x
                Levels.view(world,walker.state.floor):move(walker,0.1*s,0,0.32)
                Levels.advance(world,walker,walker.z,x)
                assert(math.abs(walker.x-x-0.1*s)<0.001,p.address)
            end
            assert(walker.state.floor==n+(s==1 and 1 or 0))
        end
    end
    local count = 0
    for _,door in ipairs(world.objects.klintDoors) do
        if door.id>=16160000 and door.id<16170000 and math.abs(door.x-p.x)<17 then
            local view = Levels.view(world,door.floor)
            assert(view:blocked(door.x,door.z,0.32))
            local original = world.open[door.id]
            world.open[door.id] = true
            Motion.advance(world,door)
            local walker = {x=door.x,z=p.z+9.5,state={floor=door.floor}}
            view:move(walker,0,door.z+1-walker.z,0.32)
            world.open[door.id] = original
            Motion.advance(world,door)
            assert(walker.z>door.z+0.99)
            if door.style=="lift" then assert(Parking.cabin(walker)==p) end
            count = count+1
        end
    end
    assert(count==p.floors+2)
end

-- Check floor selection, boarding and dismounting at the same coordinates on each deck.
local function transfer(fleet,p)
    for n=1,p.floors-1 do
        local car = fleet:add(999,1,{x=p.x,y=p.y+3.1*n,z=p.z},0)
        assert(not fleet:blocked(car.x,car.z,0.32))
        assert(fleet:blocked(car.x,car.z,0.32,car.y))
        local rider = {id=1,x=p.x+15,z=p.z+13.4,state={floor=0,look=Look.encode(Look.neutral())}}
        assert(Lift.ride(fleet.world,rider,{rider},n,0.32))
        rider.x,rider.z = car.x-1.6,car.z
        assert(fleet:use(rider,{rider}) and rider.state.car==car.id)
        assert(fleet:use(rider,{rider}) and not rider.state.car and rider.state.floor==n)
        fleet.list[999] = nil
    end
end

return function(world)
    local fleet,total = Fleet.new(world),0
    for _,p in ipairs(Sites) do
        total = total+occupy(fleet,p,500+total)
        if p.floors then
            pedestrian(world,p)
            transfer(fleet,p)
            for s=-1,1,2 do circuit(fleet,p,s) end
        end
    end
    assert(total==191)
end
