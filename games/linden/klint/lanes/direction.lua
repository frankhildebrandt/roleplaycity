local M = require("games.linden.scenery.materials")
local Direction = {}
local iron,green,white = M.iron+0x434b4c,M.iron+0x174a41,0xe9e5d3

-- A small enamel blade fixed to the outer parapet at the choice of exit.
function Direction.draw(k,p)
    local board = k:at(p.signX,0,p.signZ,-135*p.side)
    board:post(0,0.42,0,0.082,2.95,iron,nil,10)
    board:bevel(0,2.96,0.09,3.98,0.96,0.12,green,0.045)
    if k.detail>1 then return end
    for s=-1,1,2 do
        board:box(0,2.96+s*0.41,0.157,3.84,0.032,0.015,white)
        board:box(1.91*s,2.96,0.157,0.032,0.82,0.015,white)
        board:box(0,2.96+s*0.26,-0.047,2.91,0.09,0.073,iron)
        board:rod(-1.48,3.18,0.162,-1.48+0.16*s,3.00,0.162,0.042,white,6)
    end
    board:box(-1.48,2.94,0.16,0.085,0.49,0.03,white)
end

function Direction.label(fonts,p)
    local yaw = math.rad(-135*p.side)
    local x,z = p.x+p.signX,p.z+p.signZ
    fonts.bold:sign(p.side==1 and "The Breakers" or "Ironhook",
        x+0.33*math.cos(yaw)+0.183*math.sin(yaw),2.96,
        z-0.33*math.sin(yaw)+0.183*math.cos(yaw),0.364,yaw,white,0.014)
end

return Direction
