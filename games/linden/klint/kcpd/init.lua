local Range = require("games.linden.klint.kcpd.range")
local Frame = require("games.linden.scenery.city.frame")
local Build = require("games.linden.klint.kcpd.build")
local Site = require("games.linden.klint.kcpd.site")
local Garage = require("games.linden.klint.kcpd.garage")
local Lift = require("games.linden.klint.kcpd.lift")
local Shell = require("games.linden.klint.kcpd.shell")
local KCPD = {lot=Site.lot}
local floors,tiles = {},{}
local horizon = {x=0,z=0}
local function tile(x,z)
    local key = math.floor((x+24)/48)+65536*math.floor((z+24)/48)
    if not tiles[key] then tiles[key]={parts={},labels={},lights={}} end
    return tiles[key]
end

local function add(list,value)
    list[#list+1]=value
end

for n=0,4 do
    local b = Build.new(n)
    floors[n] = b
    Lift.build(b)
    if n==0 then require("games.linden.klint.kcpd.lobby")(b)
    elseif n<=2 then require("games.linden.klint.kcpd.offices")(b,n)
    elseif n==4 then
        Garage.fit(function(x,y,z,w,h,d) b:solid(x,y-b.y,z,w,h,d) end)
        Range.build(b)
    end
    if n<4 then Shell.build(b,n) end
    for _,p in ipairs(b.parts) do add(tile(Site.x+p[1],Site.z+p[3]).parts,p) end
    for _,l in ipairs(b.lights) do add(tile(l[1],l[3]).lights,l) end
    for _,s in ipairs(b.labels) do add(tile(s[2],s[4]).labels,s) end
end

function KCPD.install(objects)
    objects.kcpdDoors = {}
    for n=0,4 do floors[n]:install(objects) end
end

function KCPD.draw(g,cell,detail)
    if not Site.lot(cell.x,cell.z) then return end
    local k = Frame.new(g,detail==3 and horizon or cell,Site,detail)
    if cell.x==624 and cell.z==12000 then
        Shell.draw(k)
        Garage.draw(k)
        if detail<=1 then Range.draw(k:at(0,Site.heights[4],0)) end
    end
    if detail>1 then return end
    for _,part in ipairs(tile(cell.x,cell.z).parts) do
        if part.post then k:post(unpack(part)) else k:box(unpack(part)) end
    end
end

function KCPD.label(fonts,cell)
    if not Site.lot(cell.x,cell.z) then return end
    for _,s in ipairs(tile(cell.x,cell.z).labels) do fonts.bold:sign(unpack(s)) end
end

function KCPD.lights(renderer,cell)
    if not Site.lot(cell.x,cell.z) then return end
    if cell.x==624 and cell.z==12000 then Garage.lights(renderer) end
    for _,l in ipairs(tile(cell.x,cell.z).lights) do renderer:light(unpack(l)) end
end

return KCPD
