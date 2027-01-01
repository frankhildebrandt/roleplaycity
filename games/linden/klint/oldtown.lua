local Fine = require("games.linden.klint.fine")
local Projects = require("games.linden.klint.projects")
local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local Kit = require("games.linden.scenery.buildings.kit")
local Shops = require("games.linden.klint.oldtown.shops")
local Stoop = require("games.linden.klint.oldtown.stoop")
local draw = require("games.linden.klint.oldtown.front")
local Old = {houses = require("games.linden.klint.oldtown.rows")()}
local horizon = {x=0,z=0}
local bins = Buckets.new(48)

-- The owner draws the entire building. Adjoining tiles also own its rotated collision box.
for _, b in ipairs(Old.houses) do
    bins:add(b, b.x+24-b.rx, b.z+24-b.rz, b.x+24+b.rx, b.z+24+b.rz)
end

function Old.populate(cell)
    local list = bins:at(cell.x+24,cell.z+24)
    if not list then return end
    for _, b in ipairs(list) do
        if not Projects.claim(b) and not b.interior and not b.residents then cell.solids[#cell.solids+1] = b end
        local x,z = b.x-cell.x,b.z-cell.z
        if x >= -24 and x < 24 and z >= -24 and z < 24 then
            cell.oldtown = cell.oldtown or {}
            cell.oldtown[#cell.oldtown+1] = b
        end
    end
end

function Old.draw(g,cell,detail)
    if not cell.oldtown then return end
    for _, house in ipairs(cell.oldtown) do
        if not house.rebuilt then
            local b = Fine(cell,house)
            local k = Frame.new(g,detail == 3 and horizon or cell,b,detail)
            k.b, k.panel = b, Kit.panel
            local first = g:vertexCount()
            draw(k,b)
            if b.plaque and detail<2 then Stoop.draw(k,b) end
            if detail < 2 then g:wallUV(first,k.x,k.y,k.z,b.w,b.d) end
        end
    end
end

function Old.label(fonts,cell)
    if not cell.oldtown then return end
    for _, b in ipairs(cell.oldtown) do
        if not b.rebuilt and b.plaque then Stoop.label(fonts,b) end
        if not b.rebuilt and b.shop then Shops.label(fonts,b) end
    end
end

return Old
