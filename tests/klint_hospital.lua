local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Site = require("games.linden.klint.hospital.site")
local Beds = require("games.linden.rest.beds")
local Collision = require("games.linden.vehicles.collision")

-- Walk through both floor seams and reverse direction on the same landing.
local function climb(world,axis)
    local p = Game.spawn(1,"Alex")
    local x,z = Site.x+axis,Site.z+Site.start
    p.x,p.z,p.state.floor = x+1,z-1,0
    local last = world:height(p.x,p.z)
    local function step(u,v)
        local old = p.z
        Levels.view(world,p.state.floor):move(p,x+u-p.x,z+v-p.z,Game.radius)
        Levels.advance(world,p,old)
        local y = Levels.view(world,p.state.floor):height(p.x,p.z)
        assert(math.abs(p.x-x-u)+math.abs(p.z-z-v)<0.001 and math.abs(y-last)<0.16,
            ("Hospital stair %d at %.2f / %.2f, y %.2f to %.2f"):format(axis,p.x,p.z,last,y))
        last = y
    end
    for s=1,-1,-2 do
        for n=1,Site.top do
            for i=-10,63 do step(s,i/10) end
            for i=1,20 do step(s*(1-i/10),6.3) end
            for i=62,-10,-1 do step(-s,i/10) end
            local level = s==1 and n or Site.top-n
            assert(p.state.floor==level and math.abs(last-Site.base(level))<0.001)
            for i=1,20 do step(s*(i/10-1),-1) end
        end
    end
end

local function doors(world)
    local count,seen = 0,{}
    local p = Game.spawn(1,"Jules")
    p.teamRoles = {team=true}
    for _,d in ipairs(world.objects.klintDoors) do
        if d.id>=16100000 and d.id<16110000 then
            assert(not seen[d.id])
            seen[d.id],count = true,count+1
            local layer = Levels.view(world,d.floor)
            p.x,p.z,p.state.floor = d.x+d.sin,d.z+d.cos,d.floor
            assert(layer:blocked(d.x,d.z,Game.radius) and d:reachable(p))
            p.move = {x=-d.sin,z=-d.cos}
            if not d.automatic then assert(Game.action(world,p,{p},"use"),d.id) end
            Game.updateDoors(world,{p},0.5,Game.radius)
            assert(world.open[d.id],d.id)
            for j=-4,4 do
                local x,z = d.x+d.sin*j/4,d.z+d.cos*j/4
                assert(not layer:blocked(x,z,Game.radius),("Door %d at %.2f / %.2f"):format(d.id,x,z))
            end
            world.open[d.id] = nil
            Game.updateDoors(world,{},1,Game.radius)
        end
    end
    assert(count==107,count)
end

-- Ride to every storey and leave the car on the last one.
local function lift(world)
    local p = Game.spawn(1,"Robin")
    p.x,p.z,p.state.floor = Site.x+Site.lift.x,Site.z+Site.lift.z,0
    for n=Site.top,0,-1 do
        assert(Game.action(world,p,{p},"lift:"..n),n)
        assert(p.state.floor==n and not Levels.view(world,n):blocked(p.x,p.z,Game.radius))
    end
    assert(not Game.action(world,p,{p},"lift:"..Site.top+1))
    p.z = p.z+4
    assert(not Game.action(world,p,{p},"lift:2"))
end

local function beds(world)
    local p = Game.spawn(1,"Sam")
    local count = 0
    for _,bed in ipairs(Beds.list(world)) do
        if Site.height(0,bed.x,bed.z) then
            local level = math.floor(bed.item.y/Site.pitch+0.5)
            local view = Levels.view(world,level)
            assert(view:blocked(bed.x,bed.z,Game.radius))
            p.state.floor = level
            for s=-1,1,2 do
                p.x,p.z = bed:point(s*0.12,bed.halfLength+0.45)
                assert(not view:blocked(p.x,p.z,Game.radius),bed.id)
                local action,selected = Game.interaction(world,p,{p})
                assert(action=="rest" and selected==bed,bed.id)
                assert(Game.action(world,p,{p},"use") and p.state.bed==bed.id,bed.id)
                assert(Game.action(world,p,{p},"use") and not p.state.bed)
            end
            count = count+1
        end
    end
    assert(count==35,count)
end

return function(world)
    for _,x in ipairs({624,672}) do
        for _,z in ipairs({11808,11856}) do
            local cell = world.grid:at(x,z)
            assert(cell.rebuilt and Site.replace(cell.houses[1]))
        end
    end
    local fleet = {list={},world=world}
    local ambulance = {spec={halfWidth=1.24,halfLength=3.45,height=3.15}}
    for x=600,696,0.5 do
        assert(not Collision.blocked(fleet,ambulance,x,0.03,11805,math.pi/2),x)
        assert(math.abs(world:height(x,11805)-0.03)<0.001)
    end
    for _,x in ipairs({649,663}) do
        assert(not Collision.blocked(fleet,ambulance,x,0.03,11809.45,math.pi/2))
    end
    for x=600,621,0.5 do
        assert(not Collision.blocked(fleet,{},x,0.03,11842,math.pi/2))
    end
    for z=11860,11872,0.25 do assert(not world:blocked(667,z,Game.radius),z) end
    for n=0,Site.top do
        local layer = Levels.view(world,n)
        assert(layer:blocked(638,11830,Game.radius))
        assert(layer:blocked(652,11834.33,Game.radius))
        assert(not layer:blocked(653,11832,Game.radius))
        assert(layer:blocked(633,11832,Game.radius))
    end
    for _,axis in ipairs(Site.cores) do climb(world,axis) end
    doors(world)
    lift(world)
    beds(world)
end
