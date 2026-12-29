local Game = require("games.linden")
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
for _,door in pairs(world.objects.entrances) do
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

local fittings={}
for _,item in ipairs(world.objects.all) do
    local id=item.shape.id
    if id:match("^ironhook_") then
        assert(item.fixed and #item.shape.levels==3,id)
        fittings[id]=true
    end
end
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
    assert(e.pocket.smokeslate==2 and e.cash==cash-1600)
    assert(Actions.apply(e,p[3],"use pocket smokeslate")=="used")
    assert(e.pocket.smokeslate==1 and not e.effect)
    stand(p[1],p[2]-3)
    assert(Places.at(world,guest)~=p[3])
end

-- The officer must be able to round the L-shaped desk from the main aisle.
for x=65.54,70,0.1 do stand(x,17.9) end
for z=17.9,24,0.1 do stand(70,z) end
