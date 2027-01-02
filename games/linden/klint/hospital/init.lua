local Frame = require("games.linden.scenery.city.frame")
local Build = require("games.linden.klint.hospital.build")
local Site = require("games.linden.klint.hospital.site")
local Grounds = require("games.linden.klint.hospital.grounds")
local shell = require("games.linden.klint.hospital.shell")
local floor = require("games.linden.klint.hospital.floor")
local finish = require("games.linden.klint.hospital.finish")
local slabs = require("games.linden.klint.hospital.slabs")
local report = require("games.linden.klint.lamp")
local Hospital = {replace=Site.replace,ground=Site.ground,height=Site.height,advance=Site.advance}
local origin = {x=Site.x,y=0,z=Site.z,yaw=0}
local horizon = {x=0,z=0}
local floors,tiles = {},{}

-- Each section streams with the tile under its centre. No geometry is duplicated at seams.
local function tile(x,z)
    local key = math.floor(x/48+0.5)+65536*math.floor(z/48+0.5)
    if not tiles[key] then tiles[key] = {parts={},lights={},labels={}} end
    return tiles[key]
end

for n=0,Site.top do
    local b = Build.new(n)
    floors[n] = b
    if n==0 then Grounds.build(b) end
    shell(b)
    finish(b)
    floor(b)
    for _,p in ipairs(b.parts) do table.insert(tile(Site.x+p[1],Site.z+p[3]).parts,p) end
    for _,l in ipairs(b.lights) do table.insert(tile(l[1],l[3]).lights,l) end
    for _,s in ipairs(b.labels) do table.insert(tile(s[2],s[4]).labels,s) end
end

function Hospital.install(objects)
    for n=0,Site.top do floors[n]:install(objects) end
end

function Hospital.draw(g,cell,detail)
    if not Site.lot(cell.x,cell.z) then return end
    local k = Frame.new(g,detail==3 and horizon or cell,origin,detail)
    local first = g:vertexCount()
    for _,p in ipairs(tile(cell.x,cell.z).parts) do
        if detail<=p.detail then
            if p.draw then p.draw(k:at(p[1],p[2],p[3],p[4]),p[5])
            elseif p.rod then k:rod(unpack(p)) else k:box(unpack(p)) end
        end
    end
    if detail<3 then g:wallUV(first,k.x+24,Site.base(0),k.z+22.5,48,45) end
end

-- The runs of glass around every storey, for the lights of the house from afar.
function Hospital.glass()
    local house = {x=Site.x+24,z=Site.z+22.5,runs={}}
    for n=0,Site.top do for _,run in ipairs(floors[n].glass) do table.insert(house.runs,run) end end
    return house
end

-- Tell the renderer which lamps the floors hide from a crowded cell.
function Hospital.slabs(renderer,cell)
    if cell.x~=672 or cell.z~=11808 then return end
    for _,s in ipairs(slabs) do renderer:slab(unpack(s)) end
end

function Hospital.lights(renderer,cell,power)
    if power<=0 or not Site.lot(cell.x,cell.z) then return end
    for _,l in ipairs(tile(cell.x,cell.z).lights) do report(renderer,unpack(l)) end
end

function Hospital.label(fonts,cell)
    if not Site.lot(cell.x,cell.z) then return end
    for _,s in ipairs(tile(cell.x,cell.z).labels) do fonts.bold:sign(unpack(s)) end
end

return Hospital
