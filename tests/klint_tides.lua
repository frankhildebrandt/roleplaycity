-- Attend a wedding at Tidebound, from Breaker Street over both decks, and swim once around the one above the surf.
local Game = require("games.linden")
local Terrain = require("games.linden.island.terrain")
local Places = require("games.linden.economy.places")
local Atlas = require("games.linden.klint.plan")
local Site = require("games.linden.klint.tides.site")
local Plan = require("games.linden.klint.tides.plan")
local Bar = require("games.linden.klint.tides.bar")
local Seats = require("games.linden.klint.tides.seats")
local ground = require("games.linden.sound.ground")
local usable = require("tests.usable")
local dt = require("engine.simulation").dt
local world = require("engine.world").new(Game.layout)

local function guest(u,v)
    local p = Game.spawn(1,"Nora")
    p.x,p.z = Site.point(u,v)
    return p
end

-- Steer a player along the waypoints at the simulation rate and watch every step.
local function travel(p,points,watch)
    for _,point in ipairs(points) do
        local x,z = unpack(point)
        local limit = 8+math.sqrt((x-p.x)^2+(z-p.z)^2)/1.1
        local time = 0
        while (x-p.x)^2+(z-p.z)^2>0.09 do
            local dx,dz = x-p.x,z-p.z
            local size = math.sqrt(dx*dx+dz*dz)
            Game.step(world,p,{x=dx/size,z=dz/size},dt)
            time = time+dt
            assert(time<limit and not p.state.ragdoll,("Stuck at %.1f / %.1f towards %.1f / %.1f"):format(p.x,p.z,x,z))
            if watch then watch(p) end
        end
    end
end

-- From the pavement down to the couple there is no step higher than the edge of the stage.
local function arrive()
    local p = Game.spawn(1,"Nora")
    p.x,p.z = 693,12837.5
    local way = {}
    for i=1,#Plan.walk,4 do way[#way+1] = {Plan.walk[i].x,Plan.walk[i].z} end
    for _,v in ipairs({-29,-20,-14,-8,-4,2.6,4.2}) do way[#way+1] = {Site.point(0,v)} end
    local last = world:height(p.x,p.z)
    travel(p,way,function(q)
        local y = world:height(q.x,q.z)
        assert(math.abs(y-last)<0.2,("Step at %.1f / %.1f"):format(q.x,q.z))
        assert(not q.wading and not q.state.depth)
        last = y
    end)
    assert(world:height(p.x,p.z)==Site.vows.y+Site.stage.h)
end

-- Nobody gets below the boards or up through them, however long they push towards the middle.
local function push(x,z)
    local p = Game.spawn(2,"Ida")
    p.x,p.z = x,z
    local a,b = Site.point(0,0)
    for _=1,180 do
        local size = math.sqrt((a-p.x)^2+(b-p.z)^2)
        Game.step(world,p,{x=(a-p.x)/size,z=(b-p.z)/size},dt)
    end
    local u,v = Site.locate(p.x,p.z)
    assert(u*u+v*v>(Site.vows.r-0.5)^2,("Below the deck at %.1f / %.1f"):format(u,v))
end

-- Wade around the piles, swim out to sea and come back to the beach on the other side.
local function swim()
    local p = guest(14,-8)
    local r = Site.vows.r+2.2
    for degrees=110,10,-20 do
        travel(p,{{Site.point(r*math.sin(math.rad(degrees)),r*math.cos(math.rad(degrees)))}})
        push(p.x,p.z)
    end
    assert(p.wading)
    travel(p,{{Site.point(0,40)}})
    assert(p.state.depth)
    for degrees=-10,-110,-20 do
        travel(p,{{Site.point(r*math.sin(math.rad(degrees)),r*math.cos(math.rad(degrees)))}})
        push(p.x,p.z)
    end
    travel(p,{{Site.point(-14,-10)}})
    assert(not p.wading and not p.state.depth)
end

arrive()
swim()

local x,z = Site.point(0,-15)
local sx,sz = Site.point(0,-40.5)
local seats = usable(world,{x1=x-25,x2=x+25,z1=z-28,z2=z+30,start={x=sx,z=sz}})
assert(seats==#Seats.rows+#Seats.table+2,seats)

-- The till stands in the open and the map sets guests down in front of both decks.
local p = guest(5.9,Site.feast.v)
assert(not world:blocked(p.x,p.z,Game.radius) and Places.at(world,p)==Bar.id)
local arrival
for _,stop in ipairs(Atlas.stops) do if stop.id==Site.id then arrival = stop end end
assert(arrival and world:height(arrival.x,arrival.z)==Site.feast.y and not world:blocked(arrival.x,arrival.z,Game.radius))
p.x,p.z = Site.point(0,0)
assert(Game.location(world,p)==Site.name)

-- Steps sound like the visible floor.
for _,spot in ipairs({{"wood",0,-4},{"paving",0,4.9},{"wood",0,-14},{"paving",0,-29},{"wood",0,-36.5},{"paving",9.3,-29},{"wood",0,-45}}) do
    local a,b = Site.point(spot[2],spot[3])
    local kind = ground(world,a,b,world:height(a,b),0,true,{snow=0,moisture=0})
    assert(kind==spot[1],("%.1f / %.1f sounds like %s"):format(spot[2],spot[3],kind))
end

-- The sand never shows through the boards.
for i=-10,10 do
    for v=-60,9,0.5 do
        local a,b = Site.point(i,v)
        local y = Plan.height(a,b)
        assert(not y or Terrain.sample(a,b)<y-0.05,("Sand on the boards at %.1f / %.1f"):format(i,v))
    end
end
print(("Tidebound · %d seats"):format(seats))
