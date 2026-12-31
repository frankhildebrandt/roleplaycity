local Plan = require("games.linden.klint.plan")
local models = require("games.linden.vehicles.catalog")
local Collision = require("games.linden.vehicles.collision")
local Profile = require("games.linden.klint.lanes.profile")
local half = Profile.road

-- Drive the four curved paths at each bridge, including the swept nose of a full-length bus.
return function(world)
    local fleet = {list={},world=world}
    local root = math.sqrt(2)
    for i=1,2 do
        local link = Plan.links[i]
        local side = i==1 and -1 or 1
        for axis=-1,1,2 do
            local function at(x,z)
                if axis==-1 then x,z=z,x end
                return link.a.x+side*x,link.a.z+z
            end
            for sign=-1,1,2 do
                for j=0,120 do
                    local t = j/120
                    local x,z = -14*(1-t)^2+14*t*t,14*t*t
                    local n = math.sqrt(1+t*t)
                    local dx,dz = 1/n,t/n
                    local u,v = at(x-sign*dz*1.72,z+sign*dx*1.72)
                    local y = world:height(u,v)
                    assert(y>=0.0299 and y<=0.0491,link.name.." asphalt "..u..","..v.." h="..y)
                    local a,b = at(x+dx,z+dz)
                    local c,d = at(x,z)
                    for _,kind in ipairs({2,4,9}) do
                        local car = {spec=models[kind]}
                        assert(not Collision.blocked(fleet,car,u,y,v,math.atan2(a-c,b-d)),link.name.." turn "..u..","..v)
                    end
                end
            end
            assert(world:height(at(-Profile.crossing,half+0.12))<0.07)
            assert(world:height(at(-13.5,half+1.83))>0.15)
            for j=0,80 do
                local t = j/80
                local a = half-3.5*root
                local x = -half*(1-t)^2+2*t*(1-t)*a+t*t*12.5/root
                local z = half+(19.5/root-half)*t*t
                local u,v = at(x,z+0.95)
                assert(world:height(u,v)>0.15 and not world:blocked(u,v,0.32),link.name.." sidewalk")
            end
        end
    end
end
