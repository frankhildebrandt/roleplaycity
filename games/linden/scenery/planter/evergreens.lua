local shrub = require("games.linden.scenery.planter.shrub")
local sin = math.sin

-- Set a line of evergreen mounds into a box whose earth lies at the origin of the frame. They end inside its width.
-- The place itself varies their height and their leaves.
return function(k, width, count, radius, height, colors, sides, leaves)
    local phase = 40 + 3.7*k.x + 2.3*k.y + 5.1*k.z
    for i = 1, count do
        local p = phase + i*2.3
        local at = k:at((width - 2.2*radius) * ((i-1)/(count-1) - 0.5), 0, 0.03*sin(p))
        shrub(k.g, at.x,at.y,at.z, radius,height*(1 + 0.14*sin(p*1.7)), p, colors, sides, leaves)
    end
end
