local Collision = require("engine.world.collision")
local Paths = require("games.linden.klint.park.paths")
local world = require("engine.world").new(require("games.linden").layout)
local park,count,lamps = Paths.origin,0,0

-- Furniture stands clear of trees, basins and other furniture. Every path keeps at least two metres beside it.
for cx = -72,72,48 do
    for cz = -168,168,48 do
        local cell = world.grid:at(park.x+cx,park.z+cz)
        for _,item in ipairs(cell.garden) do
            count = count+1
            if item.kind=="lantern" then lamps = lamps+1 end
            assert(math.abs(item.x-cell.x)<=24 and math.abs(item.z-cell.z)<=24,item.kind.." leaves its tile")
            world:solids(item.x-3,item.z-3,item.x+3,item.z+3,function(s)
                assert(s==item or not Collision.overlaps(s,item.x,item.z,math.min(item.w,item.d)/2),
                    ("%s blocked at %.1f, %.1f"):format(item.kind,item.x,item.z))
            end)
        end
    end
end
for _,z in ipairs({-96,0,96}) do
    for x = -86,86,0.5 do
        local free = math.abs(x)<18 and z==0 or math.abs(x)<44 and z==-96
        assert(free or not world:blocked(park.x+x,park.z+z,1),("Crossing path blocked at %g, %g"):format(x,z))
    end
end
assert(count>80 and lamps>40)
print(("Ravenmere Park · %d pieces of furniture, %d of them lanterns"):format(count,lamps))
