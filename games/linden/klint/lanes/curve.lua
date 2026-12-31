local Sites = require("games.linden.klint.parking.sites")
local Curve = {}
local turn = math.rad(5)
local lead = 3.6
local sqrt,ceil,floor = math.sqrt,math.ceil,math.floor

local function key(p)
    return ("%.3f:%.3f"):format(p.x,p.z)
end

local function leg(a,b)
    local dx,dz = b.x-a.x,b.z-a.z
    local length = sqrt(dx*dx+dz*dz)
    return {dx=dx/length,dz=dz/length,length=length}
end

local function angle(a,b)
    return math.acos(math.max(-1,math.min(1,a.dx*b.dx+a.dz*b.dz)))
end

-- Car parks and the crossing at the terminal cut the kerb along a straight line. The road stays straight around them.
local gates = {{x=84,z=13042}}
for _,site in ipairs(Sites) do
    if site.lane then
        local x,z = Sites.point(site,0,site.road)
        gates[#gates+1] = {x=x,z=z}
    end
end

local function gated(a,r)
    for _,p in ipairs(gates) do
        local dx,dz = p.x-a.x,p.z-a.z
        local t = dx*r.dx+dz*r.dz
        if t>-4 and t<r.length+4 and math.abs(dx*r.dz-dz*r.dx)<0.6 then return true end
    end
end

-- The tangent halves the bend. A smooth arc swings out between its nodes, so a free node moves inwards by half of that.
-- The road then stays as close as possible to the straight legs along which the houses stand. At the mouth of a square
-- the road runs straight for a moment and meets the edge of its apron squarely.
local function node(p,before,after,fixed)
    if before and before.straight or after and after.straight then
        local line = before and before.straight and before or after
        return {x=p.x,z=p.z,dx=line.dx,dz=line.dz,bend=2*(before and after and angle(before,after) or 0)}
    end
    if not before or not after then
        local only,ahead = before or after,p.mouth and (after and lead or -lead) or 0
        return {x=p.x+only.dx*ahead,z=p.z+only.dz*ahead,dx=only.dx,dz=only.dz,bend=0}
    end
    local x,z = before.dx+after.dx,before.dz+after.dz
    local size = sqrt(x*x+z*z)
    local u,v = after.dx-before.dx,after.dz-before.dz
    local shift = fixed and 0 or math.min(before.length,after.length)/16
    return {x=p.x+u*shift,z=p.z+v*shift,dx=x/size,dz=z/size,bend=angle(before,after)}
end

-- A point of the arc between two nodes and its direction, with t from 0 to 1.
function Curve.at(arc,t)
    local a,b,l = arc.a,arc.b,arc.length
    local s = 1-t
    local p,q,m,n = s*s*(1+2*t),t*t*(1+2*s),s*s*t*l,-t*t*s*l
    local d,g,h = 6*s*t,s*(1-3*t)*l,t*(1-3*s)*l
    local dx = d*(b.x-a.x)+g*a.dx+h*b.dx
    local dz = d*(b.z-a.z)+g*a.dz+h*b.dz
    local size = sqrt(dx*dx+dz*dz)
    return {x=p*a.x+q*b.x+m*a.dx+n*b.dx,z=p*a.z+q*b.z+m*a.dz+n*b.dz,dx=dx/size,dz=dz/size}
end

-- Short chords keep the kerb within a few centimetres of the arc, along which lamps and wear are placed.
local function pieces(arc)
    local bend = (arc.a.bend+arc.b.bend)/2
    if arc.straight or bend<turn/5 then return 1 end
    return math.max(1,math.min(floor(arc.length/0.8),math.max(ceil(bend/turn),ceil(arc.length/6))))
end

local function trace(points,arcs)
    local path = {points[1]}
    if points[1].mouth then path[2] = {x=arcs[1].a.x,z=arcs[1].a.z} end
    for i,arc in ipairs(arcs) do
        local count = pieces(arc)
        for j=1,count-1 do path[#path+1] = Curve.at(arc,j/count) end
        local p,b = points[i+1],arc.b
        path[#path+1] = p.x==b.x and p.z==b.z and p or {x=b.x,z=b.z}
    end
    if points[#points].mouth then path[#path+1] = points[#points] end
    return path
end

-- Give every lane its arcs and the finely divided path of its carriageway. Shared points are junctions and stay fixed.
function Curve.install(lanes,joints)
    local uses = {}
    local function use(p) uses[key(p)] = (uses[key(p)] or 0)+1 end
    for _,lane in ipairs(lanes) do for _,p in ipairs(lane.points) do use(p) end end
    for _,p in ipairs(joints) do use(p) end
    for _,lane in ipairs(lanes) do
        local points,legs,nodes,arcs = lane.points,{},{},{}
        for i=2,#points do
            local r = leg(points[i-1],points[i])
            r.straight = gated(points[i-1],r)
            legs[i-1] = r
        end
        for i,p in ipairs(points) do nodes[i] = node(p,legs[i-1],legs[i],uses[key(p)]>1) end
        for i=1,#legs do arcs[i] = {a=nodes[i],b=nodes[i+1],length=legs[i].length,straight=legs[i].straight} end
        lane.arcs,lane.path = arcs,trace(points,arcs)
    end
end

return Curve
