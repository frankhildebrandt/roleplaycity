local aisles = require("games.linden.placements.baudi.markt.gaenge")
local bakery = require("games.linden.placements.baudi.markt.baeckerei")
local checkout = require("games.linden.placements.baudi.markt.kassen")
local floor = 0.012

-- Reuse any existing catalog definitions before the first seat is indexed.
local function seating(objects)
    for id, offset in pairs({baudi_markt_stuhl = 0.0725, shop_hocker = 0}) do
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or {{z = offset}}
    end
end

-- The entrance is the group origin. Keep the centre line and both public cross aisles clear.
return function(objects, origin)
    local site = objects:group(origin)
    seating(objects)
    aisles(site, floor)
    checkout(site, floor)
    site:place("baudi_markt_marktplan", {x = -4.48, z = -8.664, yaw = 29, lift = floor})
    return site, bakery(site, floor)
end
