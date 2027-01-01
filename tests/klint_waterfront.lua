local Game = require("games.linden")
local Plan = require("games.linden.klint.plan")
local Quays = require("games.linden.klint.quays")
local Stairs = require("games.linden.klint.waterfront.stairs")
local Shore = require("games.linden.diving.shore")
local Collision = require("games.linden.vehicles.collision")
local dt = require("engine.simulation").dt
local world = require("engine.world").new(Game.layout)
local fleet = {world=world,list={}}
local radius = Game.radius
local sample = world.terrain.sampler()

local function walk(x,z,u,v)
    local p = {x=x,z=z}
    assert(not world:blocked(x,z,radius))
    world:move(p,u-x,v-z,radius)
    assert(math.abs(p.x-u)+math.abs(p.z-v)<0.001,("Stopped at %.2f / %.2f"):format(p.x,p.z))
end

-- Run into the coping and swim back against the face at the simulation tick rate.
local function approach(x,z,dx,dz,seconds)
    local p = Game.spawn(1,"Nora")
    p.x,p.z,p.yaw = x,z,math.atan2(-dx,-dz)
    local move = {x=dx,z=dz,run=true}
    for _=1,math.ceil(seconds/dt) do Game.step(world,p,move,dt) end
    return p
end

local runs,swims = 0,0
local function checkApproaches(wall,c,s)
    local x,z = wall.x+2*s,wall.z+2*c
    if not world:blocked(x,z,radius) and world:height(x,z)>-0.1 then
        local p = approach(x,z,-s,-c,2)
        assert(not p.wading and not p.state.ragdoll and world:height(p.x,p.z)>-0.2,
            ("Fell through quay at %.2f / %.2f"):format(x,z))
        runs = runs+1
    end
    x,z = wall.x-6*s,wall.z-6*c
    if world:height(x,z)<-4.3 then
        local p = approach(x,z,s,c,5)
        assert((p.x-wall.x)*s+(p.z-wall.z)*c < -0.82,
            ("Swam through quay at %.2f / %.2f"):format(x,z))
        swims = swims+1
    end
end

-- Sweep both ends of every streamed wall. Swimmers use a different collision layer from pedestrians and touch the face.
local swimmer = Game.spawn(1,"Nora")
swimmer.state.depth = 0
local wet = Shore.layer(world,swimmer,-5)
local walls,open = 0,0
local face = Quays.width/2+radius-0.05

-- A swimmer touches the wall. Beyond a corner the cap of the next one is in the way.
local function closed(x,z) return wet:blocked(x,z,radius) or wet:height(x,z)>-0.2 end

local bounds = Plan.bounds
world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    for _,wall in ipairs(cell.walls or {}) do
        walls = walls+1
        local c,s = math.cos(wall.yaw),math.sin(wall.yaw)
        if wall.y==0 and Stairs.clear(wall.x,wall.z,radius) then checkApproaches(wall,c,s) end
        for i=-1,1 do
            local x,z = wall.x+i*wall.w*0.49*c,wall.z-i*wall.w*0.49*s
            local where = ("Quay at %.2f / %.2f"):format(x,z)
            assert(closed(x-face*s,z-face*c),where)
            local y = world:height(x,z)
            assert(y>=wall.y+0.054 and y==sample(x,z),where)
            assert(not world.terrain.blocked(x,z),where)
            if not world:blocked(x,z,radius) then open=open+1 end
        end
    end
end)
assert(walls>750 and runs>600 and swims>730 and open>0.98*3*walls)

local function quay(x,z,nx,nz)
    local p = approach(x+3*nx,z+3*nz,-nx,-nz,3)
    local gap = (p.x-x)*nx+(p.z-z)*nz
    local where = ("Quay at %.2f / %.2f"):format(x,z)
    assert(gap>=-0.83 and gap<0 and not p.wading and not p.state.ragdoll,where)
    local q = approach(x-7*nx,z-7*nz,nx,nz,6)
    gap = (q.x-x)*nx+(q.z-z)*nz
    assert(gap<-1.1 and gap>-1.3 and q.wading,where)
    assert(world.terrain.blocked(x-nx,z-nz),where)
end

-- The railing at Mist Wharf stops passengers before the coping ends. The other quays stay open.
local guest = approach(422,11523,0,-1,3)
assert(guest.z>11520.5 and guest.z<11521 and not guest.wading,guest.z)
quay(-375,12000,1,0) -- Cinder Works
quay(1154,11718.6,-11/math.sqrt(1021),30/math.sqrt(1021)) -- Ashbank
quay(-450.4375,12749.59375,1,0) -- Ironhook
assert(not Collision.blocked(fleet,{},-373,0,12000,math.pi/2))
assert(Collision.blocked(fleet,{},-374,0,12000,math.pi/2))

-- Keep the ferry queue, freight gantry lane and both sides of the slip accessible.
walk(408,11555,408,11523)
assert(world:blocked(408,11522,radius))
walk(-375,12000,-375,11900)
walk(-368,11894,-368,11972)
assert(world:blocked(-346,11901.5,radius))
walk(-417.5,12717,-417.5,12790)
walk(-438,12717,-438,12790)
assert(world:blocked(-426,12755,radius) and world:blocked(-415.53,12763,radius))

-- Both sidewalks cross the landings. The raised slab ends at the physical deck edge.
for _,b in ipairs(Plan.bridges) do
    for side=-1,1,2 do
        local z = b.z+side*7.6
        walk(b.x-96,z,b.x+96,z)
        assert(world.terrain.blocked(b.x,b.z+side*9.65),b.name)
        assert(world:blocked(b.x-79,b.z+side*9.14,radius),b.name)
        assert(world:blocked(b.x+79,b.z+side*9.14,radius),b.name)
        if b.kind=="cable" then
            assert(world:blocked(b.x-48,b.z+side*8.1,radius),b.name)
        end
    end
end

for side=-1,1,2 do
    assert(world:blocked(711,12264+side*9.14,radius),"Pilot Bridge west parapet")
    walk(706,12264+side*7.9,706,12264+side*10.5)
    for _,link in ipairs(Plan.links) do
        local a,b = link.a,link.b
        local yaw = math.atan2(b.x-a.x,b.z-a.z)
        local nx,nz = side*math.cos(yaw),-side*math.sin(yaw)
        local x,z = (a.x+b.x)/2,(a.z+b.z)/2
        walk(a.x+nx*4.05,a.z+nz*4.05,b.x+nx*4.05,b.z+nz*4.05)
        assert(world:blocked(x+nx*5.79,z+nz*5.79,radius),link.name)
        assert(world.terrain.blocked(x+nx*6.15,z+nz*6.15),link.name)
    end
end
assert(world:blocked(244.35,12516.85,radius),"Foundry mast base")
assert(world:blocked(-236.2,12381.9,radius),"South Channel mast base")

-- The rocky west shore of The Breakers leads into the water but not back up.
local beach = approach(612,12830,-1,0,6)
assert(beach.state.depth and beach.x<600)
for _=1,math.ceil(7/dt) do Game.step(world,beach,{x=1,z=0,run=true},dt) end
assert(beach.wading and beach.x<604)

-- Both circular basins in Ravenmere Park have a continuous rim and an open path around it.
local function basin(z,r)
    for i=0,359 do
        local a = math.rad(i)
        local c,s = math.cos(a),math.sin(a)
        assert(world:blocked(408+r*c,z+r*s,radius))
        assert(not world:blocked(408+(r+0.5)*c,z+(r+0.5)*s,radius))
    end
end
basin(11880,38)
basin(11976,require("games.linden.klint.park.fountain").radius)
print(("Klint · %d quay sections, %d dry access points, %d runs, %d swims"):format(walls,open,runs,swims))
