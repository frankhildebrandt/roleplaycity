local M = require("games.linden.scenery.materials")
local Garage = {}
local painted = {M.lacquer+0xd9d3c6,M.lacquer+0x2c3336}

-- The gate takes the colour its architect chose. Elsewhere two in three are painted, the others match the entrance.
function Garage.color(b)
    return b.palette.gate or painted[math.floor(b.seed/7)%3+1] or b.palette.wood
end

-- Chosen gates have four broad leaves, painted ones nine sections, timber ones a single field of boards. Narrow panes admit daylight.
function Garage.draw(k,b,x,wing)
    local p,front,color = b.palette,b.d/2,Garage.color(b)
    k:box(x,1.52,front-0.19,wing,3,0.38,p.stone)
    k:box(x,1.35,front+0.01,wing-0.34,2.53,0.046,p.metal)
    if color==p.wood then k:box(x,1.338,front+0.05,wing-0.45,2.422,0.045,color)
    elseif p.gate then for i=0,3 do k:box(x,0.42+i*0.612,front+0.05,wing-0.45,0.594,0.045,color) end
    else for i=0,8 do k:box(x,0.25+i*0.272,front+0.05,wing-0.45,0.246,0.045,color) end end
    if k.detail>0 then return end
    local n = math.max(3,math.floor((wing-0.9)/0.82))
    for i=1,n do k:box(x+(i-(n+1)/2)*(wing-0.7)/n,1.882,front+0.075,0.5,0.15,0.012,p.glass) end
end

return Garage
