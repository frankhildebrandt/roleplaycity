local M = require("games.linden.scenery.materials")
local Crate = require("games.linden.scenery.planter.crate")
local sill = require("games.linden.scenery.planter.sill")
local plan = require("games.linden.klint.sills").casa
local clay, maize, iron = 0xb64c30, 0xffcb45, M.iron+0x283335
local stain = 0x83341f

-- The clay narrows towards its foot: width, depth, chamfer and height below the earth.
local foot, neck = {1.72,0.55,0.05,-0.38}, {1.87,0.70,0.05,-0.06}

-- Struts carry the box from the wall behind it. Water ran over the lip at another place on every box.
local function fittings(k,index)
    for s=-1,1,2 do k:rod(s*0.62,-0.62,-0.48, s*0.62,-0.386,0.19, 0.022,iron,3) end
    local x, top, low = 0.21*(index*3%7-3), -0.08, -0.25-0.03*(index%3)
    local function front(y) return neck[2]/2 + (y-neck[4])*(neck[2]-foot[2])/2/(neck[4]-foot[4]) + 0.004 end
    k:tri(x-0.045,top,front(top), x-0.012,low,front(low), x+0.021,top,front(top), stain)
    k:tri(x+0.03,top,front(top), x+0.045,low*0.7,front(low*0.7), x+0.075,top,front(top), stain)
end

-- Draw one of the seven boxes under the windows of Casa del Sol. The earth lies at the origin of the frame.
return function(k,index)
    k:box(0,-0.042,0, 2,0.076,0.74,maize)
    if k.detail>1 then return k:box(0,-0.202,0, 1.86,0.36,0.69,clay) end
    if k.detail==0 then
        Crate.wall(k,foot,neck,clay)
        Crate.floor(k,foot,clay)
        fittings(k,index)
    else
        k:box(0,-0.202,0, 1.86,0.36,0.69,clay)
    end
    Crate.bed(k,1.84,0.58,0,M.soil+0x493024)
    sill(k:at(0,0,0.11),1.84,plan)
end
