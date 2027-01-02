-- What people do with a home: ring the changes on doors, lift, railings, leases and furniture.
local Game = require("games.linden")
local Access = require("games.linden.klint.homes.access")
local Kinds = require("games.linden.klint.homes.kinds")
local Layouts = require("games.linden.klint.homes.layouts")
local Leases = require("games.linden.klint.homes.leases")
local Levels = require("games.linden.levels")
local Lift = require("games.linden.klint.homes.lift")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local Walls = require("games.linden.klint.homes.walls")
local Doors = require("games.linden.doors")
local world = require("engine.world").new(Game.layout)
local objects,radius = world.objects,Game.radius
Stock.all()

local function person(x,z,floor)
    local p = Game.spawn(1,"Nora")
    p.x,p.z,p.state.floor = x,z,floor
    return p
end

local function doorOf(unit)
    for _,door in ipairs(Storeys.get(objects,unit.building,unit.level).doors) do
        if door.unit==unit and door.style=="flat" then return door end
    end
end

-- The person waits on the hinge side that the leaf does not sweep.
local function before(door)
    local side = door.swing>0 and -1 or 1
    return person(door.x+side*1.1*door.sin,door.z+side*1.1*door.cos,door.floor)
end

local function pass(seconds,players)
    for _=1,math.ceil(seconds*20) do Doors.step(world,players,0.05,radius) end
end

-- A flat door opens by hand, lets people through and falls shut behind them.
local function closer(unit)
    local door = assert(doorOf(unit),unit.id)
    local view,p = Levels.view(world,unit.level),before(door)
    local players = {p}
    assert(view:blocked(door.x,door.z,radius),unit.id)
    assert(Doors.toggle(world,p,players,door,radius),unit.id)
    pass(1.5,players)
    assert(not view:blocked(door.x,door.z,radius),unit.id.." stays shut")
    p.x,p.z = p.x+30,p.z+30
    pass(4,players)
    assert(not world.open[door.id] and view:blocked(door.x,door.z,radius),unit.id.." stays open")
end

-- Without a contract everybody may enter. A locked flat only lets the tenant, key holders and visitors in, but everybody out.
local function lease(unit)
    local door = doorOf(unit)
    local p = before(door)
    world.leases = Leases.new()
    local contract = world.leases:sign("tenant:0",unit,0)
    assert(not Doors.toggle(world,p,{p},door,radius),"A stranger opened "..unit.id)
    contract.guests[p] = true
    assert(Doors.toggle(world,p,{p},door,radius),"A visitor stands outside "..unit.id)
    world.open[door.id],contract.guests[p] = nil,nil
    p.x,p.z = 2*door.x-p.x,2*door.z-p.z
    assert(Access.allowed(world,p,door),"Nobody gets out of "..unit.id)
    p.x,p.z = 2*door.x-p.x,2*door.z-p.z
    world.leases:finish(contract)
    assert(Access.allowed(world,p,door))
    world.leases,world.open[door.id] = nil,nil
    pass(4,{})
end

local function ride(b)
    local car = b.plans[0].lift
    local x,z = b:point(car.x,car.z)
    local p = person(x,z,0)
    local menu = assert(Lift.cabin(p),b.id)
    for _,n in ipairs(menu.order) do
        if n~=(p.state.floor or 0) then assert(Game.action(world,p,{p},"lift:"..n),b.id.." does not reach "..n) end
        assert((p.state.floor or 0)==n and Lift.cabin(p)==menu,b.id)
        assert(math.abs(Levels.view(world,n):height(x,z)-b.y-b.heights[n])<0.05,b.id)
    end
end

-- Balconies, galleries and roofs are closed all round, except where a door leads in. Lean over just inside the edge.
local function railings(b)
    local walls = 0
    for n=1,b.top do
        local view = Levels.view(world,n)
        for _,e in ipairs(Walls.of(b.plans[n])) do
            local entry
            for _,d in ipairs(b.plans[n].doors) do entry = entry or Walls.holds(e,d) end
            if e.kind=="rail" and not entry then
                walls = walls+1
                local at = e.at+(e.a and Kinds[e.a.kind].outdoor and -0.1 or 0.1)
                for i=1,3 do
                    local along = e.from+(e.to-e.from)*i/4
                    local x,z = b:point(e.upright and at or along,e.upright and along or at)
                    assert(view:blocked(x,z,0.1),("%s level %d has a gap at %.1f / %.1f"):format(b.id,n,along,e.at))
                end
            end
        end
    end
    return walls
end

local function living(unit)
    for _,s in ipairs(unit.spaces) do if s.kind=="living" then return s end end
end

-- Furniture stands where somebody put it, never in a wall, and comes back after a restart.
local function furnish(unit)
    local b,s,model = unit.building,living(unit),"bugholzstuhl"
    local x,z = (s.x1+s.x2)/2,(s.z1+s.z2)/2
    local piece = assert(Layouts.place(objects,unit,model,unit.level,x,z,90))
    assert(select(2,Layouts.place(objects,unit,model,unit.level,x,z,0))=="taken")
    assert(select(2,Layouts.place(objects,unit,model,unit.level,s.x1,z,0))=="room")
    assert(select(2,Layouts.place(objects,unit,model,unit.level,b.w,b.d,0))=="room")
    assert(Layouts.move(objects,unit,1,x+0.2,z,45)==piece and piece.yaw==45)
    local path = os.tmpname()
    os.remove(path)
    local directory = path:match("^(.*)[/\\]") or "."
    assert(Layouts.save(objects,unit.id,directory))
    objects.layouts,objects.homes = nil,nil
    local list = assert(Layouts.load(objects,unit.id,directory))
    os.remove(directory.."/"..unit.id:gsub("/","_")..".layout")
    assert(#list==1 and list[1].model==model and math.abs(list[1].x-x-0.2)<0.001 and list[1].yaw==45)
    local found
    for _,item in ipairs(Storeys.get(objects,b,unit.level).items) do
        found = found or item.unit==unit and math.abs(item.x-select(1,b:point(x+0.2,z)))<0.01
    end
    assert(found,"The stored piece is missing in "..unit.id)
    assert(Layouts.remove(objects,unit,1) and #Layouts.of(objects,unit.id)==0)
    assert(not Layouts.decode("layout 2\n") and not Layouts.decode("layout 1\n../x 0 0 0 0\n"))
    objects.layouts,objects.homes = nil,nil
end

local rides,rails,flats = 0,0,{}
for _,b in ipairs(Stock.all()) do
    if b.plans[0].lift then
        ride(b)
        rides = rides+1
    end
    rails = rails+railings(b)
    local unit = b.units[#b.units]
    if doorOf(unit) and #flats<12 then flats[#flats+1] = unit end
end
assert(rides>=15 and rails>300 and #flats==12,rides.." "..rails.." "..#flats)
for _,unit in ipairs(flats) do closer(unit) end
lease(flats[1])
furnish(Stock.units["slate-mason-2/3b"])
