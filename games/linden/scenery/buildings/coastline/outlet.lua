local Materials = require("games.linden.scenery.materials")
local collar = Materials.iron + 0x686b61

-- The rain leaves the pipe 5 cm out. Behind a shop pier it has already dropped
-- by the time it clears the stone, so the opening becomes a low horizontal slot.
return function(k, pipe, throughPost)
    local x, z, s = unpack(pipe)
    local y, h = 0.17, 0.11
    local front = z + s*0.05
    if throughPost then
        y, h = 0.139, 0.054
        front = z + s*0.127
    end
    k:box(x, y, front-s*0.055, 0.1, h, 0.11, collar)
    k:panel(x, y, front+s*0.004, 0.078, h-0.02, 0x1d2829)
end
