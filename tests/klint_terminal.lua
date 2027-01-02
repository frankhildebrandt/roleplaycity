local Kit = require("tests.luggage")
local Game = require("games.linden")
local Plan = require("games.linden.klint.plan")
local venue = require("games.linden.character.venues")
local Places = require("games.linden.economy.places")
local Cart = require("games.linden.economy.cart")
local Actions = require("games.linden.economy.actions")
local Record = require("games.linden.economy.record")
local world = require("engine.world").new(Game.layout)
local guest = Game.spawn(1,"Robin")

local function stand(x,z)
    guest.x,guest.z = x,13056+z
    assert(not world:blocked(x,guest.z,Game.radius),("Blocked at %.2f / %.2f"):format(x,z))
end

-- Both banks of shops must be usable from the customer side of the counter.
for _,shop in ipairs(require("games.linden.klint.airport.concessions")) do
    if shop.stock then
        stand(shop.point(0.94,-0.47))
        local order=Cart.order(shop.id,{[shop.stock[1]]=1},"cash")
        local place=Places.at(world,guest)
        assert(place==shop.id,shop.id)
        assert(Actions.apply(Record.new(),place,order)=="bought")
    else
        stand(shop.point(0,-2.5))
        assert(venue(guest)=="shop" and select(2,venue(guest))==shop)
        stand(shop.point(0,0.5))
        assert(not venue(guest))
    end
end
stand(92.4,40)
assert(Places.at(world,guest)=="atmironhook" and Places.bank("atmironhook"))
stand(92.4,42.67)
assert(not Places.at(world,guest))

-- Walkways on either side of the columns, under the board and beside the cubicles.
for z=28,41,0.25 do
    stand(86,z)
    stand(93,z-0.5)
end
for z=1,12,0.25 do stand(60,z) end
for z=36,47,0.25 do stand(71,z) end
local count=0
local terminal = {entrances={}}
require("games.linden.klint.airport.terminal").register(terminal)
for id,door in pairs(terminal.entrances) do
    assert(world.objects.entrances[id]==door)
    if door.style=="privacy" then
        assert(door.automatic and not door.teamOnly)
        count=count+1
    end
end
assert(count==11)

-- Only the document slot passes a ray through the police window.
local function through(z,y)
    return world:trace({x=90,z=13056+z,y=y},{x=91.75,z=13056+z,y=y})==1
end
assert(through(24.21,1.24))
assert(not through(24.21,1.72) and not through(24.72,1.24))
for z=17.25,26.75,0.25 do assert(not through(z,5.97)) end

-- Keep the apron path and the two public aisles clear of the new fixed furniture.
for z=48.8,61,0.25 do
    stand(82.95,z)
    stand(85.05,z)
end
for x=61,89,0.25 do
    stand(x,24.9)
    stand(x,3.22)
end
for z=36,46,0.25 do stand(59,z) end
for z=9.4,14.4,0.2 do stand(90.97,z) end
stand(69.25,8.64)
stand(81.06,18.43)
assert(world:blocked(70.37,13065.52,Game.radius))
assert(world:blocked(81.06,13073.6,Game.radius))
assert(world:blocked(78.61,13108.26,Game.radius))

-- Each cushion belongs to one existing seat. Desks and café tables need a side approach.
local pads,forecourt={},0
local function checkPad(item)
    local where=("seat %.3f / %.3f"):format(item.x,item.z)
    assert(not pads[where] and #item.shape.colliders==0,where)
    pads[where]=true
    if item.z<13056 then forecourt=forecourt+1 end
    for _,turn in ipairs({0,math.pi/2,-math.pi/2,math.pi}) do
        local x=item.x-math.sin(item.yaw+turn)*0.79
        local z=item.z-math.cos(item.yaw+turn)*0.79
        if not world:blocked(x,z,Game.radius) then
            guest.x,guest.z=x,z
            assert(Game.action(world,guest,{guest},"use") and guest.state.sitting,where)
            assert(guest.x==item.x and guest.z==item.z and guest.yaw==item.yaw,where)
            assert(Game.action(world,guest,{guest},"use") and not guest.state.sitting,where)
            assert(guest.x==x and guest.z==z,where)
            return
        end
    end
    error("No clear approach to "..where)
end

local fittings={}
for _,item in ipairs(world.objects.all) do
    local id=item.shape.id
    if id:match("^klint_column_") then
        assert(item.y==0.026 and #item.shape.colliders==6)
        for i=0,11 do
            local a = i*math.pi/6
            local c,s = math.cos(a),math.sin(a)
            assert(world:blocked(item.x+c,item.z+s,Game.radius))
            assert(not world:blocked(item.x+1.23*c,item.z+1.23*s,Game.radius))
        end
    end
    if id:match("^ironhook_") or id:match("^klint_column_") then
        assert(item.fixed and #item.shape.levels==3,id)
        assert(not id:match("^ironhook_armchair_") or Plan.district(item.x,item.z)~="Ironhook Field",id)
        fittings[id]=(fittings[id] or 0)+1
        if id=="ironhook_seat_teal" then checkPad(item) end
    end
end
assert(fittings.klint_column_city==1 and fittings.klint_column_travel==1)

-- The imported aircraft keeps the old wheel, wing and rotor clearances at its yaw.
assert(fittings.ironhook_twin==1 and #world.objects.library.ironhook_twin.colliders==11)
local c,s=math.cos(math.rad(-117)),math.sin(math.rad(-117))
for _,point in ipairs({{0,4.77},{-3.48,2.69},{3.48,2.69},{8,0},{-8,0}}) do
    local x,z=unpack(point)
    assert(world:blocked(103+x*c+z*s,13140+z*c-x*s,Game.radius))
end

assert(fittings.ironhook_guard_steel==2 and fittings.ironhook_gate_frame==1)
assert(fittings.ironhook_seat_teal==100 and forecourt==10)
assert(not fittings.ironhook_seat_blue)
local panels = {apron="ironhook_gate_leaf", security="ironhook_security_leaf"}
for _,door in ipairs(world.objects.airportGates) do
    local expected=panels[door.access]
    if expected then
        assert(door.automatic and door.panel==expected and #door.leaves==2)
        local panel=require("assets.objects."..expected..".manifest")
        assert(math.abs(panel.bounds.w-door.w/2)<0.012 and math.abs(panel.bounds.h-door.h)<0.001)
        assert(#panel.colliders==0 and #panel.levels==3)
        panels[door.access]=nil
    end
end
assert(not next(panels))
for _,x in ipairs({78.61,89.39}) do assert(world:blocked(x,13108.26,Game.radius)) end
stand(84,52.26)
for _,name in ipairs({"cigarettes","phone","bin","news","terrazzo","harbor","directory","signal","pier","sterling"}) do
    assert(fittings["ironhook_"..name],name)
end

-- Leave room to approach each cabinet, including the one beside the ATM.
for _,p in ipairs({{67.22,9.5,"smokehall"},{91.4,41.56,"smokeduty"},{94.35,-0.59,"smoketaxi"}}) do
    assert(world:blocked(p[1],13056+p[2],Game.radius))
    stand(p[1],p[2]-0.9)
    assert(Places.at(world,guest)==p[3],p[3])
    local e=Record.new()
    local cash=e.cash
    local order=Cart.order(p[3],{smokeslate=2},"cash")
    assert(Actions.apply(e,p[3],order)=="bought")
    assert(Kit.count(e.pocket,"smokeslate")==2 and e.cash==cash-1600)
    assert(Actions.apply(e,p[3],"use "..Kit.at(e.pocket,"smokeslate"))=="used")
    assert(Kit.count(e.pocket,"smokeslate")==1 and not e.effect)
    stand(p[1],p[2]-3)
    assert(Places.at(world,guest)~=p[3])
end

-- The officer must be able to round the L-shaped desk from the main aisle.
for x=65.54,70,0.1 do stand(x,17.9) end
for z=17.9,24,0.1 do stand(70,z) end

-- Both groups can fill up at once. Each guest leaves on the open side of their own chair.
local lounge={}
for _,centre in ipairs({55.97,65}) do
    for s=-1,1,2 do
        for t=-1,1,2 do
            local x,z=centre+s*1.35,13061.8+t*0.395
            local p=Game.spawn(#lounge+1,"Guest")
            p.x,p.z=x,z+t*0.79
            assert(world:blocked(x,z,Game.radius) and not world:blocked(p.x,p.z,Game.radius))
            lounge[#lounge+1]=p
            assert(Game.action(world,p,lounge,"use") and p.state.sitting)
            assert(math.abs(p.x-x)<0.001 and math.abs(p.z-z)<0.001 and p.yaw==s*math.pi/2)
        end
    end
end
for _,p in ipairs(lounge) do
    local x,z=p.standing.x,p.standing.z
    assert(Game.action(world,p,lounge,"use") and not p.state.sitting and p.x==x and p.z==z)
end
