-- Lifeguards, guests and the upkeep of South Sands. One list places drawing and collision.
local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local Plan = require("games.linden.klint.plan")
local terrain = require("games.linden.klint.grounds")
local Guard = require("games.linden.klint.beach.guard")
local Groyne = require("games.linden.klint.beach.groyne")
local Fence = require("games.linden.klint.beach.fence")
local Leisure = require("games.linden.klint.beach.leisure")
local Trails = require("games.linden.klint.beach.trails")
local Life = {sites={},solids={}}
local tile = 48
local bins,bodies = Buckets.new(tile),Buckets.new(tile)
local horizon = {x=0,z=0}

local function register(site,solids)
    Life.sites[#Life.sites+1] = site
    bins:add(site,site.x+tile/2,site.z+tile/2,site.x+tile/2,site.z+tile/2)
    for _,box in ipairs(solids) do
        Life.solids[#Life.solids+1] = box
        local r = (box.w+box.d)/2
        bodies:add(box,box.x+tile/2-r,box.z+tile/2-r,box.x+tile/2+r,box.z+tile/2+r)
    end
end

-- The sea lies where the distance to the shore falls.
local function seaward(x,z)
    return math.atan2(Plan.shore(x-2,z)-Plan.shore(x+2,z),Plan.shore(x,z-2)-Plan.shore(x,z+2))
end

local function put(kind,places)
    for i,p in ipairs(places) do
        local x,z = p[1],p[2]
        local yaw = seaward(x,z)+math.rad(p[3] or 0)
        local site = {kind=kind,x=x,y=terrain.height(x,z),z=z,yaw=yaw,seed=i}
        local c,s,solids = math.cos(yaw),math.sin(yaw),{}
        for j,part in ipairs(kind.parts) do
            local u,v,w,d,h,y = unpack(part)
            solids[j] = {x=x+u*c+v*s,y=site.y+y,z=z+v*c-u*s,w=w,d=d,h=h,cos=c,sin=s,volume=true}
        end
        register(site,solids)
    end
end

-- A row runs from its first point to its second one in world directions.
local function row(kind,places)
    for _,p in ipairs(places) do
        local x,z,u,v = unpack(p)
        local length = math.sqrt((u-x)^2+(v-z)^2)
        local site = {kind=kind,x=x,y=terrain.height(x,z),z=z,yaw=0,u=(u-x)/length,v=(v-z)/length,length=length}
        register(site,kind.solids(site))
    end
end

put(Guard,{{914,13008},{1016,12946},{1092,12863},{716,12970}})
put(Leisure.net,{{792,12963,90}})
put(Leisure.bin,{{919,13003},{1009,12951},{1085,12858},{722,12976},{800,12953},{632,12964},{1180,12861},{846,13003}})
put(Leisure.camp,{{905,13017,12},{922,13012,-9},{1023,12951,15},{1019,12935,-6},{1099,12873,8},{1081,12879,-14},
    {724,12966,6},{707,12975,-11},{785,12975,9},{803,12972,-7},{682,12982,14},{1142,12862,-5}})
put(Leisure.castle,{{899,13021},{1106,12879},{711,12980}})
row(Groyne,{{1028,12948,1056,12966},{1086,12889,1098,12919},{762,12983,752,13009}})
row(Fence,{{765,12945,805,12950},{1003,12902,1005,12937},{1064,12845,1101,12847},{590,12945,618,12937}})

-- Shrubs, grass and boulders keep away from whatever people have set up.
function Life.taken(x,z,radius)
    for _,site in ipairs(Life.sites) do
        local u,v = x-site.x,z-site.z
        local gap = radius+2.2
        if site.length then
            local t = math.max(0,math.min(site.length,u*site.u+v*site.v))
            u,v,gap = u-t*site.u,v-t*site.v,radius+0.3
        end
        if u*u+v*v < gap*gap then return true end
    end
    return false
end

function Life.populate(cell)
    for _,box in ipairs(bodies:at(cell.x+tile/2,cell.z+tile/2) or {}) do cell.solids[#cell.solids+1] = box end
end

function Life.draw(g,cell,detail)
    local base = detail == 3 and horizon or cell
    for _,site in ipairs(bins:at(cell.x+tile/2,cell.z+tile/2) or {}) do
        site.kind.draw(Frame.new(g,base,site,detail),site)
    end
    if detail == 0 then Trails.draw(g,cell) end
end

return Life
