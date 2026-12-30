local Game = require("games.linden")
local Arcade = require("games.linden.klint.arcade")
local Collision = require("games.linden.vehicles.collision")
local pickup = require("games.linden.vehicles.utility.pickup")
local bus = require("games.linden.vehicles.transit.bus")
local world = require("engine.world").new(Game.layout)
local fleet = require("games.linden.vehicles").new(world)
local axis = 12168

-- Keep the usual street line open, even before a driver moves out to pass customers.
local function sweep(spec,offset)
    local car = {spec=spec}
    local blocked = 0
    for side=-1,1,2 do
        local z = axis+side*offset
        for x=120,696,0.25 do
            if Collision.blocked(fleet,car,x,world:height(x,z),z,-side*math.pi/2) then
                blocked = blocked+1
            end
        end
    end
    return blocked
end

local city = sweep(require("games.linden.vehicles.chassis"),2.65)
local wide = sweep(pickup,2.65)
assert(city==0 and wide==0,("Crosscut · blocked samples, city car %d, pickup %d"):format(city,wide))

-- Walk around each pair, including the delivery door and the shutter on the opposite face.
assert(#Arcade==8)
world.players = {}
for _,shop in ipairs(Arcade) do
    local unit = shop.unit
    local left = math.min(shop.x-shop.w/2,unit.x-unit.w/2)-1.2
    local right = math.max(shop.x+shop.w/2,unit.x+unit.w/2)+1.2
    local walker = {x=left,z=axis-1.95,state={}}
    local function walk(x,z)
        world:move(walker,x-walker.x,z-walker.z,Game.radius)
        assert(math.abs(walker.x-x)<0.001 and math.abs(walker.z-z)<0.001,shop.name)
    end
    walk(right,axis-1.95)
    walk(right,axis+1.95)
    walk(left,axis+1.95)
    walk(left,axis-1.95)
    for _,b in ipairs({shop,unit}) do
        assert(world:blocked(b.x,b.z,Game.radius),shop.name)
        assert(Collision.blocked(fleet,{spec=pickup},b.x,0,b.z,0),shop.name)
        world.players[#world.players+1] = {x=b.x,z=axis+1.95*math.cos(b.yaw),state={}}
    end
end

-- A customer at every counter and shutter still leaves room for the widest road vehicle.
assert(sweep(bus,4.15)==0)

-- Sweep a six-metre turn between the through lane and the streets flanking the shops.
for _,junction in ipairs({120,216,312,504,600,696}) do
    for side=-1,1,2 do
        for turn=-1,1,2 do
            for i=0,90 do
                local c,s = math.cos(math.rad(i)),math.sin(math.rad(i))
                local x = junction+turn*(2.65+6*(1-s))
                local z = axis+side*(4.15+6*(1-c))
                local yaw = math.atan2(-turn*c,side*s)
                assert(not Collision.blocked(fleet,{spec=pickup},x,world:height(x,z),z,yaw),junction)
            end
        end
    end
end
