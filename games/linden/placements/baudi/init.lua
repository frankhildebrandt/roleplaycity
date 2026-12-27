local hall = require("games.linden.placements.baudi.haus")
local market = require("games.linden.placements.baudi.markt")
local yard = require("games.linden.placements.baudi.hof")

-- Reserve the first light slots for the bakery counter and the nearest outdoor lamps.
return function(objects, origin)
    local _, indoors = hall(objects, origin)
    local _, bakery = market(objects, origin)
    local _, outdoors = yard(objects, origin)
    return function(renderer, cell, player)
        bakery(renderer, cell, player)
        outdoors(renderer, cell, player)
        indoors(renderer, cell, player)
    end
end
