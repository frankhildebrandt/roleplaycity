local M = require("games.linden.scenery.materials")
local tau = 2*math.pi

-- A heavier fold near the hem follows a narrower pleat at the rail. The hems never dip below the support.
return function(k,x,y,z,w,h,depth,folds,tint)
    local steps = k.detail==0 and 8 or 4
    local count = folds*steps
    local first = k.detail==0 and k.g.smooth and k.g:triangles()
    local function edge(i)
        local t = i*tau/steps
        local phase = 0.13*math.sin(0.35*t)
        local sag = 0.011*(1-math.cos(t))
        return x+w*(i/count-0.5), y+sag, z+depth*math.cos(t+phase), z+0.78*depth*math.cos(t)
    end
    local a,b,c,d = edge(0)
    for i=1,count do
        local u,v,s,t = edge(i)
        k:tri(a,b,c,u,v,s,u,y+h,t,M.wear+tint)
        k:tri(a,b,c,u,y+h,t,a,y+h,d,M.wear+tint)
        a,b,c,d = u,v,s,t
    end
    if first then k.g:smooth(65,first) end
end
