local Game = require("games.linden")
local Fleet = require("games.linden.vehicles")
local Collision = require("games.linden.vehicles.collision")
local Motors = require("games.linden.klint.motors")
local Sites = require("games.linden.klint.motors.sites")
local highside = require("tests.klint_highside")

-- Pillars of the elevated road stand in the middle of Ravenmere Drive, so this yard is entered by turning in.
local turning = {classic=true}

-- Swing a truck from the near lane through a quarter circle until it faces the gate.
local function turnIn(car,p,x,blocked)
    local lane,radius = 6.5,8
    for degrees=0,90,5 do
        local a = math.rad(degrees)
        car.yaw = p.yaw+math.pi/2-a
        assert(not blocked(lane-radius*(1-math.cos(a)),x+radius*(1-math.sin(a))),
            p.name.." cannot turn in at "..degrees)
    end
    car.yaw = p.yaw
    return lane-radius
end

-- Approach each closed gate with a real truck, enter the hall and back out to the road.
local function bay(world,p,side)
    local x = side*17
    local fleet = world.vehicles
    local car = fleet:add(400,8,p,p.yaw)
    local function blocked(z,u)
        car.x,car.z = Sites.point(p,u or x,z)
        car.y = world:height(car.x,car.z)
        return Collision.blocked(fleet,car,car.x,car.y,car.z,car.yaw)
    end
    assert(blocked(p.front),p.name)
    assert(not blocked(p.front+6),p.name)
    Game.updateDoors(world,{},0.8,Game.radius)
    local start = turning[p.kind] and turnIn(car,p,x,blocked) or 11
    for z=start,p.front-14,-0.5 do
        assert(not blocked(z),p.name.." blocked at "..x.." / "..z)
        assert(car.y<0.05,p.name.." raised kerb at "..z)
    end
    assert(blocked(p.front-19),p.name.." missing rear wall")
    Game.updateDoors(world,{},3,Game.radius)
    assert(blocked(p.front),p.name.." gate left open")
    assert(not blocked(p.front-6))
    Game.updateDoors(world,{},0.8,Game.radius)
    for z=p.front-14,start,0.5 do assert(not blocked(z),p.name) end
    fleet.list[400]=nil
    Game.updateDoors(world,{},3,Game.radius)
end

local function enter(world,p)
    local player = Game.spawn(1,"Robin")
    local players = {player}
    player.x,player.z = Sites.point(p,0,1.5)
    local function walk(x,z)
        local tx,tz = Sites.point(p,x,z)
        world:move(player,tx-player.x,tz-player.z,Game.radius)
        assert(math.abs(player.x-tx)+math.abs(player.z-tz)<0.001,p.name.." blocked at "..x.." / "..z)
    end
    local function cross(z,direction)
        walk(0,z+0.27-direction)
        player.move = {x=p.s*direction,z=p.c*direction}
        Game.updateDoors(world,players,0.6,Game.radius)
        player.move = nil
        walk(0,z+direction*1.32)
    end
    cross(p.front,-1)
    cross(p.office,-1)
    local z = p.office-1.84
    walk(0,z)
    for s=-1,1,2 do
        walk(s*0.67,z)
        local verb,d = Game.interaction(world,player,players)
        assert(verb=="open" and d.object.shape.id==(s==-1 and "klintshop_buerotuer" or "klintshop_wctuer"),p.name)
        assert(Game.action(world,player,players,"use"))
        Game.updateDoors(world,players,0.8,Game.radius)
        walk(s*2.72,z)
        if s==-1 then walk(-3.55,z) else walk(2.72,z-1.3) end
        assert(Game.action(world,player,players,"use") and player.state.sitting,p.name)
        assert(Game.action(world,player,players,"use") and not player.state.sitting,p.name)
        walk(s*2.72,z)
        walk(s*0.67,z)
        assert(Game.action(world,player,players,"use"))
        Game.updateDoors(world,players,0.8,Game.radius)
        assert(world:blocked(d.x,d.z,Game.radius))
        walk(0,z)
    end
    cross(p.office,1)
    cross(p.front,1)
    walk(0,1.5)
    Game.updateDoors(world,{},3,Game.radius)
end

return function(world)
    local previous = world.vehicles
    world.vehicles = Fleet.new(world)
    for _,p in ipairs(Sites) do
        local x,z = Sites.point(p,0,-p.depth/2)
        local count = 0
        world.grid:visit(x-12,z-12,x+12,z+12,function(cell)
            for _,b in ipairs(cell.houses) do
                if Motors.replace(b) then
                    assert(b.rebuilt,b.address)
                    count=count+1
                end
            end
        end)
        assert(count==#p.lots,p.name)
        for side=-1,1,2 do bay(world,p,side) end
        enter(world,p)
        if p.kind=="cycles" then highside(world,p) end
    end
    world.vehicles=previous
    print("PASS Klint automotive yards, truck gates, offices and washrooms")
end
