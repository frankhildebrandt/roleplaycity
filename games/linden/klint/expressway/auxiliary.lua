local Mesh = require("games.linden.klint.expressway.mesh")
local Deck = require("games.linden.klint.expressway.deck")
local M = require("games.linden.scenery.materials")
-- A slip road runs beside its avenue until it rises to the auxiliary lane.
local Lane = {edge=Deck.edge, width=5.4, run=72, taper=36, ramp=17}
Lane.centre = Lane.edge+Lane.width/2
Lane.loop = 14+Lane.centre
Lane.nose = (Lane.loop-Lane.edge)*math.tan(math.pi/8)
Lane.wharf = 40+Lane.ramp-Lane.centre
local Aged = require("games.linden.klint.expressway.retaining.paint")
local Asphalt = require("games.linden.klint.expressway.asphalt")
local Line = require("games.linden.klint.lanes.line")
local stone,base = M.concrete+0x79776d,Aged.soffits[1]
local paint = M.chalk+0xc9c4b4

-- The harbour link climbs after the fork and reaches the plateau after 84 metres.
function Lane.spur(z)
    if z<12264 then return 0 end
    return Lane.width*math.max(0,math.min(1,(12352-z)/Lane.taper))
end

-- A section shares the through deck's mitres and carries its own outer rail.
function Lane.new(a,b,left,right,side,from,to,y,h)
    local l,r = (Lane.edge+from)*side,(Lane.edge+to)*side
    return {a=a+left*l,b=b+right*r,l=l,r=r,side=side,left=left,right=right,
        start=a+left*Lane.edge*side,stop=b+right*Lane.edge*side,y=y,h=h}
end

function Lane.contains(p,u,v)
    return (v-p.l)*p.side <= (p.r-p.l)*p.side*(u-p.a)/(p.b-p.a)+0.001
end

local function rail(p)
    local inset = 0.25*p.side
    return p.a-p.left*inset,p.l-inset,p.b-p.right*inset,p.r-inset
end

function Lane.colliders(box,p,x,z,c,s)
    local a,l,b,r = rail(p)
    local dx,dz = (b-a)*c+(r-l)*s,(r-l)*c-(b-a)*s
    local n = p.y==p.h and p.l==p.r and 1 or math.ceil((p.stop-p.start)/2)
    local length = math.sqrt(dx*dx+dz*dz)/n
    local rise = math.abs(p.h-p.y)/n
    for i=1,n do
        local t = (i-0.5)/n
        local u,v = a+(b-a)*t,l+(r-l)*t
        local low = p.y+t*(p.h-p.y)-rise/2
        box(x+c*u+s*v,z-s*u+c*v,length+0.04,0.5,low,rise+1.08,math.atan2(-dz,dx))
        local width = math.abs(p.l+(p.r-p.l)*t)-Lane.edge
        local along = p.start+(p.stop-p.start)*t
        local offset = (Lane.edge+width/2)*p.side
        box(x+c*along+s*offset,z-s*along+c*offset,(p.stop-p.start)/n,width,
            p.y+t*(p.h-p.y)-1.08,0.72,math.atan2(s,c),0.8)
    end
end

-- Keep the arrow on the road plane even on the climbing harbour link.
local function arrow(k,p)
    local s = p.side
    local offset = p.arrow=="merge" and -0.37 or 0
    local function vertex(x,z)
        local u = (p.start+p.stop)/2+s*(x-offset*z)
        local y = p.y+(p.h-p.y)*(u-p.start)/(p.stop-p.start)
        return u,y+0.067,s*(Lane.centre+z+offset*x)
    end
    local function triangle(ax,az,bx,bz,cx,cz)
        local a,b,c = vertex(ax,az)
        local d,e,f = vertex(bx,bz)
        local g,h,i = vertex(cx,cz)
        k:tri(a,b,c,d,e,f,g,h,i,paint)
    end
    triangle(-2.4,-0.16,-2.4,0.16,0.6,0.16)
    triangle(-2.4,-0.16,0.6,0.16,0.6,-0.16)
    triangle(0.6,-0.78,0.6,0.78,2.4,0)
end

-- Extend the slab only beyond the old shoulder, so the two asphalt faces never overlap.
function Lane.draw(k,p)
    local function strip(a,l,y,b,r,h,color,second)
        local u,v = p.a+p.left*(a-p.l),p.b+p.right*(l-p.r)
        local x,z = p.a+p.left*(b-p.l),p.b+p.right*(r-p.r)
        k:tri(u,p.y+y,a,x,p.y+h,b,z,p.h+h,r,color)
        k:tri(u,p.y+y,a,z,p.h+h,r,v,p.h+y,l,second or color)
    end
    local function road(a,l,b,r)
        local function from(z) return math.abs(z)-Lane.centre end
        strip(a,l,0.049,b,r,0.049,Asphalt.tint(k,"ramp",from(a),from(b),from(r)),
            Asphalt.tint(k,"ramp",from(a),from(r),from(l)))
    end
    local edge = Lane.edge*p.side
    local l,r = p.l,p.r
    if p.side>0 then
        road(edge,edge,l,r)
        strip(l,r,0.049,l,r,-0.55,stone)
        strip(l,r,-0.55,edge,edge,-0.55,base)
    else
        road(l,r,edge,edge)
        strip(l,r,-0.55,l,r,0.049,stone)
        strip(edge,edge,-0.55,l,r,-0.55,base)
    end
    local a,u,b,v = rail(p)
    Mesh.rail(k,a,p.y,u,b,p.h,v,p.side,true)
    if k.detail<3 then
        if p.arrow then arrow(k,p) end
        local d,rim = p.side*0.71,Line.rim
        strip(l-d-rim,r-d-rim,0.064,l-d+rim,r-d+rim,0.064,Line.tints(k,Line.white,"highway",-rim,rim))
    end
end

return Lane
