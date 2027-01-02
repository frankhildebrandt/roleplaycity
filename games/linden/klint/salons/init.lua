local Fine = require("games.linden.klint.fine")
local Frame = require("games.linden.scenery.city.frame")
local Plan = require("games.linden.klint.salons.plan")
local sites = require("games.linden.klint.salons.sites")
local Sides = require("games.linden.klint.community.sides")
local Cellar = require("games.linden.klint.salons.cellar")
local Stairs = require("games.linden.klint.salons.stairs")
local Shell = require("games.linden.klint.salons.shell")
local rooms = require("games.linden.klint.salons.rooms")
local details = require("games.linden.klint.salons.details")
local furnish = require("games.linden.klint.salons.furnishings")
local frontage = require("games.linden.klint.salons.frontage")
local report = require("games.linden.klint.lamp")
local Drypoint = require("games.linden.klint.salons.drypoint")
local Flash = require("games.linden.klint.salons.flash")
local Salons = {height=Cellar.height,bed=Cellar.bed,sites=sites}
local horizon,plans = {x=0,z=0},{}

for index,s in ipairs(sites) do
    local b = Plan.new(s,index)
    rooms(b)
    details(b)
    plans[s.address] = b
end

function Salons.replace(house)
    local b = plans[house.address]
    return b and house.x==b.site.origin.x and house.z+house.d/2==b.site.origin.z
end

function Salons.populate(cell)
    for _,house in ipairs(cell.houses) do
        if Salons.replace(house) then
            cell.salon = plans[house.address]
            cell.salonHouse = house
            local site = cell.salon.site
            local reach = (12+site.offset)/2
            cell.venues = cell.venues or {}
            cell.venues[#cell.venues+1] = {target=site,x=house.x,z=site.origin.z-reach,rx=7,rz=reach}
            Shell.fit(cell,house)
            return
        end
    end
end

function Salons.install(objects)
    local first = #objects.all+1
    for _,s in ipairs(sites) do
        plans[s.address]:install(objects)
        furnish(objects,s)
    end
    for i=first,#objects.all do objects.all[i].fixed = true end
end

-- The pier behind the chairs carries the flash sheets of the two street studios.
local function studio(k,s)
    if s.floor>0 then Drypoint.draw(k)
    elseif s.number then Flash.wall(k:at(0,1.05,-8.42),4,4,s.number) end
end

function Salons.draw(g,cell,detail)
    local b = cell.salon
    if not b then return end
    Shell.draw(g,cell,Fine(cell,cell.salonHouse),b.site,detail)
    local k = Frame.new(g,detail==3 and horizon or cell,b.site.origin,detail)
    frontage(k,b.site)
    if detail>1 then return end
    for _,part in ipairs(b.parts) do k[part.kind or "box"](k,unpack(part)) end
    if b.site.floor>0 then Stairs.draw(k) end
    if detail==0 then studio(k,b.site) end
end

function Salons.label(fonts,cell)
    if not cell.salon then return end
    local s = cell.salon.site
    fonts[s.font]:sign(s.name,s.origin.x,3.43,s.origin.z+0.28,0.65,0,s.ink,0.053)
end

function Salons.lights(renderer,cell,power)
    if not cell.salon then return end
    for _,light in ipairs(cell.salon.lights) do report(renderer,unpack(light)) end
    if power>0 then Sides.lights(renderer,cell,cell.salonHouse,power) end
end

local function inside(x,z)
    if z<11761 or z>12253 then return end
    for _,s in ipairs(sites) do
        local depth = s.origin.z-z
        if depth>=0 and depth<=12+s.offset and math.abs(x-s.origin.x)<=7 then return s end
    end
end

function Salons.ground(x,z)
    if inside(x,z) then return Cellar.top end
end

function Salons.advance(player,previousZ)
    local s = inside(player.x,player.z)
    if not s then return end
    if s.floor>0 then Cellar.advance(player,previousZ) end
    return true
end

function Salons.location(player)
    local s = inside(player.x,player.z)
    if not s then return end
    if s.floorName and player.state and player.state.floor==s.floor then
        return s.name.." · "..s.floorName
    end
    return s.name
end

return Salons
