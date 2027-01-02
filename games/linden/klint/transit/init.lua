local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local Plan = require("games.linden.klint.plan")
local report = require("games.linden.klint.lamp")
local Transit = {}
local site = {}
local horizon, bins, solids = {x=0,z=0}, {}, Buckets.new(48)

local function bucket(x,z,create)
    local key = math.floor((x+24)/48)+65536*math.floor((z+24)/48)
    if create and not bins[key] then bins[key] = {parts={},lights={},labels={},seats={}} end
    return bins[key]
end

function site.part(draw,x,z,degrees,...)
    local part = {x=x,y=0,z=z,yaw=math.rad(degrees),draw=draw,args={...}}
    table.insert(bucket(x,z,true).parts,part)
    return part
end

function site.solid(x,z,w,d,h,y,degrees)
    local box = {x=x,z=z,y=y or 0,w=w,d=d,h=h,volume=true}
    if degrees then
        local c,s = math.cos(math.rad(degrees)),math.sin(math.rad(degrees))
        box.cos,box.sin = c,s
        w,d = math.abs(c)*w+math.abs(s)*d,math.abs(c)*d+math.abs(s)*w
    end
    solids:add(box,x+24-w/2,z+24-d/2,x+24+w/2,z+24+d/2)
    return box
end

-- A post with a board that a car knocks over, together with the signs that name it as their owner.
function site.post(draw,x,z,degrees,w,h,mass)
    local part = site.part(draw,x,z,degrees)
    part.model = {w,w,h,board=true,draw=draw}
    local box = site.solid(x,z,w,w,h)
    box.brittle,box.item = mass,part
    return part
end

-- A lamp counts as a street lamp unless it hangs in a room.
function site.light(x,y,z,r,color,power,room)
    table.insert(bucket(x,z,true).lights,{x=x,y=y,z=z,r=r,color=color,power=power,open=not room})
end

function site.sign(text,x,y,z,degrees,size,ink,owner)
    local label = {text,x,y,z,size,math.rad(degrees),ink or 0xf2deb3,0.036,owner=owner}
    table.insert(bucket(x,z,true).labels,label)
end

function site.seat(x,z,degrees)
    table.insert(bucket(x,z,true).seats,{x=x,z=z,yaw=math.rad(degrees)})
end

require("games.linden.klint.transit.frontage")(site)
require("games.linden.klint.transit.billboards")(site)
require("games.linden.klint.transit.depot")(site)
require("games.linden.klint.transit.layover")(site)
require("games.linden.klint.transit.stops")(site)
require("games.linden.klint.transit.central")(site)
require("games.linden.klint.rental.returns")(site)
require("games.linden.klint.transit.fuel")(site)
require("games.linden.klint.gateway.bulkhead")(site)
require("games.linden.klint.gateway.forecourt")(site)
require("games.linden.errands.stand")(site)
require("games.linden.klint.wharf").install(site)
require("games.linden.klint.transit.ironhook")(site)

function Transit.lot(cell)
    local lot = Plan.transitLot(cell.x,cell.z)
    if lot=="station" then
        cell.name,cell.busStation = "Klint Central",true
        return true
    elseif lot=="depot" then
        cell.name,cell.busDepot = "Eastbank Depot",true
        return true
    end
end

function Transit.populate(cell)
    local b = bucket(cell.x,cell.z)
    cell.transit = b
    if b then
        for _,seat in ipairs(b.seats) do table.insert(cell.seats,seat) end
    end
    for _,box in ipairs(solids:at(cell.x,cell.z) or {}) do table.insert(cell.solids,box) end
end

function Transit.draw(g,cell,detail)
    if not cell.transit then return end
    for _,p in ipairs(cell.transit.parts) do
        if not p.fallen then p.draw(Frame.new(g,detail==3 and horizon or cell,p,detail),unpack(p.args)) end
    end
end

function Transit.lights(renderer,cell,power)
    if not cell.transit or power <= 0 then return end
    for _,p in ipairs(cell.transit.lights) do
        report(renderer,p.x,p.y,p.z,p.r,p.color,power*p.power,p.open,1.4)
    end
end

function Transit.label(fonts,cell)
    if not cell.transit then return end
    for _,p in ipairs(cell.transit.labels) do
        if not (p.owner and p.owner.fallen) then fonts.bold:sign(unpack(p)) end
    end
end

return Transit
