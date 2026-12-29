local Surface = require("games.linden.klint.lanes.surface")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Landing = {}
local road,stone,iron = M.asphalt+0x38393a,M.concrete+0x747169,M.iron+0x31393c
local white,yellow = M.chalk+0xbfb9a6,M.chalk+0xbd8943
local root = math.sqrt(2)
local reach = 16

-- Both southern corners of Crown Point have a 45 degree exit from the grid.
function Landing.entry(link)
    local side = link.b.x>link.a.x and 1 or -1
    return {x=link.a.x+side*reach/root,z=link.a.z+reach/root,side=side}
end

-- Intersect the two tangent lines and sweep the same quadratic for both banks.
local function bend(t)
    local control = 6-3.5*root
    local u,v = (reach-3.5)/root,(reach+3.5)/root
    local s = 1-t
    local x,z = -6*s*s+2*s*t*control+t*t*u,6+(v-6)*t*t
    local dx,dz = s*(control+6)+t*(u-control),t*(v-6)
    local n = math.sqrt(dx*dx+dz*dz)
    return x,z,-dz/n,dx/n
end

local function point(p,axis,x,z,nx,nz,h,depth)
    if axis<0 then x,z,nx,nz=z,x,nz,nx end
    return {x=p.side*x,z=z,nx=p.side*nx,nz=nz,h=h,depth=depth,crossing=true}
end

-- A fan anchored at the grid corner fills only the area outside the existing asphalt.
local function asphalt(k,p,x,z)
    local function face(a,b)
        local cx,cz = 6*p.side,6
        if (a.x-cx)*(b.z-cz)>(a.z-cz)*(b.x-cx) then a,b=b,a end
        k:tri(x+cx,0.03,z+cz,x+a.x,a.y,z+a.z,x+b.x,b.y,z+b.z,road)
    end
    for _,curve in ipairs(p.curves) do
        for i=2,#curve do face(curve[i-1],curve[i]) end
    end
    face(p.curves[1][#p.curves[1]],p.curves[2][#p.curves[2]])
end

local function edge(p,own,a,b,axis)
    local function world(q)
        return {x=p.x+q.x,z=p.z+q.z,nx=q.nx,nz=q.nz,h=q.h,depth=q.depth,crossing=true}
    end
    if axis*p.side<0 then a,b=b,a end
    own({x=p.x+(a.x+b.x)/2,z=p.z+(a.z+b.z)/2,y=0,yaw=0,edge=true,a=world(a),b=world(b)})
end

-- Continue to the next grid intersection and lower the kerb opposite each crossing.
local function pavement(p,own,axis,start)
    local a = start
    for _,d in ipairs({7.2,7.86,9.54,10.2,23,39,55,71,85.8,86.46,88.14,88.8,90}) do
        local crossing = math.abs(math.min(d,96-d)-8.7)<1
        local b = point(p,axis,-d,6,0,1,crossing and 0.08 or 1,3)
        edge(p,own,b,a,axis)
        a=b
    end
end

local function rail(q)
    local width = q.depth+0.22
    return q.x+q.nx*width,q.z+q.nz*width
end

function Landing.install(link,entry,height,own,solid)
    local p = {x=link.a.x,z=link.a.z,y=0,yaw=0,side=entry.side,curves={}}
    for axis=-1,1,2 do
        local curve = {}
        p.curves[#p.curves+1]=curve
        for i=0,16 do
            local t = i/16
            local x,z,nx,nz = bend(t)
            local q = point(p,axis,x,z,nx,nz,1,3-t)
            q.y = 0.03+(Surface.road-0.03)*t
            local a = curve[#curve]
            if a then
                edge(p,own,a,q,axis)
                local ax,az = rail(a)
                local bx,bz = rail(q)
                local dx,dz = bx-ax,bz-az
                local length = math.sqrt(dx*dx+dz*dz)
                local box = {x=p.x+(ax+bx)/2,z=p.z+(az+bz)/2,c=dx/length,s=-dz/length}
                solid(box,0,0,length+0.02,0.44,1.23)
            else
                pavement(p,own,axis,q)
            end
            curve[#curve+1] = q
        end
    end
    p.signX,p.signZ = rail(p.curves[p.side==1 and 2 or 1][10])
    asphalt(height,p,p.x,p.z)
    own(p)
end

-- A retaining wall supports each path over the last few metres of quay.
local function coping(k,a,b,i)
    local x,z = rail(a)
    local u,v = rail(b)
    local length = math.sqrt((u-x)^2+(v-z)^2)
    local frame = k:at((x+u)/2,0,(z+v)/2,math.deg(math.atan2(z-v,u-x)))
    frame:box(0,-2.14,0,length+0.04,5.1,0.47,stone)
    frame:box(0,0.417,0,length+0.025,0.076,0.51,M.concrete+0xaba395)
    frame:box(0,1.22,0,length+0.035,0.1,0.104,iron)
    if k.detail<2 then
        frame:box(0,0.79,0,length+0.025,0.063,0.067,iron)
        if i%2==0 then k:box(x,0.81,z,0.11,0.84,0.11,iron) end
    end
end

function Landing.draw(k,p)
    asphalt(k,p,0,0)
    require("games.linden.klint.lanes.direction").draw(k,p)
    for _,curve in ipairs(p.curves) do
        for i=2,#curve do
            local a,b = curve[i-1],curve[i]
            coping(k,a,b,i)
            if k.detail<3 then
                local dx,dz = b.x-a.x,b.z-a.z
                local stripe = k:at((a.x+b.x)/2-0.23*a.nx,0,(a.z+b.z)/2-0.23*a.nz,math.deg(math.atan2(-dz,dx)))
                Paint.sheet(stripe,0,0.057,0,math.sqrt(dx*dx+dz*dz)+0.02,0.1,white)
            end
        end
    end
    if k.detail==3 then return end
    local deck = k:at(0,0,0,p.side==1 and -45 or -135)
    for side=-1,1,2 do Paint.sheet(deck,12.6,0.058,side*0.13,6.8,0.094,yellow) end
    for i=0,5 do
        local z = -0.5-i*0.54
        deck:tri(10,0.056,z-0.22,10,0.056,z+0.22,10.61,0.056,z,white)
    end
    Paint.sheet(deck,15.92,0.055,0,0.13,7,iron)
end

return Landing
