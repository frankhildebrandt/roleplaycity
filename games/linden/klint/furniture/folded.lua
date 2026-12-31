local Fabric = require("games.linden.klint.furniture.fabric")
local wool = require("games.linden.scenery.materials").wool

-- Follow the pile from the hem at the back over the top to the double fold in front, as shares of depth and height.
local section = {
    {-0.95,0}, {-1,0.45}, {-0.94,0.95}, {0.93,1}, {1,0.77}, {0.955,0.5,0.62}, {0.995,0.25}, {0.94,0,0.75},
}

-- One folded garment. The underside stays open because it always lies on the shelf or on the next garment.
return function(k,color,w,h,d)
    local cloth,rows,left,right = Fabric.new(k,color,wool),{},{},{}
    for j,p in ipairs(section) do
        local z,y,shade = p[1]*d/2,p[2]*h,p[3]
        local inner,edge = w/2-0.024,0.86*y
        rows[j] = {{-w/2,edge,z*0.95,shade},{-inner,y,z,shade},{inner,y,z,shade},{w/2,edge,z*0.95,shade}}
        left[j],right[j] = rows[j][1],rows[j][4]
    end
    cloth:sheet(rows)
    cloth:cap({-w/2-0.005,h*0.4,0,0.9},left,true)
    cloth:cap({w/2+0.005,h*0.4,0,0.9},right)
    cloth:finish()
end
