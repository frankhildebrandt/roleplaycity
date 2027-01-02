local Game = require("games.linden")
local Stations = require("games.linden.island.stations")
local Fleet = require("games.linden.vehicles")
local Collision = require("games.linden.vehicles.collision")
local Assistance = require("games.linden.vehicles.assistance")

-- Sweep the full car footprint from both curb cuts around a seven-metre bend into the bay.
local function approach(fleet,station,model)
    local kind = model==3 and "electric" or "fuel"
    local bay = station.bays[kind]
    local car = fleet:add(400,model,bay,bay.yaw)
    local function clear(x,z,yaw)
        local y = fleet.world:height(x,z)
        assert(y==0.03 and not Collision.blocked(fleet,car,x,y,z,yaw),station.name.." "..kind)
    end
    for s=-1,1,2 do
        for z=bay.z+7,station.z+22,0.5 do clear(bay.x+s*12.5,z,0) end
        for i=0,30 do
            local t = i*math.pi/60
            clear(bay.x+s*(5.5+7*math.cos(t)),bay.z+7-7*math.sin(t),s*t)
        end
        for u=0,5.5,0.5 do clear(bay.x+s*u,bay.z,s*math.pi/2) end
    end
    car.energy = 0.6
    local offer = Assistance.offer(car)
    assert(Stations.nearest(car)==station and offer.action==kind and offer.price>0)
    assert(Collision.blocked(fleet,car,bay.x,0.03,bay.z+3,bay.yaw))
end

local function office(world,origin)
    local player = Game.spawn(1,"Robin")
    local players = {player}
    local function walk(x,z)
        local tx,tz = origin.x+x,origin.z+z
        world:move(player,tx-player.x,tz-player.z,Game.radius)
        assert(math.abs(player.x-tx)+math.abs(player.z-tz)<0.001,"Blocked office at "..tx..","..tz)
    end
    local function cross(direction,z)
        player.move = {x=0,z=direction}
        Game.updateDoors(world,players,0.5,Game.radius)
        player.move = nil
        walk(0,z)
    end
    player.x,player.z = origin.x,origin.z+5.9
    cross(-1,1.84)
    assert(world:blocked(origin.x,origin.z,Game.radius))
    for s=-1,1,2 do
        walk(s*0.67,1.84)
        local verb,door = Game.interaction(world,player,players)
        assert(verb=="open" and door.object.shape.id==(s==1 and "klintshop_buerotuer" or "klintshop_wctuer"))
        assert(Game.action(world,player,players,"use"))
        Game.updateDoors(world,players,0.8,Game.radius)
        walk(s*2.72,1.84)
        if s==1 then walk(3.55,1.84) else walk(-2.72,3.14) end
        assert(Game.action(world,player,players,"use") and player.state.sitting)
        assert(Game.action(world,player,players,"use") and not player.state.sitting)
        walk(s*2.72,1.84)
        walk(s*0.67,1.84)
        assert(Game.action(world,player,players,"use"))
        Game.updateDoors(world,players,0.8,Game.radius)
        assert(world:blocked(door.x,door.z,Game.radius))
        walk(0,1.84)
    end
    walk(0,3.8)
    cross(1,5.9)
end

return function(world)
    local fleet,count = Fleet.new(world),0
    for _,p in ipairs(Stations.klint) do
        if p.office then
            assert(world.grid:at(p.x,p.z).fuel==p)
            assert(world:blocked(p.x,p.z+9,Game.radius))
            for kind=2,4 do approach(fleet,p,kind) end
            office(world,p.office)
            count = count+1
        end
    end
    assert(count==5)
end
