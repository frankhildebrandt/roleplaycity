local Plan = require("games.linden.klint.plan")
local path = require("games.linden.klint.breakers.grade").path
local Lanes = require("games.linden.klint.lanes")

-- The bluff must be traversable on both sides, with the same elevations in streaming and physics.
return function(world)
    local sample = world.terrain.sampler()
    local homes = {villa=0,apartments=0}
    local high = 0
    for _,list in ipairs({require("games.linden.klint.oldtown").houses,require("games.linden.klint.infill").houses}) do
        for _,b in ipairs(list) do
            if Plan.district(b.x,b.z)=="The Breakers" then
                assert(b.home and not b.shop and not b.berth and not b.shed,b.address)
                homes[b.home] = homes[b.home]+1
                if b.y>0 then
                    high = high+1
                    assert(b.home=="villa" and b.y>=6 and b.y<=10)
                    for i=1,b.path.d,0.2 do
                        local d = b.d/2+i
                        local x,z = b.x+b.sin*d,b.z+b.cos*d
                        assert(math.abs(sample(x,z)-b.path.top)<0.055 and not world:blocked(x,z,0.32),b.address)
                    end
                end
            end
        end
    end
    assert(homes.villa>homes.apartments and homes.apartments==20 and high==6)
    for i=2,#path do
        local a,b = path[i-1],path[i]
        local length = math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)
        assert(math.abs(b.y-a.y)/length<=0.12)
        for side=-1,1 do
            for j=0,20 do
                local t = j/20
                local x = a.x+(b.x-a.x)*t+side*(a.nx+(b.nx-a.nx)*t)
                local z = a.z+(b.z-a.z)*t+side*(a.nz+(b.nz-a.nz)*t)
                local y = sample(x,z)
                assert(not world:blocked(x,z,0.32) and y==world:height(x,z))
                assert(math.abs(y-Lanes.lift(x,z))<0.001 and y>0.12)
            end
        end
    end
end
