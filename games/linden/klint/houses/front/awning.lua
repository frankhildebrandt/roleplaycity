local M = require("games.linden.scenery.materials")
local iron = M.iron+0x303636
local stripe = M.wear+0xb3aa95

-- Faded canvas over a shop that has closed. Rain has bleached single lengths more than others.
return function(k,x,y,z,w,color,seed)
    local depth,drop = 0.95+seed%4*0.08,0.62
    local n = k.detail>1 and 1 or math.max(2,math.floor(w/0.95))
    local striped = seed%3==0
    local function length(i)
        if n==1 then return color end
        if striped then return i%2==0 and stripe or color end
        return color+(seed*i)%3*0x050504
    end
    for i=1,n do
        local left = x-w/2+w*(i-1)/n
        local right,tint = left+w/n,length(i)
        k:tri(left,y,z,left,y-drop,z+depth,right,y-drop,z+depth,tint)
        k:tri(left,y,z,right,y-drop,z+depth,right,y,z,tint)
        if k.detail<2 then
            k:tri(left,y,z,right,y-drop,z+depth,left,y-drop,z+depth,tint)
            k:tri(left,y,z,right,y,z,right,y-drop,z+depth,tint)
            k:hem(y-drop,function() k:panel((left+right)/2,y-drop-0.11,z+depth,w/n,0.22,tint) end)
        end
    end
    if k.detail>1 then return end
    for s=-1,1,2 do
        local u = x+w*s/2
        k:tri(u,y-drop,z+depth/2+s*depth/2,u,y-drop,z+depth/2-s*depth/2,u,y,z,color)
        if k.detail==0 then k:tube(u-s*0.04,y-1.0,z-0.1,u-s*0.04,y-drop-0.01,z+depth-0.03,0.02,0.02,4,iron) end
    end
end
