local M = require("games.linden.scenery.materials")
local steel, band, lamp = M.iron+0x6d7471, M.iron+0xb98a2c, 0x18ffe2b0
local Mast = {height=13}

-- The mast stands at the edge of a yard. SIDE is the direction of its lamps along X.
function Mast.draw(k,x,z,side)
    local h = Mast.height
    k:box(x,0.35,z,0.9,0.7,0.9,M.concrete+0x6b665c)
    k:post(x,0.7,z,0.17,h-0.7,steel,0.1,k.detail < 2 and 10 or 5)
    k:box(x+side*0.25,h,z,0.14,0.14,2.9,steel)
    for i = -1,1 do
        k:box(x+side*0.5,h-0.1,z+i*1.15,0.3,0.52,0.66,steel)
        k:box(x+side*0.64,h-0.2,z+i*1.15,0.1,0.4,0.56,lamp)
    end
    if k.detail > 1 then return end
    for i = 0,1 do k:post(x,1.1+i*0.5,z,0.185,0.24,band,0.183,10) end
    k:box(x+side*0.2,1.6,z,0.2,0.5,0.36,steel)
end

function Mast.populate(cell,x,z)
    cell.solids[#cell.solids+1] = {x=x,z=z,w=0.9,d=0.9,h=0.7}
    cell.solids[#cell.solids+1] = {x=x,z=z,w=0.34,d=0.34,h=Mast.height}
end

function Mast.light(renderer,x,z,side,power)
    renderer:light(x+side*3.4,Mast.height-3.5,z,25,0xffdcae,power*1.7,true)
end

return Mast
