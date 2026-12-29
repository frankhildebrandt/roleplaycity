local paving = require("games.linden.klint.transit.central.paving")
local approach = require("games.linden.klint.transit.central.approach")
local canopy = require("games.linden.klint.transit.central.canopy")
local fixtures = require("games.linden.klint.transit.central.fixtures")
local wings = require("games.linden.klint.transit.central.wings")

local routes = require("games.linden.klint.transit.routes")

local function route(line)
    return "0"..line.."  "..routes.lines[line].name:upper()
end

local function platform(site,x,bay,east)
    local west = east+3
    site.part(paving,x,12024,0,bay)
    site.part(canopy,x,12024,0)
    fixtures(site,x,bay,route(west),route(east))
    approach(site,x,bay)
    for z = 12012,12036,12 do
        for s = -1,1,2 do site.solid(x+1.68*s,z,0.66,0.66,5.16) end
    end
    for z = 12009,12039,10 do site.light(x,4.51,z,10.45,0xffe6bc,1.53) end
    site.bus(x+5.6,12024,0,east)
    if west ~= 5 then site.bus(x-5.6,12024,180,west) end
end

return function(site)
    wings(site)
    platform(site,248,1,3)
    platform(site,264,2,1)
    platform(site,280,3,2)
end
