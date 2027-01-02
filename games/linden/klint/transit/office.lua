local Stations = require("games.linden.island.stations")
local B = require("games.linden.scenery.stations.brand")
local M = require("games.linden.scenery.materials")
local Office = {}

-- Turn the annex's automatic yard door towards the pumps and close the former shop connection.
function Office.furnish(objects)
    local rooms = require("games.linden.placements.shop_rooms")
    for _,p in ipairs(Stations.klint) do
        if p.office then rooms(objects:group(p.office),nil,0) end
    end
end

local function facade(k)
    k:box(0,1.52,-0.1,10.8,3.04,0.2,M.brick+0x804d3d)
    k:box(0,3.02,5.46,4.76,0.36,1.54,B.ink)
    k:box(0,3.18,5.46,4.79,0.106,1.57,B.teal)
    if k.detail>1 then return end
    B.mark(k,0,3,6.24,0.314)
    for s=-1,1,2 do
        k:box(s*1.24,2.833,5.53,1.29,0.037,0.22,B.pearl)
        k:box(s*1.53,3.01,6.235,1.69,0.044,0.017,B.glow)
    end
end

function Office.install(site,p)
    site.part(facade,p.x,p.z,0)
    site.solid(p.x,p.z-0.1,10.8,0.2,3.04)
    site.solid(p.x,p.z+5.46,4.79,1.57,0.4,2.83)
    site.light(p.x,2.68,p.z+5.48,4.3,0xffddb5,0.95)
    for s=-1,1,2 do site.light(p.x+3.08*s,2.33,p.z+2.44,4.1,0xfff1d8,0.92,true) end
end

return Office
