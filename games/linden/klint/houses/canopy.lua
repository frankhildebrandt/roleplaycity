local M = require("games.linden.scenery.materials")
local iron, canvas = M.iron+0x303636, M.wear
local colors = {0x314843,0x6f3026,0x363e4b,0x9b6b32,0x4e3439,0x414843}

-- A stitched canvas awning with a loose valance and tubular stays.
return function(k,x,y,z,w,seed)
    local color = canvas+colors[seed%#colors+1]
    local depth = 1.09
    local n = seed%3==0 and 1 or 2*math.floor(w/0.8)+1
    for i=1,n do
        local left = x-w/2+w*(i-1)/n
        local right = left+w/n
        local tint = i%2==0 and canvas+0xc2b99f or color
        k:tri(left,y,z,left,y-0.53,z+depth,right,y-0.53,z+depth,tint)
        k:tri(left,y,z,right,y-0.53,z+depth,right,y,z,tint)
        k:hem(y-0.53, function() k:panel((left+right)/2,y-0.64,z+depth,w/n,0.225,tint) end)
    end
    for s=-1,1,2 do
        local u = x+w*s/2
        k:tri(u,y-0.53,z+depth/2+s*depth/2,u,y-0.53,z+depth/2-s*depth/2,u,y,z,color)
        k:tube(u,y-1.09,z,u,y-0.54,z+depth,0.036,0.036,4,iron)
    end
    k:box(x,y-0.54,z+depth-0.048,w-0.02,0.064,0.067,iron)
end
