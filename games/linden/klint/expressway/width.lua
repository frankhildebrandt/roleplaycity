local Lane = require("games.linden.klint.expressway.auxiliary")
local Width = {half=3,rail=2.8,clear=2.6,stripe=2.35,mouth=3.8,overhang=0.65}

-- Bring both shoulders onto the edges of the auxiliary lane with a tangent transition.
function Width.taper(distance)
    local f = math.min(1,distance/14)
    return Lane.width/2+(Width.half-Lane.width/2)*f*f*(3-2*f)
end

-- Carry the kerb opening up to the first metre of rise for turning buses.
function Width.flare(y)
    return math.max(0,1-y)*(Width.mouth-Width.half)
end

function Width.point(p,d)
    if d<0 then d=d+Width.half-p.half-Width.flare(p.y)
    elseif d>0 then d=d+p.half-Width.half+(p.extra or Width.flare(p.y)) end
    return p.x+p.dx*d,p.z+p.dz*d
end

-- Use the same tapered stations for the barrier and its solid, even in a bend.
function Width.barriers(box,p,cx,cz)
    local a,b = p.a,p.b
    local function rail(offset)
        local x,z = Width.point(a,offset)
        local u,v = Width.point(b,offset)
        local length = math.sqrt((u-x)^2+(v-z)^2)
        box(cx+(x+u)/2,cz+(z+v)/2,length+0.07,0.4,
            math.min(a.y,b.y),math.abs(a.y-b.y)+1.08,math.atan2(z-v,u-x))
    end
    rail(-Width.rail)
    if p.clear then rail(Width.rail) end
end

return Width
