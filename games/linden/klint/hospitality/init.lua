local Fine = require("games.linden.klint.fine")
local Frame = require("games.linden.scenery.city.frame")
local Stoop = require("games.linden.klint.oldtown.stoop")
local Sites = require("games.linden.klint.hospitality.sites")
local Structure = require("games.linden.klint.hospitality.structure")
local Interior = require("games.linden.klint.hospitality.interior")
local Front = require("games.linden.klint.hospitality.front")
local block = require("games.linden.klint.hospitality.block")
local furnish = require("games.linden.klint.hospitality.furnish")
local seating = require("games.linden.placements.seating")
local Hospitality = {sites=Sites}
local horizon = {x=0,z=0}

function Hospitality.replace(b)
    local p = Sites.match(b)
    if not p then return end
    b.hospitality = p
    if not p.house then
        p.house = b
        p.walls = Structure.walls(p,b)
        local x,z = Sites.point(p,0,-8.35)
        p.venue = {target=p,x=x,z=z,rx=math.abs(p.c)*7+math.abs(p.s)*8.35,
                  rz=math.abs(p.s)*7+math.abs(p.c)*8.35}
    end
    return true
end

-- Rotated old-town lots can straddle two tiles. Draw once and share the same walls.
function Hospitality.populate(cell)
    for _,p in ipairs(Sites) do
        local b = p.house
        if b and math.abs(b.x-cell.x)<24+(b.rx or b.w/2) and math.abs(b.z-cell.z)<24+(b.rz or b.d/2) then
            if math.abs(b.x-cell.x)<24 and math.abs(b.z-cell.z)<24 then
                cell.hospitality = p
            end
            cell.venues = cell.venues or {}
            cell.venues[#cell.venues+1] = p.venue
            for _,box in ipairs(p.walls) do cell.solids[#cell.solids+1] = box end
        end
    end
end

function Hospitality.install(objects)
    seating(objects, {"kneipe_barhocker", "kneipe_polsterbank"})
    for _,p in ipairs(Sites) do
        Structure.entrance(objects,p)
        furnish(objects,p)
    end
end

function Hospitality.draw(g,cell,detail)
    local p = cell.hospitality
    if not p then return end
    local k = Frame.new(g,detail==3 and horizon or cell,p,detail)
    local first = g:vertexCount()
    block(k,Fine(cell,p.house),p)
    if detail>2 then return end
    Front.draw(k,p)
    if detail==2 then Front.backdrop(k) else Interior.draw(k,p) end
    local b = p.house
    g:wallUV(first,b.x-cell.x,b.y,b.z-cell.z,b.w,b.d)
end

function Hospitality.lights(renderer,cell,power)
    if cell.hospitality then Interior.lights(renderer,cell.hospitality,power) end
end

function Hospitality.label(fonts,cell)
    local p = cell.hospitality
    if not p then return end
    Front.label(fonts,p)
    if p.house.plaque then Stoop.label(fonts,p.house) end
end

return Hospitality
