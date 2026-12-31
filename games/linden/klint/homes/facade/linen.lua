local M = require("games.linden.scenery.materials")
local cloth = M.palette(M.wear,{0x405e71,0xa35e50,0x69795b,0x8c7557,0x36726d})
local hem = M.wear+0xddd2b8

-- A towel folds over the handrail. The striped ends fall to different lengths on either side.
return function(k,e,top)
    local unit = e.a.unit
    if not unit.furnished or unit.seed%4~=1 then return end
    local seed,span = unit.seed,e.to-e.from
    local w = 0.43+seed%5*0.036
    local x,z = e.from+span*(0.23+seed%7*0.09),e.at
    local color = cloth[1+math.floor(seed/4)%#cloth]
    k:box(x,top+0.003,z,w,0.012,0.09,color)
    for side=-1,1,2 do
        local h = (side>0 and 0.41 or 0.19)+seed%3*0.046
        local a,b = x-side*w/2,x+side*w/2
        local tilt = (seed%5-2)*0.019*side
        local y,d,skew = top+0.007,z+side*0.045,0
        for i=1,3 do
            local dy = i==1 and h-0.09 or i==2 and 0.032 or 0.058
            local u,v = y-dy,d+side*dy*0.077
            local tint = i==2 and hem or color
            k:tri(a,u,v,b,u+tilt,v,b,y+skew,d,tint)
            k:tri(a,u,v,b,y+skew,d,a,y,d,tint)
            y,d,skew = u,v,tilt
        end
    end
end
