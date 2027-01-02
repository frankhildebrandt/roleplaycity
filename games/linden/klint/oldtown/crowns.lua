local cornice = require("games.linden.klint.oldtown.cornice")
local Crowns = {}

-- What a front shows of itself above the roof. All forms stand on the same coping.
function Crowns.stepped(k,b,color,p)
    local w,h,z = b.w,b.h,b.d/2
    k:box(0,h+0.88,z-0.18,w*0.65,0.89,0.62,color)
    k:box(0,h+1.36,z-0.2,w*0.68,0.18,0.91,p.trim)
    k:box(0,h+1.28,z-0.16,w*0.31,1.16,0.72,color)
end

function Crowns.cornice(k,b,_,p)
    cornice(k,b,p,b.h+0.3)
end

-- A low gable over a third of the front, framed by two raking mouldings.
function Crowns.pediment(k,b,color,p)
    local z,half,low,high = b.d/2+0.12,b.w*0.24,b.h+0.44,b.h+1.75
    for s=-1,1,2 do
        local v = z+(s<0 and -0.6 or 0)
        if s>0 then k:tri(-half,low,v,half,low,v,0,high,v,color)
        else k:tri(half,low,v,-half,low,v,0,high,v,color) end
        local a,c = s<0 and -half-0.15 or 0,s<0 and 0 or half+0.15
        local u,t = s<0 and low or high+0.12,s<0 and high+0.12 or low
        k:tri(a,u,z+0.1,c,t,z+0.1,c,t,z-0.7,p.trim)
        k:tri(a,u,z+0.1,c,t,z-0.7,a,u,z-0.7,p.trim)
        k:tri(a,u-0.24,z+0.1,c,t-0.24,z+0.1,c,t,z+0.1,p.trim)
        k:tri(a,u-0.24,z+0.1,c,t,z+0.1,a,u,z+0.1,p.trim)
    end
    k:box(0,b.h+0.5,z-0.2,b.w+0.3,0.2,0.5,p.trim)
end

return Crowns
