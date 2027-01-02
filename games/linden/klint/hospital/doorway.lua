local wall = require("games.linden.klint.hospital.partition")
local Rail = require("games.linden.klint.fitout.rail")
local white,steel = 0xe9e6da,0xa9b0ae

-- The name faces the corridor above a steel frame. Cap rails run from the frame to the next corner. Only wide doors for
-- patients get a dispenser.
return function(b,x,z,length,yaw,name,style)
    local side = math.abs(yaw)==90
    local width = style=="clinic" and 2.12 or 1.52
    local segment = (length-width)/2
    local u,v = math.sin(math.rad(yaw)),math.cos(math.rad(yaw))
    local dir = side and u or v
    local line,at = side and x or z,side and z or x
    for s=-1,1,2 do
        local middle = at+s*(segment+width)/2
        if side then wall(b,x,middle,0.18,segment) else wall(b,middle,z,segment,0.18) end
        if segment>1 then
            Rail(b,side,line+dir*0.09,middle-segment/2+0.14,middle+segment/2-0.14,dir,b.color)
        end
        b:box(x+(side and 0 or s*width/2),1.24,z+(side and s*width/2 or 0),0.07,2.48,0.25,steel,yaw)
    end
    if style=="clinic" then
        local w = at+dir*(width/2+0.5)
        b:prop("krankenhaus_spender",side and line+dir*0.1 or w,side and w or line+dir*0.1,yaw,1.27)
    end
    b:door(x,z,width,yaw,style)
    b:wall(x,3.21,z,side and 0.18 or width,1.5,side and width or 0.18,white)
    b:box(x,2.5,z,width+0.07,0.07,0.25,steel,yaw)
    b:box(x+u*0.11,2.76,z+v*0.11,width+0.07,0.36,0.05,b.color,yaw)
    b:sign(name,x+u*0.139,2.76,z+v*0.139,math.min(0.19,1.75*width/#name),yaw)
end
