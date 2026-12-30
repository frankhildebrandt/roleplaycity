local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Ramp = require("games.linden.klint.kcpd.ramp")
local Route = require("games.linden.klint.expressway.route")
local world = require("engine.world").new(Game.layout)
local fleet = require("games.linden.vehicles").new(world)
world.vehicles = fleet

-- Follow the rear aisle, then turn into the second bay from the left.
local function park(car)
    if car.z>=12045.72 then return end
    local goal = car.x<644.55 and math.pi or car.z>12030.5 and math.pi/2 or math.pi
    local left = (goal-car.yaw+math.pi)%(2*math.pi)-math.pi
    return {forward=1,right=math.max(-1,math.min(1,-8*left))}
end

-- Trace each approach in the simulation. Stop, dismount and reenter on the destination layer.
local function drive(x,z,dir)
    local level = dir==1 and 0 or Route.lower
    local car = fleet:add(401,1,{x=x,z=z,y=Levels.view(world,level):height(x,z)},dir==1 and math.pi or 0)
    local driver = Game.spawn(1,"Robin")
    driver.x,driver.z,driver.state.floor = x+1.5*dir,z,level
    assert(fleet:use(driver,{driver}))
    for i=1,1200 do
        local move
        if dir==1 then move=park(car)
        elseif car.z>11981 then move={forward=1} end
        if move and car.speed>5.6 then move.forward = car.speed>5.8 and -1 or 0 end
        local y = car.y
        assert(fleet:step(driver,move,1/60))
        assert(math.abs(y-car.y)<0.05 and car.damage==0,("Ramp contact %.2f / %.2f"):format(car.x,car.z))
        if car.z>12004 and car.z<12023 then assert(math.abs(car.speed)<=6.01) end
        if not move and car.speed==0 then break end
    end
    local destination = dir==1 and Route.lower or 0
    assert(car.speed==0 and driver.state.floor==destination,car.z)
    if dir==1 then assert(math.abs(car.x-640.875)<0.6 and math.abs(car.z-12047.5)<0.6) end
    assert(math.abs(car.y-(dir==1 and Ramp.base or 0.03))<0.001)
    assert(fleet:use(driver,{driver}) and not driver.state.car)
    assert(fleet:use(driver,{driver}) and driver.state.car)
    fleet.list[401] = nil
end

drive(670.5,11976,1)
drive(674.3,12038,-1)

-- The footpath follows the same grade. Crossing over the garage at street level cannot capture a walker.
local walker = {x=676,z=11984,state={floor=0}}
for _,dir in ipairs({1,-1}) do
    for i=1,176 do
        local z = walker.z+dir*0.25
        Levels.view(world,walker.state.floor):move(walker,0,dir*0.25,Game.radius)
        Levels.advance(world,walker)
        assert(math.abs(walker.z-z)<0.001,"Blocked ramp at "..z)
        assert(walker.state.floor==(z>=11987 and Route.lower or 0))
    end
end
walker.x,walker.z = 666,12010
Levels.advance(world,walker)
assert(walker.state.floor==0 and not Route.onDeck(walker.x,0,walker.z))
local cellar = Levels.view(world,Route.lower)
walker.x,walker.z,walker.state.floor = 673,12039,Route.lower
for _,p in ipairs({{x=633,z=12039},{x=633,z=12004},{x=629,z=12004},{x=629,z=12006.2}}) do
    cellar:move(walker,p.x-walker.x,p.z-walker.z,Game.radius)
    Levels.advance(world,walker)
    assert(walker.state.floor==Route.lower and cellar:height(walker.x,walker.z)==Ramp.base)
    assert(math.abs(walker.x-p.x)+math.abs(walker.z-p.z)<0.001,"Blocked route to KCPD elevator")
end
