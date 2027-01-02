local aisles = require("games.linden.placements.baudi.markt.gaenge")
local bakery = require("games.linden.placements.baudi.markt.baeckerei")
local checkout = require("games.linden.placements.baudi.markt.kassen")
local seating = require("games.linden.placements.seating")
local floor = 0.012

-- The entrance is the group origin. Keep the centre line and both public cross aisles clear.
return function(objects, origin)
    local site = objects:group(origin)
    seating(objects, {"baudi_markt_stuhl", "shop_hocker"})
    aisles(site, floor)
    checkout(site, floor)
    site:place("baudi_markt_marktplan", {x = -4.48, z = -8.664, yaw = 29, lift = floor})
    return site, bakery(site, floor)
end
