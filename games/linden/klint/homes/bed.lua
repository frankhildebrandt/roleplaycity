local Kinds = require("games.linden.klint.homes.kinds")
local Plan = require("games.linden.klint.homes.plan")
local Stock = require("games.linden.klint.homes.stock")
local grid = 2

-- Lower the ground mesh below the floors of a house. A cellar also takes the next vertex beyond its walls,
-- and the facade covers the slope outside with a paved strip.
return function(x,z)
    if z<10000 then return end
    for _,b in ipairs(Stock.near(x,z)) do
        local u,v = b:locate(x,z)
        local cellar = b.storeys[b.top].below
        local rim = cellar and grid or 0
        if math.abs(u)<=b.w/2+rim and math.abs(v)<=b.d/2+rim then
            if cellar then return b.y+b.heights[b.top]-0.4 end
            local space = Plan.at(b.plans[0],u,v)
            if space and not Kinds[space.kind].outdoor and space.kind~="void" then return b.y-0.3 end
        end
    end
end
