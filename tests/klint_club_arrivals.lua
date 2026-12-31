if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Game = require("games.linden")
local Occupants = require("engine.world.occupants")
local Plan = require("games.linden.klint.plan")
local Sites = require("games.linden.klint.clubs.sites")
local Routes = require("games.linden.klint.transit.routes")
local Walk = require("games.linden.klint.sidewalk")
local Profile = require("games.linden.klint.lanes.profile")
local radius = Game.radius

-- Check the footprint on the corner ramps and keep the doorway and bus catchment clear.
local function pavement(world,p,guest,first)
    local x,z = guest.x,guest.z
    local depth = z-p.origin.z
    if first then assert(math.abs(x-p.x)<2 and math.abs(z-p.z)<2,p.name) end
    assert(depth>radius and depth+radius<Profile.wall-Profile.road,p.name)
    assert(math.abs(x-p.origin.x)>1.1+radius and not Routes.near(guest),p.name)
    assert(not world:blocked(x,z,radius+0.05),p.name)
    assert(not world.occupants:occupied(guest,x,z,world:height(x,z)),p.name)
    -- Overflow stays on the same stretch of pavement, without crossing a side street.
    local side = x<p.x and -1 or 1
    for step=1,math.abs(x-p.x) do
        assert(Walk.lift(p.x+side*step,p.z)>Walk.road,p.name)
    end
    for _,dx in ipairs({-radius,0,radius}) do
        for _,dz in ipairs({-radius,0,radius}) do
            assert(Walk.lift(x+dx,z+dz)>Walk.road,("Pavement at %.2f / %.2f"):format(x,z))
        end
    end
end

-- Try a step between stationary neighbours, restoring the guest before the next probe.
local function canStep(world,p,guest,minimum)
    local x,z = guest.x,guest.z
    for i=0,23 do
        local angle = math.pi*i/12
        world:move(guest,0.7*math.cos(angle),0.7*math.sin(angle),radius)
        local u,v = guest.x,guest.z
        guest.x,guest.z = x,z
        local depth = v-p.origin.z
        if (u-x)^2+(v-z)^2>=minimum^2 and depth>radius and depth+radius<Profile.wall-Profile.road
            and Walk.lift(u,v)>Walk.road then return true end
    end
    return false
end

-- The first guest can still walk through the automatic doors with everyone else outside.
local function enter(world,p,players,guest)
    local o = p.origin
    local door = assert(world:nearDoor({x=o.x,z=o.z,state={}},Game.reach))
    assert(door.id==o.door,p.name)
    world:move(guest,o.x-guest.x,door.z+1.05-guest.z,radius)
    guest.move = {x=0,z=-1}
    Game.updateDoors(world,players,0.5,radius)
    assert(world.open[o.door],p.name)
    world:move(guest,0,-2,radius)
    assert(guest.z<door.z-radius,p.name)
    guest.move = nil
    Game.updateDoors(world,players,3,radius)
    assert(not world.open[o.door],p.name)
end

-- Fill the bus bench first. Everyone must return to the same spot and be able to sit down again.
local function party(world,p,seats)
    local players,crowd = {},Occupants.new(radius)
    world.occupants = crowd
    crowd:begin(players,function(_,x,z) return world:height(x,z) end)
    local function use(rider)
        assert(Game.action(world,rider,players,"use"),"Blocked bus seat "..rider.id)
        crowd:update(rider)
    end
    for id,seat in ipairs(seats) do
        local rider = Game.spawn(id,"Rider")
        rider.x,rider.z = seat.x-0.88*math.sin(seat.yaw),seat.z-0.88*math.cos(seat.yaw)
        assert(not world:blocked(rider.x,rider.z,radius))
        players[id] = rider
        use(rider)
        assert(rider.state.sitting and rider.x==seat.x and rider.z==seat.z)
    end
    for id=Game.capacity,#seats+1,-1 do
        local guest = Game.spawn(id,"Guest")
        guest.x,guest.z = Plan.stops[1].x,Plan.stops[1].z
        assert(Game.action(world,guest,players,"travel:"..p.id),p.name.." guest "..id)
        players[id] = guest
        crowd:update(guest)
    end
    for id,seat in ipairs(seats) do
        local rider = players[id]
        local spot = rider.standing
        use(rider)
        assert(not rider.state.sitting and rider.x==spot.x and rider.z==spot.z)
        use(rider)
        assert(rider.state.sitting and rider.x==seat.x and rider.z==seat.z)
        use(rider)
        assert(not rider.state.sitting and rider.x==spot.x and rider.z==spot.z)
        assert(Routes.near(rider)==Routes.stops.crown)
    end
    for id=#seats+1,Game.capacity do
        local first = Game.capacity-id<16
        pavement(world,p,players[id],first)
        assert(canStep(world,p,players[id],first and 0.25 or 0.025),p.name.." trapped guest "..id)
    end
    enter(world,p,players,players[Game.capacity])
end

local function check(world)
    local previous = world.occupants
    local stop = Routes.stops.crown
    local seats = world.grid:at(stop.x,stop.z).transit.seats
    assert(#seats==4)
    local taken = {}
    for i,seat in ipairs(seats) do
        taken[i] = seat
        party(world,Sites["9 Crown Street"],taken)
    end
    for _,p in ipairs(Sites) do party(world,p,{}) end
    world.occupants = previous
    print("Klint · 128 arrivals at each club and four bus seats in a full Crown Street crowd")
end

if ... then return check end
check(require("engine.world").new(Game.layout))
