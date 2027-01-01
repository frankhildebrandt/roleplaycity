local Site = require("games.linden.klint.beach.site")
local Bar = require("games.linden.klint.beach.bar")
local Cabin = require("games.linden.klint.beach.cabin")
local Shower = require("games.linden.klint.beach.shower")
local Parasol = require("games.linden.scenery.coast.beach").parasol
local Coast = require("games.linden.scenery.coast.frame")
local Frame = require("games.linden.scenery.city.frame")
local terrain = require("games.linden.klint.grounds")
local Props = {solids={},lights={}}
local list = {}
local cloth,mast = 0xd9c49c,{{0,0,0.13,0.13,3.28,-0.22}}

-- Parts are {x, z, width, depth, height, bottom} in the frame of their prop.
local function solid(site,part)
    local x,z,w,d,h,y = unpack(part)
    local c,s = math.cos(site.yaw),math.sin(site.yaw)
    Props.solids[#Props.solids+1] = {x=site.x+x*c+z*s,y=site.y+y,z=site.z+z*c-x*s,w=w,d=d,h=h,cos=c,sin=s,volume=true}
end

local function add(site,draw,parts,frame)
    list[#list+1] = {site=site,draw=draw,frame=frame or Frame}
    for _,part in ipairs(parts) do solid(site,part) end
end

local function light(site,x,y,z,radius,power)
    local c,s = math.cos(site.yaw),math.sin(site.yaw)
    Props.lights[#Props.lights+1] = {x=site.x+x*c+z*s,y=site.y+y,z=site.z+z*c-x*s,radius=radius,power=power}
end

for _,p in ipairs(Site.pairs) do
    local x,z = p.x,p.z+Site.mast
    add({x=x,y=terrain.sample(x,z),z=z,yaw=0,color=cloth},Parasol,mast,Coast)
end
for _,site in ipairs(Site.cabins) do
    add(site,Cabin.draw,Cabin.parts)
    light(site,0,Cabin.lamp,-0.1,3.2,0.55)
end
local shower = Site.shower
shower.y = terrain.sample(shower.x,shower.z)
add(shower,Shower.draw,Shower.parts)
add(Site.bar,Bar.draw,Bar.parts)
light(Site.bar,0,2.2,0.72,6.5,1.1)

for _,p in ipairs(Site.lamps) do
    light({x=p.x,y=terrain.sample(p.x,p.z),z=p.z,yaw=0},0,0.84,0,5.4,0.75)
end

-- Guests step onto the shower tray.
function Props.ground(x,z)
    local tray = Shower.tray
    if math.abs(x-shower.x)<tray.w/2 and math.abs(z-shower.z)<tray.d/2 then return shower.y+tray.y end
end

function Props.draw(g,base,detail,inside)
    for _,p in ipairs(list) do
        if inside(p.site.x,p.site.z) then p.draw(p.frame.new(g,base,p.site,detail),p.site) end
    end
end

return Props
