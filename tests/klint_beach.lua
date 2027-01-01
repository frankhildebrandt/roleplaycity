local Game = require("games.linden")
local Terrain = require("games.linden.island.terrain")
local Underfoot = require("games.linden.island.underfoot")
local Places = require("games.linden.economy.places")
local Plan = require("games.linden.klint.plan")
local Path = require("games.linden.klint.beach.path")
local Site = require("games.linden.klint.beach.site")
local Bar = require("games.linden.klint.beach.bar")
local Tides = require("games.linden.klint.tides.plan")
local Saltlight = require("games.linden.klint.saltlight.plan")
local Pavement = require("games.linden.klint.lanes.height")
local dt = require("engine.simulation").dt
local world = require("engine.world").new(Game.layout)
local radius = Game.radius

-- Every face between four terrain vertices that carries sand stays below 20 degrees, and so does the sea bed beside it.
local function slope()
    local steepest,faces = 0,0
    local function height(x,z) return (Terrain.sample(x,z)) end
    for x=560,1310,2 do
        for z=12670,13090,2 do
            local _,cover = Terrain.sample(x+1,z+1)
            local d = Plan.shore(x+1,z+1)
            local bed = d<0 and d>-30 and (x>900 and z>12740 or x>620 and z>12940)
            if cover=="sand" or bed then
                local a,b,c,e = height(x,z),height(x+2,z),height(x,z+2),height(x+2,z+2)
                for _,g in ipairs({{b-a,c-a},{e-c,e-b}}) do
                    steepest = math.max(steepest,math.deg(math.atan(math.sqrt(g[1]^2+g[2]^2)/2)))
                end
                faces = faces+1
            end
        end
    end
    assert(faces>17000 and steepest<20,steepest)
    return steepest,faces
end

-- Both corners of the first board lie under the pavement, so no sand shows between the two.
local function threshold(points,half)
    local a,b = points[1],points[2]
    local dx,dz = b.x-a.x,b.z-a.z
    local size = math.sqrt(dx*dx+dz*dz)
    for side=-half,half,2*half do
        local x,z = a.x-side*dz/size,a.z+side*dx/size
        assert(Pavement.lift(x,z)>0,("The boards end before the pavement at %.2f / %.2f"):format(x,z))
    end
end
threshold(Path.walk,Path.half)
threshold(Tides.walk,Tides.half)

-- Both edges of the boards are free and join the pavement and the sand without a step or a gap.
local function boards()
    local previous = world:height(862,12946)
    local count = 0
    for _,s in ipairs(Path.segments) do
        local size = math.sqrt(s.size)
        for i=0,math.ceil(size/0.2) do
            local t = i/math.ceil(size/0.2)
            local x,z = s.a.x+s.dx*t,s.a.z+s.dz*t
            for side=-1,1 do
                local u,v = x-side*0.8*s.dz/size,z+side*0.8*s.dx/size
                assert(not world:blocked(u,v,radius),("Blocked at %.1f / %.1f"):format(u,v))
                assert(Path.nearest(u,v)<0 and world:height(u,v)>Terrain.sample(u,v)+0.05)
                count = count+1
            end
            local y = world:height(x,z)
            assert(s==Path.segments[1] or math.abs(y-previous)<0.06,("Step at %.1f / %.1f"):format(x,z))
            previous = y
        end
    end
    local foot = Path.ramp[2]
    assert(math.abs(world:height(foot.x,foot.z-0.05)-world:height(foot.x,foot.z+1.4))<0.25)
    for z=12940,12949,0.1 do
        assert(math.abs(world:height(862,z)-world:height(862,z+0.1))<0.19)
        assert(not world:blocked(862,z,radius))
    end
    return count
end

-- Steer a player along the waypoints at the simulation rate. A stuck player runs out of the time for the distance.
local function travel(p,points,run)
    for _,point in ipairs(points) do
        local near,ticks = false,0
        local limit = 8+math.sqrt((point[1]-p.x)^2+(point[2]-p.z)^2)/1.2
        while not near do
            local dx,dz = point[1]-p.x,point[2]-p.z
            local distance = math.sqrt(dx*dx+dz*dz)
            near = distance<0.3
            if not near then
                Game.step(world,p,{x=dx/distance,z=dz/distance,run=run},dt)
                ticks = ticks+1
                assert(ticks*dt<limit,("Stuck at %.1f / %.1f towards %.1f / %.1f"):format(p.x,p.z,point[1],point[2]))
                assert(not p.state.ragdoll)
            end
        end
    end
end

local function guest(x,z)
    local p = Game.spawn(1,"Nora")
    p.x,p.z = x,z
    return p
end

local function swim(name,inward,outward,run)
    local p = guest(862,12944)
    travel(p,{{862,12950},{862,12961},{864,12973},{876,12979},{882,12985},{882,12992},{882,13001}},run)
    assert(not p.wading and not p.state.depth,name)
    travel(p,inward,run)
    assert(p.state.depth,name.." never swims")
    travel(p,outward,run)
    assert(not p.wading and not p.state.depth,name.." never leaves the water")
    travel(p,{{882,13003},{882,12992},{882,12985},{876,12979},{864,12973},{862,12961},{862,12945}},run)
end

local steepest,faces = slope()
local steps = boards()
swim("straight",{{882,13060}},{{882,13008}},false)
swim("running",{{882,13062}},{{882,13008}},true)
swim("diagonal west",{{880,13012},{852,13056}},{{905,13012}},true)
swim("diagonal east",{{884,13012},{912,13056}},{{860,13014}},false)

-- Follow the dry sand from the west behind Tidebound and around the south and the east, then swim from both far ends.
local shoreline = {
    {612,12956},{636,12945},{668,12956},{690,12972},{744,12942},{790,12992},{830,13016},{882,13012},
    {940,13022},{984,13012},{1008,12980},{1040,12918},{1106,12868},{1190,12872},{1244,12836},{1268,12772},{1246,12736},
}
local wanderer = guest(unpack(shoreline[1]))
for i,point in ipairs(shoreline) do
    assert(select(2,Terrain.sample(point[1],point[2]))=="sand",("No sand at point %d"):format(i))
    travel(wanderer,{point},true)
    assert(not wanderer.state.depth and not wanderer.wading)
end
for _,leg in ipairs({{1268,12772,1304,12776},{1106,12868,1122,12910},{690,12972,692,13030}}) do
    local p = guest(leg[1],leg[2])
    travel(p,{{leg[3],leg[4]}},true)
    assert(p.state.depth)
    travel(p,{{leg[1],leg[2]}},true)
    assert(not p.wading and not p.state.depth)
end

-- The beach stops short of the garden of 15 Net Loft Road.
for x=1132,1172,4 do
    for z=12792,12838,2 do assert(select(2,Terrain.sample(x,z))~="sand",("Sand on the plot at %d / %d"):format(x,z)) end
end

-- Cabins, shower and bar can be reached from the boards and every foot of a lounger stands in the sand. Saltlight has
-- more of them farther east.
local p = guest(882,12992)
for _,cabin in ipairs(Site.cabins) do
    travel(p,{{cabin.x+0.3,12990},{cabin.x+0.3,cabin.z}})
    assert(world:height(p.x,p.z)==Path.deck.y)
    travel(p,{{cabin.x+0.3,12990}})
end
travel(p,{{882,12990.5},{882,13003.5},{Site.shower.x+0.7,13001.5},{Site.shower.x+0.7,Site.shower.z}})
travel(p,{{Site.shower.x+0.7,13003.2},{882,13003.5},{882,12990.4},{877.1,12990.2}})
assert(Places.at(world,p)==Bar.id and Places[Bar.id].name=="Sandglass")

local loungers = 0
for _,item in ipairs(world.objects.all) do
    if item.shape.id=="strand_liege" and item.x<1000 then
        loungers = loungers+1
        for side=-1,1,2 do
            for _,v in ipairs({-0.8,0.84}) do
                local gap = item.y-0.135-Terrain.height(item.x+side*0.325,item.z+v)
                assert(gap<0 and gap>-0.27,("Lounger at %.1f / %.1f floats by %.3f m"):format(item.x,item.z,gap))
            end
        end
    end
end
assert(loungers==12)

-- The map target sets guests down on the deck and names the beach.
local arrivals = {}
for _,stop in ipairs(Plan.stops) do arrivals[stop.id] = stop end
local stop = assert(arrivals[Site.id])
assert(not world:blocked(stop.x,stop.z,radius) and world:height(stop.x,stop.z)==Path.deck.y)
assert(Game.location(world,{x=882,z=13010,state={}})==Site.name)

for x=552,1320,24 do
    for z=12600,13080,24 do
        local name = Game.location(world,{x=x,z=z,state={}})
        assert(name~=Site.name or math.abs(x-882)<=45 and math.abs(z-13004)<=35,("Wrong name at %d / %d"):format(x,z))
    end
end

-- Footprints belong to the sand and not to boards, deck or shower tray.
assert(Underfoot.soft(870,13010,Terrain.height(870,13010))=="sand")
local bend = Path.walk[math.floor(#Path.walk/2)]
for _,point in ipairs({{882,12990},{882,12999},{bend.x,bend.z},{Site.shower.x,Site.shower.z+0.4}}) do
    local x,z = unpack(point)
    assert(not Underfoot.soft(x,z,Terrain.height(x,z)),("Print on wood at %.1f / %.1f"):format(x,z))
end

-- Steps sound like the visible ground. Only the swash zone splashes.
local function sounds()
    local ground = require("games.linden.sound.ground")
    local dry = {snow=0,moisture=0}
    local heard = {}
    for x=560,1310,3 do
        for z=12670,13060,3 do
            local _,cover = Terrain.sample(x,z)
            local boarded = Path.near(x,z) and Path.nearest(x,z)<=0
            if boarded or cover=="sand" and not Path.near(x,z) and not Tides.height(x,z)
                and not Saltlight.surface(x,z) then
                local kind = ground(world,x,z,world:height(x,z),0,true,dry)
                assert(kind==(boarded and "wood" or "sand") or kind=="wet" and Terrain.height(x,z)<Terrain.sea+0.22,
                       ("%d / %d sounds like %s"):format(x,z,kind))
                heard[kind] = (heard[kind] or 0)+1
            end
        end
    end
    assert(heard.sand>4000 and heard.wood>20)
end
sounds()
print(("Klint beach · %d faces up to %.1f degrees, %d free spots on the boards, 7 swims, %d loungers"):format(
    faces,steepest,steps,loungers))
require("tests.klint_beach_life")
