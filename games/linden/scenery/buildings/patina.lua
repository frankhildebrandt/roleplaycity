local shore = require("games.linden.island.shore")
local Materials = require("games.linden.scenery.materials")

-- A renovation applies to a whole house, independent of the tile and the level of detail.
return function(b, wall, roof)
    local freight = b.style == "warehouse"
    if b.seed % 5 >= (freight and 4 or 2) then return wall, roof end
    if wall >= Materials.brick and wall < Materials.roof and shore(b.x, b.z) < 210 then
        wall = Materials.salt + (wall - Materials.brick)
    else
        wall = Materials.exterior(wall)
    end
    if roof and roof >= Materials.roof and roof < Materials.planks then
        roof = Materials.exterior(roof)
    end
    return wall, roof
end
