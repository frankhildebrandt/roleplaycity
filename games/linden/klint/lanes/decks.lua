local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.plan")
local half = require("games.linden.klint.lanes.profile").road

-- Static surfaces that also support feet and wheels outside the streamed street tiles.
return function(height)
    local function slab(x,z,w,d,y,color)
        height.deck({x=x,z=z},w,d,y,color)
    end
    local reach = 192-2*half
    for _,b in ipairs(Plan.bridges) do
        height.deck(b,reach,2*half,0.03,M.road)
        height.deck(b,160,2*half,0.034,M.road)
        for side=-1,1,2 do height.deck({x=b.x,z=b.z+(half+1)*side},reach,2,0.11,M.flags) end
    end
    for _,station in ipairs(require("games.linden.klint.rental.stations")) do
        local a = station.apron
        slab(a.x,a.z,a.w,a.d,a.y)
    end
    for _,x in ipairs({248,264,280}) do
        for s=-1,1,2 do
            slab(x+6*s,12024,4,96-2*half,0.033)
            slab(x,12024+28.5*s,8,19,0.095)
        end
        slab(x,12024,8,38,0.11)
    end
    for s=-1,1,2 do slab(264+31*s,12024,14,76,0.095) end
    slab(1032,12120,76,76,0.034,M.asphalt)
    slab(1032,12080.75,12,2.5,0.032,M.asphalt)
    slab(1007,12120,23,48,0.045)
    slab(-131.6,12706.4,6.4,1.9,0.07)
    slab(177,13043,30,16,0.021)
    slab(1006,12149,16,10,0.034)
    slab(84,13080,72,48,0.026)
    slab(84,13050.76,72,10.6,0.043)
    for _,hotel in ipairs(require("games.linden.klint.hotels.sites")) do
        for _,rug in ipairs(hotel.rugs) do slab(hotel.x+rug.x,hotel.z+rug.z,rug.w,rug.d,rug.top) end
    end
    require("games.linden.klint.park.ground")(height)
    require("games.linden.klint.homes.aprons").install(height,require("games.linden.klint.homes.stock").all())
    for _,shop in ipairs(require("games.linden.klint.airport.concessions")) do
        local x,z = shop.point(0,-2.46)
        slab(x,z+13056,4.92,shop.w,0.0445)
    end
end
