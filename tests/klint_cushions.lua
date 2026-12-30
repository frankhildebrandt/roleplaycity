local Collision = require("games.linden.vehicles.collision")
local Damage = require("games.linden.vehicles.damage")
local models = require("games.linden.vehicles.catalog")
local Feeds = require("games.linden.klint.expressway.feeds")
local Clover = require("games.linden.klint.expressway.clover")

-- Strike the installed nose with a car, then compare the same impact against solid steel.
local function impact(fleet,b)
    local car = {spec=models[1],speed=12,yaw=math.atan2(b.sin,b.cos)}
    local reach = b.d/2+car.spec.halfLength-0.01
    local x,z = b.x+reach*b.sin,b.z+reach*b.cos
    local blocked,hit = Collision.blocked(fleet,car,x,b.y,z,car.yaw)
    assert(blocked and hit and hit.cushionJoules,("Unprotected split at %.2f / %.2f"):format(x,z))
    local wall = {spec=car.spec,yaw=car.yaw}
    Damage.impact(wall,{nx=hit.nx,nz=hit.nz},12)
    Damage.impact(car,hit,12)
    assert(wall.damage>0 and math.abs(car.damage-0.4*wall.damage)<1e-8)
    local side = b.w/2+car.spec.halfLength-0.01
    x,z = b.x+side*b.cos,b.z-side*b.sin
    car.yaw = car.yaw+math.pi/2
    local stopped,flank = Collision.blocked(fleet,car,x,b.y,z,car.yaw)
    assert(stopped and flank and not flank.cushionJoules,"Side contact must remain rigid")
end

-- Grid buckets may reference the same terminal on both sides of a tile boundary.
return function(world)
    local fleet,seen = {world=world,list={}},{}
    local function inspect(p)
        if p.y==0 then return end
        world:solids(p.x-8,p.z-8,p.x+8,p.z+8,function(b)
            if b.cushionJoules then seen[b]=true end
        end)
    end
    for _,paths in ipairs({Feeds.paths,Clover.paths}) do
        for _,path in ipairs(paths) do
            inspect(path[1])
            inspect(path[#path])
        end
    end
    local count = 0
    for b in pairs(seen) do
        impact(fleet,b)
        count = count+1
    end
    assert(count==18,"Missing ramp cushions: "..count)
end
