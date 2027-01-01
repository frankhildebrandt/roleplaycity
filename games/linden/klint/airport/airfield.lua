local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local pavement = require("games.linden.klint.lanes.height").new()
local Airfield = {}
local site = {}
local horizon = {x=0,z=0}
local parts,solids,lights = Buckets.new(48),Buckets.new(48),Buckets.new(48)

function Airfield.contains(x,z)
    return x >= -370 and x <= 232 and z >= 13056 and z <= 13320
end

-- Only the isolated, account-free Ironhook preview can leave the terminal by map.
function Airfield.restrictsTravel(player)
    return not player.soloLab and Airfield.contains(player.x,player.z)
end

function site.part(draw,x,z,degrees,...)
    local p = {x=x,y=0,z=z,yaw=math.rad(degrees),draw=draw,args={...}}
    parts:add(p,x+24,z+24,x+24,z+24)
    return p
end

-- Read the ground sheets without the painted lines, lights or parked vehicles.
function pavement:triangle(x,y,z,u,v,w,a,b,c,color)
    if color-color%0x1000000 ~= M.chalk then self:tri(x,y,z,u,v,w,a,b,c,color) end
end

function site.pavement(draw,x,z,degrees,...)
    local p = site.part(draw,x,z,degrees,...)
    draw(Frame.new(pavement,horizon,p,3),...)
end

function Airfield.surface(x,z)
    local _,material = pavement:surface(x,z)
    if material then return material==M.asphalt and "asphalt" or "paving" end
end

-- Static footprints are shared across cell boundaries, including the corners of the fence.
function site.solid(x,z,w,d,h,y,degrees)
    local b = {x=x,z=z,w=w,d=d,h=h,y=y or 0,volume=true}
    if degrees then
        local yaw = math.rad(degrees)
        b.cos,b.sin = math.cos(yaw),math.sin(yaw)
        w,d = math.abs(b.cos)*w+math.abs(b.sin)*d,math.abs(b.cos)*d+math.abs(b.sin)*w
    end
    solids:add(b,x+24-w/2,z+24-d/2,x+24+w/2,z+24+d/2)
end

function site.light(x,y,z,r,color,power)
    lights:add({x=x,y=y,z=z,r=r,color=color,power=power},x+24,z+24,x+24,z+24)
end

require("games.linden.klint.airport.airfield.perimeter")(site)
require("games.linden.klint.airport.airfield.pavement")(site)
require("games.linden.klint.airport.airfield.buildings")(site)
require("games.linden.klint.airport.airfield.handling")(site)
require("games.linden.klint.airport.airfield.cargo")(site)

function Airfield.populate(cell)
    local x,z = cell.x,cell.z
    if x < -408 or x > 264 or z < 13032 or z > 13344 then return end
    cell.airfield = parts:at(x,z)
    cell.airfieldLights = lights:at(x,z)
    local list = solids:at(x,z)
    if list then
        for _, b in ipairs(list) do cell.solids[#cell.solids+1] = b end
    end
end

function Airfield.draw(g,cell,detail)
    if not cell.airfield then return end
    for _,p in ipairs(cell.airfield) do
        p.draw(Frame.new(g,detail==3 and horizon or cell,p,detail),unpack(p.args))
    end
end

function Airfield.lights(renderer,cell,power)
    if power <= 0 or not cell.airfieldLights then return end
    for _,p in ipairs(cell.airfieldLights) do
        renderer:light(p.x,p.y,p.z,p.r,p.color,power*p.power,true)
    end
end

return Airfield
