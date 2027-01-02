local M = require("games.linden.scenery.materials")
local iron,zinc = M.iron+0x24272a,M.iron+0x9aa3a6
local Ceiling = {}

-- A rail carries short spotlights. They face local +Z and tilt down.
function Ceiling.track(k,length,count,drop)
    k:box(0,0,0,length,0.035,0.05,iron)
    for s=-1,1,2 do k:rod(s*length*0.4,0.01,0,s*length*0.4,drop,0,0.007,iron,4) end
    for i=1,count do
        local x = ((i-0.5)/count-0.5)*length
        k:rod(x,-0.015,0,x,-0.09,0.02,0.012,iron,5)
        k:rod(x,-0.06,-0.05,x,-0.17,0.11,0.045,iron,12)
        k:rod(x,-0.17,0.11,x,-0.1715,0.113,0.036,0x01ffe9c4,12)
    end
end

-- A spiral duct along local X. Collars hang from straps, grilles blow sideways.
function Ceiling.duct(k,length,r,drop)
    k:rod(-length/2,0,0,length/2,0,0,r,zinc,18)
    for s=-1,1,2 do k:rod(s*length/2,0,0,s*(length/2+0.03),0,0,r+0.02,zinc,18) end
    if k.detail>0 then return end
    local collars = math.floor(length/1.3)
    for i=0,collars do
        local x = (i/collars-0.5)*(length-0.3)
        k:rod(x-0.03,0,0,x+0.03,0,0,r+0.014,zinc,18)
        if i%2==1 then
            for s=-1,1,2 do k:box(x+0.5,-0.02,s*(r-0.004),0.44,0.11,0.03,iron) end
        else
            for s=-1,1,2 do k:rod(x,0,s*r,x,drop,s*r,0.006,iron,4) end
        end
    end
end

return Ceiling
