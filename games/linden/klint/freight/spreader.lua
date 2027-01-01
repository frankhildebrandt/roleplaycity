local M = require("games.linden.scenery.materials")
local Quay = require("games.linden.scenery.coast.quay")
local iron, ochre, black = M.iron+0x353c3e, M.iron+0xd09139, 0x26282a
local lamp = 0x18ffe2b0

-- A telescopic frame hangs from its head block on four falls and may carry a box below its corner locks.
return function(k,top,y,load)
    k:box(0,y+0.95,0,1.5,0.5,2.7,iron)
    for a = -1,1,2 do
        for b = -1,1,2 do
            k:rod(a*1.7,top,b*2.7,a*0.6,y+1.1,b*1.2,0.068,black,k.detail == 0 and 6 or 4)
            if k.detail < 2 then k:rod(a*0.55,y+0.75,b*1.2,a*0.9,y,b*1.9,0.045,iron,4) end
        end
        k:box(a*0.62,y,0,0.3,0.42,5.7,ochre)
        k:box(0,y,a*2.9,2.44,0.36,0.32,ochre)
        if k.detail < 2 then
            k:box(0,y,a*0.9,1.2,0.3,0.3,iron)
            for b = -1,1,2 do k:box(a*1.2,y-0.16,b*2.96,0.34,0.5,0.34,iron) end
        end
        k:box(0,y-0.05,a*3.12,0.62,0.3,0.14,lamp)
    end
    if not load then return end
    local box = k:at(0,y-2.82,0,90)
    if k.detail > 1 then return box:box(0,1.3,0,6.1,2.6,2.44,load) end
    box.iron,box.cream = iron,0xada79a
    Quay.container(box,{color=load})
end
