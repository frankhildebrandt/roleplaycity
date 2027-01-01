local M = require("games.linden.scenery.materials")
local base = M.grass+0x74824f
local tones = {0x7f8c52,0x8c8c56,0x6a7a4a,0x86745a,0x98935f,0x617348}

-- Stonecrop grows in round cushions of different size on every closed roof. They overlap without a pattern, also seen
-- from the air, and each lies at its own height.
return function(k,u1,u2,v1,v2,y)
    local w,d = u2-u1,v2-v1
    k:box((u1+u2)/2,y+0.025,(v1+v2)/2,w,0.05,d,base)
    local n = math.floor(w*d*({[0]=0.8,0.8,0.4,0})[k.detail])
    local sides = k.detail==0 and 11 or 7
    for i=1,n do
        local a,b,c = i*0.7549%1,i*0.5698%1,i*0.6180%1
        local r = math.min(0.35+0.85*c*c,w/2,d/2)
        k:post(u1+r+(w-2*r)*a,y+0.05,v1+r+(d-2*r)*b,r,0.012+0.05*(i/n),M.grass+tones[i%#tones+1],r*0.86,sides)
    end
end
