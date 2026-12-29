local centre = require("games.linden.klint.lanes.points")
local arms = require("games.linden.klint.lanes.roads").arms
local Surface = require("games.linden.klint.lanes.surface")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Star = {}
local road,white,yellow = M.asphalt+0x383939,M.chalk+0xbfb9a6,M.chalk+0xb88744
local radius,y = centre.radius,Surface.road
local edges,perimeter = {},{}
local pavement = M.flags+0x757368

local function point(angle,d,side,height,depth)
    local c,s = math.cos(angle),math.sin(angle)
    return {x=centre.x+c*d-s*side*3.5,z=centre.z+s*d+c*side*3.5,
        nx=-s*side,nz=c*side,h=height,depth=depth}
end

local function push(p,kerb)
    p.crossing = true
    if kerb then edges[#edges+1]={a=p,b=perimeter[#perimeter]} end
    perimeter[#perimeter+1] = p
end

-- Bend the kerb around each block. Narrow wedges meet on the angle bisector.
local function corner(a,b)
    local half = (b-a)/2
    local slope = math.tan(half)
    local function step(angle,d,side,h)
        return point(angle,d,side,h,math.min(3.65,math.max(1.5,d*slope-3.5)))
    end
    local first = #edges+1
    push(step(a,radius,1,1))
    push(step(a,16,1,1),true)
    push(step(a,15.2,1,0.12),true)
    push(step(a,13,1,0.12),true)
    local start,finish = step(a,12,1,1),step(b,12,-1,1)
    local control = point(a,3.5/slope,1,1,0)
    push(start,true)
    for i=1,11 do
        local t = i/12
        local u = 1-t
        local x = u*u*start.x+2*t*u*control.x+t*t*finish.x
        local z = u*u*start.z+2*t*u*control.z+t*t*finish.z
        local nx,nz = u*start.nx+t*finish.nx,u*start.nz+t*finish.nz
        local scale = 1/math.sqrt(nx*nx+nz*nz)
        push({x=x,z=z,nx=nx*scale,nz=nz*scale,h=1,depth=start.depth},true)
    end
    push(finish,true)
    push(step(b,13,-1,0.12),true)
    push(step(b,15.2,-1,0.12),true)
    push(step(b,16,-1,1),true)
    push(step(b,radius,-1,1),true)
    if slope>0.58 then
        local x = centre.x+23*math.cos(a+half)
        local z = centre.z+23*math.sin(a+half)
        for i=first,#edges do edges[i].back={x=x,z=z} end
    end
end

for i,a in ipairs(arms) do corner(a,arms[i+1] or arms[1]+2*math.pi) end

-- Use a single fan for the entire junction. No pair of asphalt decks shares an area.
local function paving(k,x,z)
    for _,edge in ipairs(edges) do
        local a,b,c = edge.a,edge.b,edge.back
        if c then
            local ax,az = a.x+a.nx*a.depth-x,a.z+a.nz*a.depth-z
            local bx,bz = b.x+b.nx*b.depth-x,b.z+b.nz*b.depth-z
            k:tri(ax,0.172,az,c.x-x,0.172,c.z-z,bx,0.172,bz,pavement)
        end
    end
    local prev = perimeter[#perimeter]
    for _,p in ipairs(perimeter) do
        k:tri(centre.x-x,y,centre.z-z,p.x-x,y,p.z-z,prev.x-x,y,prev.z-z,road)
        prev=p
    end
end

function Star.install(height,own,solid)
    for _,angle in ipairs(arms) do
        local c,s = math.cos(angle),-math.sin(angle)
        local p = {x=centre.x+16.9*c-4.95*s,z=centre.z-16.9*s-4.95*c,
                   y=0,yaw=-angle,c=c,s=s,stop=true}
        own(p)
        solid(p,0,0,0.38,0.38,6.1)
    end
    paving(height,0,0)
    for _,e in ipairs(edges) do
        own({edge=true,a=e.a,b=e.b,x=(e.a.x+e.b.x)/2,z=(e.a.z+e.b.z)/2,y=0,yaw=0})
    end
end

local function crossing(k)
    for i=-4,4 do Paint.sheet(k,14.1,0.056,i*0.76,2.1,0.41,white) end
    Paint.sheet(k,15.91,0.056,-1.79,0.32,3.12,white)
    for s=-1,1,2 do
        Paint.sheet(k,17.05,0.056,s*3.28,1.9,0.088,white)
        Paint.sheet(k,17.05,0.056,s*0.13,1.9,0.093,yellow)
    end
end

function Star.draw(k)
    paving(k,centre.x,centre.z)
    if k.detail==3 then return end
    for _,a in ipairs(arms) do crossing(k:at(0,0,0,-math.deg(a))) end
end

return Star
