local M = require("games.linden.scenery.materials")
local abs,min,max = math.abs,math.min,math.max
-- Dark iron, and the weathered zinc of Gilt Terrace.
local pipes = {[M.iron+0x363b3e]=true,[M.iron+0xa39d90]=true}
local function ignore() end
local Mesh = {oval=ignore,wallUV=ignore,hem=ignore,sheet=ignore,flag=ignore,joint=ignore,
    plant=ignore,still=ignore,grass=ignore,smooth=ignore,triangles=ignore,card=ignore,vertexCount=function() return 0 end}
Mesh.__index = Mesh

-- Distant meshes only need to report unexpected pipe geometry.
function Mesh.new(level)
    local g = setmetatable({pipes={},fixtures={}},Mesh)
    if level>1 then g.box,g.triangle=ignore,ignore end
    return g
end

-- Identify the outlet, the bend and the flared sockets by the emitted metalwork.
function Mesh:tube(x,y,z,u,v,w,r,tip,sides,color)
    local socket = sides==8 and r==0.078 and tip==0.073
    if not socket and not (pipes[color] and (r==0.059 or r==0.066)) then return end
    self.pipes[#self.pipes+1] = {x=x,z=z,u=u,w=w,low=y,high=v,r=max(r,tip),sides=sides,
        socket=socket,bend=x~=u or z~=w}
end

-- Enclose the projection of tilted boards before measuring the distance in the box frame.
local function tilt(a,b,t)
    if not t or t==0 then return a,b end
    local c,s = abs(math.cos(t)),abs(math.sin(t))
    return c*a+s*b,s*a+c*b
end

-- The pin runs from the preceding socket to its wall. Keep its far end for the contact check.
function Mesh:box(x,y,z,w,h,d,color,yaw,pitch,roll)
    if y+h/2<0 then return end
    if w==0.048 and h==0.044 then
        local p = self.pipes[#self.pipes]
        if p and p.socket and abs(p.low+0.032-y)<1e-6 then
            assert(abs((x-p.x)^2+(z-p.z)^2-(d/2)^2)<1e-6)
            p.anchor = {x=2*x-p.x,z=2*z-p.z,r=0,y=y}
            return
        end
    end
    local kind
    if h==0.156 and d==0.46 or abs(h-0.11)<1e-6 and d==0.15 or (h==0.132 or h==0.12) and d==0.34 then kind="sill"
    elseif (w==0.49 or w==0.39) and d==0.37 then kind="pier"
    elseif h==4.12 and w==0.13 and d==0.13 then kind="post"
    elseif h==3.36 and d==0.16 or h==3.34 and d==0.39 or h==0.28 and d==0.48 then kind="shutter"
    elseif w==0.43 and h==0.7 and d==0.26 then kind="meter"
    elseif h==0.21 and d==1.35 then kind="canopy"
    elseif h==2.3 and d==0.22 then kind="wing window"
    elseif h==2.55 and d==0.11 then kind="window frame"
    elseif M.isPane(color) then kind="pane"
    elseif color==M.soil+0x594734 then kind="planter"
    elseif h==0.17 and d==0.37 then kind="belt"
    elseif h==0.33 and d==0.51 then kind="cornice"
    elseif w==0.113 and d==0.135 and h>4 then kind="square pipe"
    else kind="fitting" end
    h,d = tilt(h,d,pitch)
    w,h = tilt(w,h,roll)
    self.fixtures[#self.fixtures+1] = {x=x,z=z,w=w,d=d,low=y-h/2,high=y+h/2,kind=kind,
        c=math.cos(yaw or 0),s=math.sin(yaw or 0)}
end

-- Recover the outer rim from the soil and a wall panel from its first triangle.
function Mesh:triangle(x,y,z,u,v,w,a,b,c,color)
    if color==M.soil+0x594734 and z==w then
        self:box((x+u)/2,y-0.043,(z+c)/2,abs(x-u)+0.032,0.114,0.124,color)
        return
    end
    if y~=v or b==y or u~=a or w~=c then return end
    local width = math.sqrt((u-x)^2+(w-z)^2)
    local yaw = z~=w and math.atan2(z-w,u-x) or 0
    self:box((x+u)/2,(y+b)/2,(z+w)/2,width,abs(y-b),0,color,yaw)
end

-- Signed distance along one axis, zero inside the box.
local function outside(x,a,b)
    return x-min(b,max(a,x))
end

-- Find the closest point of a swept bend to the local box. Its squared distance
-- is convex, so bisect the slope until the remaining interval is under 0.01 mm.
local function bend(p,f,x,z)
    local u,w = p.u-p.x,p.w-p.z
    local dx,dy,dz = u*f.c-w*f.s,p.high-p.low,w*f.c+u*f.s
    local lo,hi = 0,1
    for i=1,16 do
        local t = (lo+hi)/2
        local slope = outside(x+t*dx,-f.w/2,f.w/2)*dx+outside(z+t*dz,-f.d/2,f.d/2)*dz
            +outside(p.low+t*dy,f.low,f.high)*dy
        if slope<0 then lo=t else hi=t end
    end
    return x+lo*dx,z+lo*dz,outside(p.low+lo*dy,f.low,f.high)
end

-- Do not expand an oblique venue into a world-aligned box across its neighbour.
function Mesh.distance(p,f)
    local u,v = p.x-f.x,p.z-f.z
    local x,z,y = u*f.c-v*f.s,v*f.c+u*f.s,0
    if p.bend then x,z,y=bend(p,f,x,z) end
    local dx,dz = max(0,abs(x)-f.w/2),max(0,abs(z)-f.d/2)
    return math.sqrt(dx*dx+dz*dz+y*y)-p.r
end

return Mesh
