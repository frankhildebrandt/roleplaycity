local Lane = require("games.linden.klint.expressway.auxiliary")
local Parking = require("games.linden.klint.parking.decks")
local Garage = require("games.linden.klint.kcpd.ramp")
local Ramps = require("games.linden.klint.expressway.ramps")
local Belt = require("games.linden.klint.expressway.belt")
local Clover = require("games.linden.klint.expressway.clover")
local Feeds = require("games.linden.klint.expressway.feeds")
local Route = {level=3,lower=4}
local abs,min = math.abs,math.min

function Route.spur(z)
    if z <= 12268 then return 2 end
    return min(9,2+(z-12268)/12,(12576-z)/8)
end

-- The lower layer serves both the harbour spur and the station basement.
function Route.deck(x,z,level)
    if z < 11604 or z > 12576 then return end
    if level==Route.lower or level==nil then
        local basement = Garage.height(x,z)
        if basement then return basement end
    end
    if z>=12168-Lane.loop and (level==Route.lower or abs(z-12168)>Lane.edge+Lane.width) and
        abs(x-24)<=Lane.edge+Lane.spur(z) then
        return Route.spur(z)
    end
    if z<=11688 then return Belt.height(x,z) or Ramps.height(x,z) end
    return Belt.height(x,z) or Feeds.height(x,z) or Clover.height(x,z)
end

function Route.layer(x,y,z)
    if z < 11604 then return 0 end
    local n = Parking.layer(x,y,z)
    if n then return n end
    if Garage.layer(x,y,z) then return Route.lower end
    local floor = (y or 0)<5.5 and Route.lower or Route.level
    local h = Route.deck(x,z,floor)
    if not h or abs((y or 0)-h)>=0.8 then return 0 end
    return z>12030 and z<12340 and abs(x-24)<102 and h<5.5 and Route.lower or Route.level
end

function Route.onDeck(x,y,z)
    return Route.layer(x,y,z) ~= 0
end

function Route.surface(world,car,x,z)
    if z >= 11604 then
        local deck = Parking.deck(x,z,car.y)
        if deck then return deck end
        local y = Route.deck(x,z,(car.y or 0)<5.5 and Route.lower or Route.level)
        if y and abs((car.y or 0)-y) < 1 then return y end
    end
    return world:height(x,z)
end

function Route.advance(player)
    local level = player.state.floor or 0
    if Garage.entry(player.x,player.z) then
        player.state.floor = Route.lower
        return
    end
    local height = Route.deck(player.x,player.z,level)
    if level==Route.level or level==Route.lower or (height and height<0.6) then
        player.state.floor = height and Route.layer(player.x,height,player.z) or 0
    end
end

function Route.attach(view,world)
    local top = setmetatable({terrain=false,grid=world.grid}, {__index=view})
    function view:blocked(x,z,radius,player)
        if z < 10000 then return world.blocked(self,x,z,radius,player) end
        local y = Route.deck(x,z,view.level)
        if not y then return world:blocked(x,z,radius,player) end
        local through = player and player.hidden
        if not through and world.vehicles and world.vehicles:blocked(x,z,radius,y) then return true end
        return world.blocked(top,x,z,radius,player)
    end
end

return Route
