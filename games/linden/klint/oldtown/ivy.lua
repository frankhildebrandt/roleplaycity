local M = require("games.linden.scenery.materials")
local leaves = M.palette(M.leaves,{0x3d5630,0x4c6538,0x5b7340,0x35492c})

-- Creeper climbs one corner of the front and thins out towards its tips. Two layers of leaves keep the edge ragged.
return function(k,b)
    local seed = b.seed
    local side = seed%2==0 and 1 or -1
    local z,half = b.d/2,b.w/2
    local top = math.min(b.h-0.9,6.4+seed%5*1.1)
    local rows = k.detail>1 and 4 or 8
    local layers = k.detail>1 and 1 or 2
    for layer=1,layers do
        local out = z+0.1+layer*0.07
        local u,v = half-0.05,0.3
        for i=1,rows do
            local t = i/rows
            local reach = 0.5+(1-t)*1.3+(seed+i*i*layer*7)%9*0.14
            local a,y = half-reach,0.3+(top-0.3)*t
            local color = leaves[(seed+i+layer)%#leaves+1]
            local function tri(x1,y1,x2,y2,x3,y3)
                if side<0 then x1,x2,x3,y2,y3 = -x1,-x3,-x2,y3,y2 end
                k:tri(x1,y1,out,x2,y2,out,x3,y3,out,color)
            end
            tri(u,v,half-0.05,v,half-0.05,y)
            tri(u,v,half-0.05,y,a,y)
            u,v = a,y
        end
    end
end
