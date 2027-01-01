local M = require("games.linden.scenery.materials")
local Basins = require("games.linden.klint.park.basins")
local Court = require("games.linden.klint.park.court")
local Fountain = require("games.linden.klint.park.fountain")
local Paths = require("games.linden.klint.park.paths")

-- Register the paths with the same triangles that are drawn, including the clipped curves and the gravel shortcuts.
-- Round places follow as fans.
return function(height)
    local ground,origin = {detail=0},Paths.origin
    function ground:tri(x,y,z,u,v,w,p,q,r,color)
        height:tri(origin.x+x,y,origin.z+z,origin.x+u,v,origin.z+w,origin.x+p,q,origin.z+r,color)
    end
    local function disc(z,plate)
        local r,y,step = plate.radius,plate.top,2*math.pi/plate.sides
        for i=1,plate.sides do
            local a,b = (i-1)*step,i*step
            ground:tri(0,y,z, r*math.sin(a),y,z+r*math.cos(a), r*math.sin(b),y,z+r*math.cos(b),plate.color)
        end
    end
    for cx=-72,72,48 do
        for cz=-168,168,48 do Paths.draw(ground,cx,cz) end
    end
    disc(-96,Basins.walk)
    for _,plate in ipairs(Fountain.plates) do disc(0,plate) end
    local court = {x=origin.x+28,z=origin.z+120}
    height.deck(court,Court.width,Court.depth,Court.top,M.asphalt)
    height.deck(court,15,28,Court.top+0.003,M.asphalt)
end
