local hall = require("games.linden.placements.baudi.haus")
local market = require("games.linden.placements.baudi.markt")
local yard = require("games.linden.placements.baudi.hof")

return function(objects, origin)
    local _, indoors = hall(objects, origin)
    local _, bakery = market(objects, origin)
    local _, outdoors = yard(objects, origin)
    return function(renderer)
        bakery(renderer)
        outdoors(renderer)
        indoors(renderer)
    end
end
