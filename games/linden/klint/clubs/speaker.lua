local M = require("games.linden.scenery.materials")
local steel,black = M.iron+0x666878,M.iron+0x191922

-- Two bass cabinets and a horn, with bare metal showing at the lifting corners.
return function(k,glow)
    for i=0,1 do
        local y = 0.45+i*0.9
        k:bevel(0,y,0,0.92,0.9,0.78,M.wear+0x1e1d29,0.032,0.024,true)
        local n = k.detail==0 and 24 or 12
        k:tube(0,y,0.389,0,y,0.409,0.366,0.354,n,black)
        k:rod(0,y,0.407,0,y,0.414,0.318,M.wear+0x363545,n)
        k:oval(0,y,0.415,0.124,0.124,0.036,n/2,black)
        if k.detail==0 then
            k:loop(0,y,0.421,0.314,0.314,0.026,M.wear+0x211f2a,true,n)
            for s=-1,1,2 do
                k:bevel(s*0.414,y-0.401,0.384,0.084,0.088,0.04,steel,0.011)
                k:rod(s*0.414,y-0.401,0.404,s*0.414,y-0.401,0.409,0.011,black,6)
                k:box(s*0.46,y,0,0.014,0.11,0.24,0x090914)
                k:rod(s*0.469,y,-0.12,s*0.469,y,0.12,0.018,steel,8)
            end
        end
    end
    k:bevel(0,2.08,0,0.87,0.56,0.7,black,0.033,0.024,true)
    k:bevel(0,2.11,0.351,0.68,0.23,0.041,M.wear+0x080910,0.016)
    k:box(0.31,1.88,0.357,0.08,0.018,0.017,glow)
end
