-- Two walls that meet in a room close the quarter behind their ends, for the eye and for whoever walks into it.
local Collision = require("engine.world.collision")
local Game = require("games.linden")
local Level = require("games.linden.klint.homes.level")
local Objects = require("engine.world.objects")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local objects = require("engine.world").new(Game.layout).objects
local probe = 0.02

-- How deep a wall that leaves the node in this direction reaches to one side, or nil when there is none.
local function depth(walls,x,z,upright,ahead,side)
    for _,e in ipairs(walls) do
        local on,along = e.upright and x or z,e.upright and z or x
        if e.kind=="wall" and e.upright==upright and e.at==on and (ahead>0 and e.from<=along and e.to>along
            or ahead<0 and e.from<along and e.to>=along) then return side<0 and -e.near or e.far end
    end
end

-- Visit every quarter that has walls on its far sides only. Towards the street they have no depth.
local function quarters(walls,visit)
    local seen = {}
    local function node(x,z)
        local key = x.."/"..z
        if seen[key] then return end
        seen[key] = true
        for sx=-1,1,2 do
            for sz=-1,1,2 do
                local w,d = depth(walls,x,z,true,-sz,sx),depth(walls,x,z,false,-sx,sz)
                if w and d and w>0 and d>0 and not depth(walls,x,z,true,sz,sx) and not depth(walls,x,z,false,sx,sz) then
                    visit(x,z,sx*w,sz*d,sx,sz)
                end
            end
        end
    end
    for _,e in ipairs(walls) do
        for _,along in ipairs(e.kind=="wall" and {e.from,e.to} or {}) do
            node(e.upright and e.at or along,e.upright and along or e.at)
        end
    end
end

local function drawn(parts,x,y,z)
    for _,p in ipairs(parts) do
        if math.abs(x-p[1])<=p[4]/2 and math.abs(y-p[2])<=p[5]/2 and math.abs(z-p[3])<=p[6]/2 then return true end
    end
end

local function solid(b,level,u,y,v)
    local x,z = b:point(u,v)
    for _,s in ipairs(level.solids) do
        if y+b.y>=s.y and y+b.y<=s.y+s.h and Collision.overlaps(s,x,z,0.001) then return true end
    end
end

-- The walk through a door stays as wide as its frame, and no furniture stands in the new masonry.
local function free(b,level,name,u,v)
    for _,d in ipairs(level.plan.doors) do
        local across,along = d.upright and u-d.x or v-d.z,d.upright and v-d.z or u-d.x
        assert(math.abs(across)>0.5 or math.abs(along)>(d.wide or d.width)/2-probe,name.." narrows a door")
    end
    local x,z = b:point(u,v)
    for _,item in ipairs(level.items) do
        assert(#item.shape.colliders==0 or not Collision.overlaps(Objects.volume(item,item.shape.bounds),x,z,0.001),
            name.." stands in "..item.shape.file)
    end
end

local count = 0
for _,b in ipairs(Stock.all()) do
    for number=0,b.top do
        local level,parts = Storeys.get(objects,b,number),Level.shape(b,number)
        quarters(level.plan.walls,function(x,z,w,d,sx,sz)
            local name = ("%s storey %d corner %.2f/%.2f"):format(b.id,number,x,z)
            local u,v = x+w-sx*probe,z+d-sz*probe
            for _,y in ipairs({level.y+0.3,level.y+level.clear-0.1}) do
                assert(drawn(parts,u,y,v),name.." is open")
                assert(solid(b,level,u,y,v),name.." has no collider")
            end
            free(b,level,name,u,v)
            count = count+1
        end)
    end
end
assert(count>0)
print(("Klint housing · %d inner corners closed"):format(count))
