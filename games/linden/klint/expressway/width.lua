local Cushion = require("games.linden.klint.expressway.cushion")
local Lane = require("games.linden.klint.expressway.auxiliary")
local Width = {half=4.25,rail=4.05,clear=3.85,stripe=3.6,mouth=4.85,overhang=0.65}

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

-- The narrow end matches the common slab. Deepen the web as the shoulders widen.
function Width.web(p)
    local f = (p.half-Lane.width/2)/(Width.half-Lane.width/2)
    return 0.55+0.51*f
end

-- Cap the paired guardrails on their shared tangent, independently of travel direction.
function Width.terminal(p)
    local a,b = p.a,p.b
    if b.half<a.half then a,b=b,a end
    if a.half~=Lane.width/2 then return end
    local x,z = Width.point(a,Width.half)
    local dx,dz = a.dz,-a.dx
    if (b.x-a.x)*dx+(b.z-a.z)*dz>0 then dx,dz=-dx,-dz end
    p.cushion = Cushion.new(x,a.y,z,dx,dz)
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
    if p.cushion then Cushion.collider(box,p.cushion,cx,cz) end
    rail(-Width.rail)
    if p.clear then rail(Width.rail) end
end

return Width
