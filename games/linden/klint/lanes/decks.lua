local Plan = require("games.linden.klint.plan")
local Surface = require("games.linden.klint.lanes.surface")

-- Static surfaces that also support feet and wheels outside the streamed street tiles.
return function(height)
    local function slab(x,z,w,d,y)
        height.deck({x=x,z=z},w,d,y)
    end
    for _,b in ipairs(Plan.bridges) do
        height.deck(b,180,12,0.03)
        height.deck(b,160,12,0.034)
        for side=-1,1,2 do slab(b.x,b.z+7*side,180,2,0.11) end
    end
    for _,span in ipairs(require("games.linden.klint.transit.access")) do
        local x,z,u,v = unpack(span)
        local length = math.sqrt((u-x)^2+(v-z)^2)
        local p = {x=(x+u)/2,z=(z+v)/2,c=(u-x)/length,s=(z-v)/length}
        height.deck(p,length,10,Surface.base)
        height.deck(p,length,7,Surface.road)
        height.corner(x,z)
    end
    for _,station in ipairs(require("games.linden.klint.rental.stations")) do
        local a = station.apron
        slab(a.x,a.z,a.w,a.d,a.y)
    end
    for _,x in ipairs({248,264,280}) do
        for s=-1,1,2 do
            slab(x+6*s,12024,4,84,0.033)
            slab(x,12024+28.5*s,8,19,0.095)
        end
        slab(x,12024,8,38,0.11)
    end
    slab(177,13043,30,16,0.021)
    slab(1006,12149,16,10,0.034)
    slab(84,13080,72,48,0.026)
    slab(84,13050.76,72,10.6,0.043)
    for _,shop in ipairs(require("games.linden.klint.airport.concessions")) do
        local x,z = shop.point(0,-2.46)
        slab(x,z+13056,4.92,shop.w,0.0445)
    end
end
