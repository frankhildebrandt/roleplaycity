-- The businesses opposite the airport terminal: a meal at Hopper's, a suite at The Layover and the yard of Bulkhead Freight.
local Kit = require("tests.luggage")
local Fixture = require("tests.economy.fixture")
local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Fleet = require("games.linden.vehicles")
local Game = require("games.linden")
local Pace = require("tests.pace")
local Places = require("games.linden.economy.places")
local Stock = require("games.linden.klint.homes.stock")
local plots = require("games.linden.klint.gateway.plots")
local f = Fixture.new()
local sim,world = f.sim,f.sim.world
local guest = f:join(1,"Nora")

-- Let the pause after an action pass, also on the way out of a seat.
local function rest()
    sim:input(guest,nil)
    for _=1,20 do sim:step() end
end

local function prompt() return Game.interaction(world,guest,sim.players) end

-- Walk with ordinary input through a list of points. A closed door in the way is opened by hand.
local function walk(name,point,...)
    for _,to in ipairs({...}) do
        local x,z = point(to[1],to[2])
        local arrived
        for _=1,Pace.ticks(x-guest.x,z-guest.z)+120 do
            local dx,dz = x-guest.x,z-guest.z
            local d = math.sqrt(dx*dx+dz*dz)
            arrived = d<0.06
            if arrived then break end
            local u,v = guest.x,guest.z
            sim:input(guest,{x=dx/d,z=dz/d})
            sim:step()
            if math.abs(guest.x-u)+math.abs(guest.z-v)<0.001 and prompt()=="open" then sim:action(guest,"use") end
        end
        assert(arrived,("%s blocked at %.2f / %.2f on the way to %.2f / %.2f"):format(name,guest.x,guest.z,x,z))
    end
    rest()
end

local function sit(model)
    local verb,seat = prompt()
    assert(verb=="sit" and seat.object.shape.id==model,model.." "..tostring(verb))
    assert(sim:action(guest,"use") and guest.state.sitting,model)
    rest()
    assert(sim:action(guest,"use") and not guest.state.sitting,model)
end

local function diner()
    local site = assert(Places.hoppers)
    local origin = require("games.linden.klint.gateway.stores")[1].origin
    local function point(x,z) return origin.x+x,origin.z+z end
    guest.x,guest.z = site.x,site.z+10
    assert(sim:action(guest,"travel:hoppers"))
    assert(world:blocked(origin.x,origin.z,Game.radius) and not Places.at(world,guest))
    walk("Hopper's",point,{0,1.2},{0,-4},{-1.5,-7.8})
    assert(Game.location(world,guest)=="Hopper's" and Places.at(world,guest)==site.id)
    guest.economy.pocket = Kit.fill("pocket",{})
    for _,meal in ipairs({"burger","fries","cola"}) do
        f:action(guest,"buy "..meal.." cash","bought")
        assert(Kit.count(guest.economy.pocket,meal)==1,meal)
    end
    walk("Kitchen",point,{-7,-7.8},{-7,-10.8},{0,-10.8},{-7,-10.8},{-7,-13.8},{0,-13.8},{-7,-13.8},{-7,-7.8})
    for side=-1,1,2 do
        walk("Booths",point,{side*8.1,-7.8})
        for _,z in ipairs({-7.35,-4.55,-1.75}) do
            for bench=-1,1,2 do
                walk("Booths",point,{side*8.1,z+bench*0.3})
                sit("restaurant_bank")
            end
        end
        walk("Booths",point,{side*8.1,-7.8})
    end
    walk("Washroom",point,{6.9,-7.8},{6.9,-10.4},{9,-11.3})
    sit("polizei_wc")
    walk("Hopper's",point,{6.9,-10.4},{6.9,-7.8},{0,-7.8},{0,1.5})
end

local function hotel()
    local b
    for _,home in ipairs(Stock.all()) do if home.id=="layover-hotel" then b = home end end
    local entrance,lift = nil,b.plans[0].lift
    for _,d in ipairs(b.plans[0].doors) do if d.street then entrance = d end end
    local function point(u,v) return b:point(u,v) end
    guest.x,guest.z = point(entrance.x,b.d/2+4)
    walk("Lobby",point,{entrance.x,entrance.z-2},{-2,2.5},{entrance.x,0},{lift.x,0},{lift.x,lift.z})
    assert(sim:action(guest,"lift:5") and guest.state.floor==5)
    local unit = b.units[#b.units]
    local door
    for _,d in ipairs(b.plans[5].doors) do if d.unit==unit and d.style=="flat" then door = d end end
    local side = door.z>0 and 1 or -1
    walk("Suite "..unit.label,point,{lift.x,0},{door.x,0},{door.x,door.z+side*0.9})
    assert(guest.state.floor==5)
end

-- Both trucks leave their dock under their own power and the free gate between them takes a third one.
local function yard()
    world.vehicles = Fleet.new(world)
    local trucks = {}
    for _,car in ipairs(world.vehicles.list) do
        local u,v = math.abs(car.x-plots.freight.x),math.abs(car.z-plots.freight.z)
        if u<plots.freight.w/2 and v<plots.freight.d/2 then trucks[#trucks+1] = car end
    end
    assert(#trucks==2)
    for i,truck in ipairs(trucks) do
        assert(truck.spec==require("games.linden.vehicles.transit.truck"))
        for x=truck.x,116,-0.25 do
            assert(not Collision.blocked(world.vehicles,truck,x,world:height(x,12984.3),12984.3,truck.yaw),"Free gate "..x)
        end
        local driver = Game.spawn(i,"Gast")
        driver.x,driver.z = Chassis.point(truck,-truck.spec.halfWidth-0.45,truck.spec.seatZ)
        assert(not world:blocked(driver.x,driver.z,Game.radius),"No way to the cab")
        assert(world.vehicles:use(driver,{driver}) and driver.state.car==truck.id)
        for _=1,1800 do
            Game.step(world,driver,{x=0,z=truck.speed<3 and -1 or 0},1/60)
            if truck.x<114 then break end
        end
        assert(truck.x<114,("Truck stopped at %.2f / %.2f"):format(truck.x,truck.z))
    end
end

diner()
hotel()
yard()
