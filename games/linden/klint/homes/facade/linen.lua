local M = require("games.linden.scenery.materials")
local cloth = M.palette(M.wear,{0x405e71,0xa35e50,0x69795b,0x8c7557,0x36726d})
local hem = M.wear+0xddd2b8

-- Follow the 70 mm rail over its crown and around both corners. Close the selvages against the steel.
local function fold(k,a,b,z,side,top,color)
    local y,d = top+0.007,z
    local seat = z+side*0.035
    k:tri(a,top,z-side*0.035,a,top,seat,a,y,z,color)
    local function bend(rise,reach)
        local u,v = top+rise,z+side*reach
        k:tri(a,u,v,b,u,v,b,y,d,color)
        k:tri(a,u,v,b,y,d,a,y,d,color)
        k:tri(a,top,seat,a,u,v,a,y,d,color)
        k:tri(b,top,seat,b,y,d,b,u,v,color)
        y,d = u,v
    end
    bend(0.007,0.028)
    bend(0.005,0.037)
    bend(-0.002,0.043)
    bend(-0.013,0.045)
    return y,d
end

-- A towel folds over the handrail. The striped ends fall to different lengths on either side.
return function(k,e,top)
    local unit = e.a.unit
    if not unit.furnished or unit.seed%4~=1 then return end
    local seed,span = unit.seed,e.to-e.from
    local w = 0.43+seed%5*0.036
    local x,z = e.from+span*(0.23+seed%7*0.09),e.at
    local color = cloth[1+math.floor(seed/4)%#cloth]
    for side=-1,1,2 do
        local h = (side>0 and 0.41 or 0.19)+seed%3*0.046
        local a,b = x-side*w/2,x+side*w/2
        local tilt = (seed%5-2)*0.019*side
        local y,d = fold(k,a,b,z,side,top,color)
        local mid,ridge = x+side*(seed%3-1)*0.051,side*0.023
        local u,v = y-h+0.09,d+side*h*0.046
        local center = u+tilt/2
        k:tri(a,u,v,mid,center,v+ridge,a,y,d,color)
        k:tri(mid,center,v+ridge,b,y,d,a,y,d,color)
        k:tri(mid,center,v+ridge,b,u+tilt,v,b,y,d,color)
        local function band(height,tint)
            local low = u-height
            k:tri(a,low,v,mid,center-height,v+ridge,mid,center,v+ridge,tint)
            k:tri(a,low,v,mid,center,v+ridge,a,u,v,tint)
            k:tri(mid,center-height,v+ridge,b,low+tilt,v,b,u+tilt,v,tint)
            k:tri(mid,center-height,v+ridge,b,u+tilt,v,mid,center,v+ridge,tint)
            u,center = low,center-height
        end
        band(0.031,hem)
        if side>0 then
            band(0.012,color)
            band(0.008,hem)
        end
        band(side>0 and 0.03 or 0.05,color)
        band(0.009,color-0x12110c)
    end
end
