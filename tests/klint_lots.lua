local Game = require("games.linden")
local Gates = require("games.linden.klint.breakers.gates")
local club = {["7 Net Loft Road"]=true,["9 Net Loft Road"]=true,["11 Net Loft Road"]=true,["13 Net Loft Road"]=true}

-- A point in the frame of a house or gate.
local function at(p,u,v)
    return p.x+u*p.cos+v*p.sin,p.z-u*p.sin+v*p.cos
end

-- The roadway and both pavements lead through the arch, and both piers stand firm.
local function passage(world,p)
    local lanes = p.kind.half>3 and {-4.05,-1.7,0,1.7,4.05} or {-0.8,0,0.8}
    for v=-5,5,0.25 do
        for _,u in ipairs(lanes) do
            local x,z = at(p,u,v)
            assert(not world:blocked(x,z,Game.radius),p.name.." passage")
        end
    end
    for s=-1,1,2 do
        local x,z = at(p,s*(p.kind.half+p.kind.pier/2),0)
        assert(world:blocked(x,z,Game.radius),p.name.." pier")
    end
end

-- No lamp post or trunk stands in front of an arch, its walls or a name stone.
local function view(world,p)
    local half = p.kind and p.kind.half+p.kind.pier or p.w/2
    world:solids(p.x-20,p.z-20,p.x+20,p.z+20,function(box)
        if box.w>0.8 or box.d>0.8 or box.h<4 or (box.y or 0)>1 then return end
        local u,v = (box.x-p.x)*p.cos-(box.z-p.z)*p.sin,(box.x-p.x)*p.sin+(box.z-p.z)*p.cos
        assert(math.abs(u)>half or v<1 or v>10,p.name.." hidden by a post")
    end)
end

-- Hedges and walls stop people where they are drawn, on level ground and clear of the drive.
local function garden(world,b)
    local lawn = world.terrain.sampler(true)
    for _,box in ipairs(b.lot.hedges) do
        assert(world:blocked(box.x,box.z,Game.radius),b.address.." hedge")
        for s=-1,1 do
            local x,z = at(box,s*box.w/2,0)
            assert(math.abs(lawn(x,z))<0.2,b.address.." hedge off the ground")
        end
    end
    for v=b.d/2+0.6,b.d/2+b.path.d,0.25 do
        local x,z = at(b,b.path.center,v)
        assert(not world:blocked(x,z,Game.radius),b.address.." drive")
    end
end

return function(world)
    local lots,terraces = 0,0
    for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
        assert(not (b.lot and club[b.address]),b.address)
        if b.lot then
            garden(world,b)
            lots,terraces = lots+1,terraces+(b.lot.terrace and 1 or 0)
        end
    end
    for _,p in ipairs(Gates.list) do
        passage(world,p)
        view(world,p)
    end
    for _,p in ipairs(Gates.signs) do view(world,p) end
    assert(lots>60 and terraces>40 and #Gates.list==7 and #Gates.signs==2)
    print(("The Breakers · %d gardens, %d terraces, %d gates"):format(lots,terraces,#Gates.list))
end
