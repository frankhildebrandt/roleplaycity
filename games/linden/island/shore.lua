local Atlas = require("games.linden.island.atlas")
local inlet = require("games.linden.places.marsh.inlet")
local outline = require("games.linden.island.outline")
local distance = outline({Atlas.coast, unpack(Atlas.lakes)})

return function(x, z)
    if z > 10000 then return Atlas.klint.shore(x, z) end
    if x < Atlas.bounds.left or x > Atlas.bounds.right then return -220 end
    return inlet(x, z, distance(x, z))
end
