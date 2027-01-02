local Range = require("games.linden.klint.kcpd.range")
local Frame = require("games.linden.scenery.city.frame")
local Build = require("games.linden.klint.kcpd.build")
local Site = require("games.linden.klint.kcpd.site")
local Garage = require("games.linden.klint.kcpd.garage")
local Lift = require("games.linden.klint.kcpd.lift")
local Shell = require("games.linden.klint.kcpd.shell")
local slabs = require("games.linden.klint.kcpd.slabs")
local report = require("games.linden.klint.lamp")
local KCPD = {lot=Site.lot}
local floors,tiles = {},{}
local Stairs = require("games.linden.klint.kcpd.stairs")
local horizon = {x=0,z=0}
local function tile(x,z)
    local key = math.floor((x+24)/48)+65536*math.floor((z+24)/48)
    if not tiles[key] then tiles[key]={parts={},labels={},lights={},lamps={}} end
    return tiles[key]
end

local function add(list,value)
    list[#list+1]=value
end

for _,n in ipairs(Site.order) do
    local b = Build.new(n)
    floors[n] = b
    Lift.build(b)
    Stairs.build(b)
    if n==0 then require("games.linden.klint.kcpd.lobby")(b)
    elseif n==1 or n==2 or n==5 or n==6 then require("games.linden.klint.kcpd.offices")(b,n)
    elseif n==4 then
        Garage.fit(function(x,y,z,w,h,d) b:solid(x,y-b.y,z,w,h,d) end)
        Range.build(b)
    end
    if n~=4 then Shell.build(b,n) end
    for _,p in ipairs(b.parts) do add(tile(Site.x+p[1],Site.z+p[3]).parts,p) end
    for _,l in ipairs(b.lights) do add(tile(l[1],l[3]).lights,l) end
    for _,l in ipairs(b.lamps) do add(tile(l[1],l[3]).lamps,l) end
    for _,s in ipairs(b.labels) do add(tile(s[2],s[4]).labels,s) end
end

function KCPD.install(objects)
    objects.klintDoors = {}
    objects.kcpdRooms = floors[0].rooms
    objects.worldMirrors = floors[0].mirrors
    for _,n in ipairs(Site.order) do
        if n>=5 then
            local layer = {floor=n, seats=require("engine.world.buckets").new(objects.size)}
            function layer.height() return Site.heights[n] end
            objects.floorLayers[n] = setmetatable(layer,{__index=objects})
        end
        floors[n]:install(objects)
    end
end

function KCPD.draw(g,cell,detail)
    if not Site.lot(cell.x,cell.z) then return end
    require("games.linden.klint.kcpd.memorial").draw(g,cell,detail)
    local k = Frame.new(g,detail==3 and horizon or cell,Site,detail)
    if cell.x==624 and cell.z==12000 then
        Shell.draw(k)
        Garage.draw(k)
        if detail<=1 then
            Range.draw(k:at(0,Site.heights[4],0))
            Stairs.draw(k)
            require("games.linden.klint.kcpd.weights")(k:at(0,Site.heights[1],0))
        end
    end
    if detail>1 then return end
    for _,part in ipairs(tile(cell.x,cell.z).parts) do
        if part.draw then part.draw(k:at(unpack(part,1,4)),part[5])
        else k[part.kind or "box"](k,unpack(part)) end
    end
end

function KCPD.label(fonts,cell,open)
    if not Site.lot(cell.x,cell.z) then return end
    if open then require("games.linden.klint.kcpd.lobby.loudspeaker").label(fonts,cell,open) end
    for _,s in ipairs(tile(cell.x,cell.z).labels) do fonts.bold:sign(unpack(s)) end
end

-- The glass around every storey, for the lights of the house from afar.
function KCPD.glass()
    return {x=Site.x,z=Site.z+25,runs=Shell.glass()}
end

-- Tell the renderer which lamps the floors hide from a crowded cell.
function KCPD.slabs(renderer,cell)
    if cell.x~=624 or cell.z~=12000 then return end
    for _,s in ipairs(slabs) do renderer:slab(unpack(s)) end
end

function KCPD.lights(renderer,cell,power)
    if not Site.lot(cell.x,cell.z) then return end
    if cell.x==624 and cell.z==12000 then Garage.lights(renderer) end
    local here = tile(cell.x,cell.z)
    for _,l in ipairs(here.lights) do report(renderer,unpack(l)) end
    if power<=0 then return end
    for _,l in ipairs(here.lamps) do renderer:light(l[1],l[2],l[3],l[4],l[5],l[6]*power,true) end
end

return KCPD
