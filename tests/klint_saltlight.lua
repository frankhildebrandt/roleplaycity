-- Spend a day at Saltlight: from the car park to the bar, through both pools, up to the roof, onto the stage and into the
-- sea. Every seat and lounger must work, every car must fit and nobody may wake up in a wall.
local Game = require("games.linden")
local Terrain = require("games.linden.island.terrain")
local Places = require("games.linden.economy.places")
local Atlas = require("games.linden.klint.plan")
local Levels = require("games.linden.levels")
local Site = require("games.linden.klint.saltlight.site")
local Plan = require("games.linden.klint.saltlight.plan")
local Pools = require("games.linden.klint.saltlight.pools")
local Trail = require("games.linden.klint.saltlight.trail")
local ground = require("games.linden.sound.ground")
local dt = require("engine.simulation").dt
local world = require("engine.world").new(Game.layout)
local levels = Site.levels

-- Steer a player along points of the site at the simulation rate and report every step to "watch".
local function travel(p,points,watch)
    for _,point in ipairs(points) do
        local x,z = Site.point(unpack(point))
        local limit,time = 8+math.sqrt((x-p.x)^2+(z-p.z)^2)/1.1,0
        while (x-p.x)^2+(z-p.z)^2>0.04 do
            local dx,dz = x-p.x,z-p.z
            local size = math.sqrt(dx*dx+dz*dz)
            Game.step(world,p,{x=dx/size,z=dz/size},dt)
            time = time+dt
            local u,v = Site.locate(p.x,p.z)
            assert(time<limit and not p.state.ragdoll,("Stuck at %.2f / %.2f towards %.1f / %.1f"):format(u,v,point[1],point[2]))
            if watch then watch(p) end
        end
    end
end

local function height(p)
    return Levels.view(world,p.state.floor or 0):height(p.x,p.z)
end

-- No step between the car park and the counter is higher than the edge of a board.
local function arrive()
    local p = Game.spawn(1,"Nora")
    local way = {}
    for i=1,#Trail.points,3 do way[#way+1] = {Site.locate(Trail.points[i].x,Trail.points[i].z)} end
    local lot = Site.parking
    p.x,p.z = lot.x,lot.z
    for _,point in ipairs({{-12,-15},{-5,0},{3,0},{8,-0.5},{8,-6},{5.9,-6.8},{5.9,-7.4}}) do way[#way+1] = point end
    local last = height(p)
    travel(p,way,function(q)
        local y = height(q)
        assert(math.abs(y-last)<0.2 and not q.wading and not q.state.depth)
        last = y
    end)
    assert(height(p)==levels.deck)
    return p
end

-- Walk down the steps at the shallow end, swim to the far end and come back out the same way.
local function swim(p,pool)
    local v = (pool.v1+pool.v2)/2
    travel(p,{{pool.u1-1,v},{pool.u1+0.8,v}})
    assert(not p.state.depth,"The shelf is too deep")
    travel(p,{{pool.u2-0.6,v}})
    assert(p.state.depth,"The pool is too shallow")
    travel(p,{{pool.u1-1,v}})
    assert(not p.state.depth and height(p)==pool.deck)
end

local function roof(p)
    local v = (Site.stairs.v1+Site.stairs.v2)/2
    travel(p,{{12.6,-21},{11.6,v},{3,v},{3.2,-19},{6,-8}})
    assert(p.state.floor==1 and height(p)==levels.roof)
    travel(p,{{1.7,-7.6}})
    assert(Game.action(world,p,{p},"use") and p.state.sitting,"The bench on the roof offers no seat")
    assert(Game.action(world,p,{p},"use") and not p.state.sitting)
    travel(p,{{3.2,-19},{3,v},{11.6,v},{12.6,-21}})
    assert((p.state.floor or 0)==0 and height(p)==levels.deck)
end

local function perform(p)
    travel(p,{{14.4,11.5},{19.5,12.6},{19.5,22},{17,23},{14.5,28},{14.5,31.5},{18.5,31.8},{20.5,33.5},{23,33.5}})
    assert(height(p)==levels.stage)
    travel(p,{{20.5,33.5},{18.5,31.8},{14.5,31.5},{14.5,26},{Site.dance.u,Site.dance.v-3}})
    assert(height(p)==levels.deck)
end

-- Down the stairs, across the sand until the sea carries the swimmer, and back onto the deck.
local function bathe(p)
    travel(p,{{33,12},{37.4,12},{44,12},{94,12}})
    assert(p.state.depth,"The sea is too shallow")
    travel(p,{{44,12},{37.4,12},{33,12}})
    assert(not p.state.depth and not p.wading and height(p)==levels.deck)
end

local function operation()
    local p = Game.spawn(1,"Nora")
    p.x,p.z = Site.point(5.6,-13)
    assert(Places.at(world,p)==Site.id,"The till is out of reach")
    local arrival
    for _,stop in ipairs(Atlas.stops) do if stop.id==Site.id then arrival = stop end end
    assert(arrival and not world:blocked(arrival.x,arrival.z,Game.radius))
    assert(Game.location(world,p)==Site.name)
    for _,spot in ipairs({{"paving",-10,0},{"paving",15,15},{"wood",25,33.5},{"wet",25,0},{"sand",42,5}}) do
        local x,z = Site.point(spot[2],spot[3])
        local kind = ground(world,x,z,world:height(x,z),0,true,{snow=0,moisture=0})
        assert(kind==spot[1],("%d / %d sounds like %s"):format(spot[2],spot[3],kind))
    end
end

-- The ground stays below every floor. On the sand in front of the deck it is the floor.
local function covered()
    for x=1140,1262 do
        for z=12668,12796 do
            local y = Plan.surface(x,z)
            assert(not y or Terrain.sample(x,z)<y-0.02,("The ground shows at %d / %d"):format(x,z))
        end
    end
end

local p = arrive()
travel(p,{{8,-6},{8,0}})
swim(p,Site.pools[1])
travel(p,{{14.4,0},{14.4,-17}})
roof(p)
travel(p,{{14.4,-21},{11.4,-25.5}})
swim(p,Site.pools[2])
travel(p,{{11.4,-25.5},{14.4,-21},{14.4,0}})
perform(p)
bathe(p)
operation()
covered()
assert(Pools.level(Site.point(25,0))<levels.deck)
print("Saltlight · every way is open")
