-- Use every seat and lounger of Saltlight and fill its car park.
local Game = require("games.linden")
local Collision = require("games.linden.vehicles.collision")
local Fleet = require("games.linden.vehicles")
local Bays = require("games.linden.klint.parking.bays")
local Terrain = require("games.linden.island.terrain")
local Site = require("games.linden.klint.saltlight.site")
local usable = require("tests.usable")
local world = require("engine.world").new(Game.layout)
local area = require("tests.klint_saltlight_area")

-- All bays are taken while cars roll down the aisle and through the forecourt.
local function park()
    local fleet = Fleet.new(world)
    local p = Site.parking
    local bays = Bays.place(p,Bays.rows(p)[1],Bays.place(p,Bays.rows(p)[2],{}))
    for i,bay in ipairs(bays) do
        local car = fleet:add(i,1,{x=bay.x,y=p.y,z=bay.z},bay.yaw)
        assert(not Collision.blocked(fleet,car,car.x,car.y,car.z,car.yaw),"Bay "..i)
    end
    local car = fleet:add(900,1,{x=p.x,y=p.y,z=p.z},p.yaw)
    for v=p.road-2.4,-14,-0.25 do
        local x,z = p.x+v*p.s,p.z+v*p.c
        assert(not Collision.blocked(fleet,car,x,world:height(x,z),z,p.yaw),("Aisle at %.1f"):format(v))
    end
    for _,d in ipairs(Site.drives) do
        for u=-24,-14,0.25 do
            local x,z = Site.point(u,(d.v1+d.v2)/2)
            assert(not Collision.blocked(fleet,car,x,world:height(x,z),z,math.pi/2),("Drive at %.1f"):format(u))
        end
    end
    return #bays
end

-- Every foot of a lounger on the beach stands in the sand.
local function bedded()
    for _,item in ipairs(world.objects.all) do
        if item.shape.id=="strand_liege" and Site.near(item.x,item.z) then
            local u,v = Site.locate(item.x,item.z)
            for _,along in ipairs({-0.8,0.84}) do
                for side=-1,1,2 do
                    local gap = item.y-0.135-Terrain.height(item.x+along,item.z+side*0.325)
                    assert(gap<0 and gap>-0.27,("Lounger at %.1f / %.1f floats by %.3f m"):format(u,v,gap))
                end
            end
        end
    end
end

bedded()
local bays = park()
assert(bays==2*Site.parking.pairs)
local seats,lying = usable(world,area)
print(("Saltlight · %d seats, %d places to lie down, %d bays"):format(seats,lying,bays))
