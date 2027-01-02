local M = require("games.linden.scenery.materials")
local Lodge = {}
local teal,cream,iron = M.lacquer+0x2f6f70,0xf7dfae,M.iron+0x2b3334
local place,width = 0.22,9.4

-- The motel shows its name once, on a frame along the roof: a moon above two tide lines, then the lettering.
-- It faces the car park on the side of the walkways, so U and V run the other way round.
function Lodge.draw(k,b,top)
    local x,z,y = b.w*place,b.d/2-0.7,top+1.5
    local function box(u,h,v,...) k:box(-u,h,-v,...) end
    for i=-2,2 do
        box(x+i*2.2,top+0.7,z-0.12,0.07,1.4,0.07,iron)
        k:tube(-x-i*2.2,top+1.3,0.12-z,-x-i*2.2,top,1.1-z,0.025,0.025,5,iron)
    end
    box(x,y,z,width,1.34,0.12,teal)
    for s=-1,1,2 do box(x,y+s*0.69,z,width+0.12,0.05,0.2,cream) end
    if k.detail>1 then return end
    local at = x-width/2+0.85
    k:tube(-at,y+0.22,-z-0.04,-at,y+0.22,-z-0.1,0.24,0.24,14,cream)
    for i=0,1 do
        for j=-2,2 do box(at+j*0.2,y-0.2-i*0.18+(j%2)*0.05,z+0.075,0.21,0.06,0.03,cream) end
    end
end

-- The braces behind the name reach this far onto the roof.
function Lodge.footing(b)
    return {x=-b.w*place,z=1.3-b.d/2,w=width+0.4,d=2.6}
end

function Lodge.label(fonts,b,top)
    local x,z = b:point(-b.w*place-0.55,0.62-b.d/2)
    fonts.bold:sign(b.name,x,b.y+top+1.5,z,0.62,b.yaw+math.pi,cream,0.02)
end

return Lodge
