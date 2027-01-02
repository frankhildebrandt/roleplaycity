-- The Old Town Hall on foot: steps, ramp and the gate of its car park, every room and seat, the staff door and the map.
local Game = require("games.linden")
local Plan = require("games.linden.klint.plan")
local Levels = require("games.linden.levels")
local Seats = require("games.linden.seats")
local Lift = require("games.linden.klint.kcpd.lift")
local Civic = require("games.linden.klint.civic")
local Sites = require("games.linden.klint.parking.sites")
local Bays = require("games.linden.klint.parking.bays")
local Site = require("games.linden.klint.townhall.site")
local world = require("engine.world").new(Game.layout)
local step = 0.25
local doors = {}

for _,d in ipairs(world.objects.klintDoors) do
    if d.id>=16113000 and d.id<16114000 then doors[#doors+1] = d end
end
assert(#doors==18,#doors)

local function person(id,u,v,floor)
    local p = Game.spawn(id,"Person "..id)
    p.x,p.z,p.state.floor = Site.x+u,Site.z+v,floor or 0
    return p
end

-- Everything a walker reaches from one place. Shut doors stay shut unless they are listed as open.
local function flood(floor,u,v)
    local view = Levels.view(world,floor)
    local seen,queue = {},{}
    local function visit(x,z,y)
        local key = x*4+z*4*65536
        if seen[key] or math.abs(x-Site.x)>24 or math.abs(z-Site.z)>20 or view:blocked(x,z,Game.radius) then return end
        if y and math.abs(view:height(x,z)-y)>0.2 then return end
        seen[key],queue[#queue+1] = true,{x,z}
    end
    visit(math.floor((Site.x+u)/step)*step,math.floor((Site.z+v)/step)*step)
    local i = 1
    while queue[i] do
        local x,z = unpack(queue[i])
        local y = view:height(x,z)
        visit(x+step,z,y) visit(x-step,z,y) visit(x,z+step,y) visit(x,z-step,y)
        i = i+1
    end
    return function(a,b) return seen[math.floor((Site.x+a)/step)*step*4+math.floor((Site.z+b)/step)*step*4*65536] end
end

-- Steps and ramp each lead from the pavement to the entrance without a ledge.
local function approach(route)
    local p = person(1,route[1][1],route[1][2])
    for i=2,#route do
        local x,z = Site.x+route[i][1],Site.z+route[i][2]
        local n = math.ceil(math.max(math.abs(x-p.x),math.abs(z-p.z))/0.05)
        for j=n,1,-1 do
            local before = world:height(p.x,p.z)
            world:move(p,(x-p.x)/j,(z-p.z)/j,Game.radius)
            assert(math.abs(world:height(p.x,p.z)-before)<0.16)
        end
        assert(math.abs(p.x-x)+math.abs(p.z-z)<0.01,("Blocked before %.1f / %.1f"):format(unpack(route[i])))
    end
    assert(math.abs(world:height(p.x,p.z)-Site.y)<0.001)
end
approach({{1,-17},{1,-10.6}})
local lot = Sites[#Sites]
assert(lot.address=="24 Blackwater Boulevard")
approach({{-27.8,-13.6},{-25.5,-13.6},{-25.5,-12.6},{-16.5,-12.2},{-4,-12.2},{0,-12.2},{0,-10.6}})
local wide = 0
local bays = Bays.of(lot)
for _,b in ipairs(bays) do if b.width>3.5 then wide = wide+1 end end
assert(#bays==17 and wide==2)

-- With the public doors open every public room can be reached, and the same upstairs behind the staff door.
local staff
for _,d in ipairs(doors) do if d.access then staff = d end end
assert(staff and staff.access=="townhall" and staff.floor==1 and not staff.lockId)
local closed = flood(1,-5.5,3.4)
assert(closed(-7.6,0.8) or closed(-5.5,3),"The lobby is cut off")
for u=-15.5,15.5,0.5 do
    for v=-9,9,0.5 do
        assert(not (closed(u,v) and Site.internal(1,Site.x+u,Site.z+v)),("Way around the staff door at %.1f / %.1f"):format(u,v))
    end
end
for _,d in ipairs(doors) do world.open[d.id] = true end
Game.updateDoors(world,{},1,Game.radius)
local rooms = {[0]={lift={-7.6,0.5},reception={0.2,6.6},waiting={-6,6.6},accessible={-7.3,-6.4},washroom={-4.5,-6.4},
    assembly={9.5,-5},stage={9.5,6.2}},
    {lift={-7.6,0.5},lobby={-5,3.4},support={9.6,-3.5},meeting={0.3,-5.5},lead1={-12.4,-3.8},lead2={-12.4,-0.4},
        files={-13,7.4},kitchen={-7.5,6.3},washroom={-5,-6}}}
for i=1,5 do rooms[0]["talk"..i] = {-12.6,(i-3)*3.68} end
for floor=0,1 do
    local reached = flood(floor,floor==0 and 0 or -5,floor==0 and -8 or 3.4)
    for name,at in pairs(rooms[floor]) do assert(reached(unpack(at)),name.." cannot be reached") end
end

-- Sit down on every chair and get up again beside it.
local count = {[0]=0,0}
for floor=0,1 do
    local view = Levels.view(world,floor)
    view.grid:visit(Site.x-16,Site.z-9.5,Site.x+16,Site.z+9.5,function(cell)
        for _,seat in ipairs(cell.seats) do
            if Site.inside(seat.x,seat.z) then
                local p = person(1,0,0,floor)
                local free
                for i=0,107 do
                    local a,r = math.rad(i%36*10),0.7+math.floor(i/36)*0.2
                    local x,z = seat.x+r*math.sin(a),seat.z+r*math.cos(a)
                    if not view:blocked(x,z,Game.radius) then
                        p.x,p.z = x,z
                        free = Seats.nearest(view,p,{})==seat
                        if free then break end
                    end
                end
                assert(free,("No way to the seat at %.2f / %.2f on floor %d"):format(seat.x-Site.x,seat.z-Site.z,floor))
                count[floor] = count[floor]+1
            end
        end
    end)
end
assert(count[0]>=12+20+40+3+2,count[0])
for _,d in ipairs(doors) do world.open[d.id] = nil end
Game.updateDoors(world,{},2,Game.radius)

-- The team opens the staff door and takes a guest along. Guests never open it, but nobody stays locked in.
local guest,team = person(2,0,0),person(3,0,0)
team.teamRoles = {team=true}
local function stand(p,distance)
    p.x,p.z,p.state.floor = staff.x+distance*staff.sin,staff.z+distance*staff.cos,1
end
local function wait(players) for _=1,120 do Game.updateDoors(world,players,1/30,Game.radius) end end
local both = {guest,team}
local outside = Site.internal(1,staff.x+0.7*staff.sin,staff.z+0.7*staff.cos) and -1 or 1
for side=-1,1,2 do
    team.x = Site.x+60
    stand(guest,0.8*side)
    wait(both)
    assert(not Game.action(world,guest,both,"use") and not world.open[staff.id])
    stand(team,0.9*side)
    guest.x = Site.x+60
    assert(Game.action(world,team,both,"use") and world.open[staff.id])
    team.x = Site.x+60
    wait(both)
    assert(not world.open[staff.id])
end
stand(guest,0.8*outside)
Game.updateDoors(world,{guest},1/30,Game.radius)
assert(not Game.action(world,guest,{guest},"use"))
stand(guest,-0.8*outside)
assert(Game.action(world,guest,{guest},"use") and world.open[staff.id])
world.open[staff.id] = nil

-- The lift stops on both floors.
local rider = person(4,Site.lift.x,Site.lift.z)
assert(Lift.at(rider) and Lift.ride(world,rider,{rider},1,Game.radius) and rider.state.floor==1)
assert(Lift.ride(world,rider,{rider},0,Game.radius) and rider.state.floor==0)

local target = Plan.stops[#Plan.stops]
assert(target.id=="klintoldhall" and math.abs(target.x-Site.x)<1)
assert(Game.action(world,rider,{rider},"travel:"..target.id) and Game.location(world,rider)==target.name)

-- Triangles stay within the range of the courthouse, lamps too.
local mesh = {}
function mesh:triangle() self.count = self.count+1 end
function mesh:box() self.count = self.count+12 end
function mesh:tube(_,_,_,_,_,_,_,tip,n) self.count = self.count+n*(tip>0 and 4 or 2) end
function mesh:oval(_,_,_,_,_,_,n) self.count = self.count+2*n*(math.floor(n/2)-1) end
function mesh:grass(_,_,_,_,_,blades) self.count = self.count+2*blades end
function mesh:card() self.count = self.count+2 end
function mesh:vertexCount() return 3*self.count end
for _,name in ipairs({"wallUV","flag","hem","plant","still","joint","sheet"}) do mesh[name] = function() end end
local function measure(x,z)
    local totals,lamps = {},0
    local cell = world.grid:at(x,z)
    for detail=0,3 do
        mesh.count = 0
        Civic.draw(mesh,cell,detail)
        totals[detail+1] = mesh.count
    end
    Civic.lights({light=function() lamps = lamps+1 end},cell,1)
    return totals,lamps
end
local court,theirs = measure(629,11949.5)
local hall,ours = measure(Site.x,Site.z)
print(("Old Town Hall · %d seats · triangles %s · lamps %d · courthouse %s · %d"):format(
    count[0]+count[1],table.concat(hall,", "),ours,table.concat(court,", "),theirs))
for i=1,4 do assert(hall[i]<=court[i]*1.25,("LOD %d has %d triangles"):format(i-1,hall[i])) end
assert(hall[1]>hall[2] and hall[2]>hall[3] and hall[3]>=hall[4] and ours<=theirs*1.1)
