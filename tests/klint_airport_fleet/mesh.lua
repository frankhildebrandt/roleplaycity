-- Expand every primitive as native Geometry does, with the same number of triangles and the same winding.
-- A triangle is a flat list of nine coordinates and its colour.
local Mesh = {}
Mesh.__index = Mesh

function Mesh.new() return setmetatable({groups={}},Mesh) end
function Mesh:triangles() return #self end
function Mesh:vertexCount() return 3*#self end

-- The view joins the normals of these faces. Every other face stays flat.
function Mesh:smooth(degrees,first)
    assert(degrees>0 and degrees<=90 and first>=0 and first<#self)
    self.groups[#self.groups+1] = {first=first+1,last=#self,limit=math.cos(math.rad(degrees))}
end

function Mesh:triangle(x,y,z,u,v,w,p,q,r,color)
    assert(color>=0 and color<2^32 and x+y+z+u+v+w+p+q+r<math.huge)
    local a,b,c,d,e,f = u-x,v-y,w-z,p-x,q-y,r-z
    assert((b*f-c*e)^2+(c*d-a*f)^2+(a*e-b*d)^2>1e-14,"Degenerate triangle")
    self[#self+1] = {x,y,z,u,v,w,p,q,r,color}
end

local function quad(mesh,a,b,c,d,color)
    mesh:triangle(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],color)
    mesh:triangle(a[1],a[2],a[3],c[1],c[2],c[3],d[1],d[2],d[3],color)
end

function Mesh:box(x,y,z,w,h,d,color,yaw)
    assert(w>0 and h>0 and d>0)
    local c,s,p = math.cos(yaw),math.sin(yaw),{}
    for i=0,7 do
        local u,v,t = (i%2-0.5)*w,(math.floor(i/2)%2-0.5)*h,(math.floor(i/4)-0.5)*d
        p[i] = {x+u*c+t*s,y+v,z+t*c-u*s}
    end
    for _,f in ipairs({{1,3,7,5},{0,4,6,2},{2,6,7,3},{0,1,5,4},{4,5,7,6},{0,2,3,1}}) do
        quad(self,p[f[1]],p[f[2]],p[f[3]],p[f[4]],color)
    end
end

function Mesh:tube(x,y,z,u,v,w,r,tip,sides,color)
    local dx,dy,dz = u-x,v-y,w-z
    local length = math.sqrt(dx*dx+dy*dy+dz*dz)
    assert(length>0 and r>0 and tip>0 and sides>=3)
    dx,dy,dz = dx/length,dy/length,dz/length
    local ax,ay,az = math.abs(dx),math.abs(dy),math.abs(dz)
    local e = {0,0,1}
    if ax<=ay and ax<=az then e = {1,0,0} elseif ay<=az then e = {0,1,0} end
    local a,b,c = dy*e[3]-dz*e[2],dz*e[1]-dx*e[3],dx*e[2]-dy*e[1]
    local scale = math.sqrt(a*a+b*b+c*c)
    a,b,c = a/scale,b/scale,c/scale
    local f,g,h = dy*c-dz*b,dz*a-dx*c,dx*b-dy*a
    local function ring(px,py,pz,radius,i)
        local q,s = radius*math.cos(2*math.pi*i/sides),radius*math.sin(2*math.pi*i/sides)
        return {px+a*q+f*s,py+b*q+g*s,pz+c*q+h*s}
    end
    local first = #self
    for i=1,sides do
        local p,q,s,t = ring(x,y,z,r,i-1),ring(x,y,z,r,i),ring(u,v,w,tip,i),ring(u,v,w,tip,i-1)
        self:triangle(x,y,z,q[1],q[2],q[3],p[1],p[2],p[3],color)
        self:triangle(u,v,w,t[1],t[2],t[3],s[1],s[2],s[3],color)
        quad(self,p,q,s,t,color)
    end
    -- Native tubes with six or more sides bring round normals of their own.
    if sides>5 then
        self:smooth(math.min(89,360/sides+1),first)
        self.groups[#self.groups].round = true
    end
end

-- Only the gear knob of the tug is an oval. Its box holds as many triangles.
function Mesh:oval(x,y,z,a,b,c,sides,color)
    assert(sides==6)
    self:box(x,y,z,2*a,2*b,2*c,color,0)
    self:box(x,y,z,2*a,2*b,2*c,color,0)
end

function Mesh.bounds(list)
    local lo,hi = {math.huge,math.huge,math.huge},{-math.huge,-math.huge,-math.huge}
    for _,t in ipairs(list) do
        for j=0,8 do
            local i = j%3+1
            lo[i],hi[i] = math.min(lo[i],t[j+1]),math.max(hi[i],t[j+1])
        end
    end
    return lo,hi
end

-- Does an edge pass through a triangle? Faces that only touch do not count.
local function pierces(s,j,t)
    local p,q = {s[j],s[j+1],s[j+2]},{s[(j+2)%9+1],s[(j+3)%9+1],s[(j+4)%9+1]}
    local e,f,g,h,i,k = t[4]-t[1],t[5]-t[2],t[6]-t[3],t[7]-t[1],t[8]-t[2],t[9]-t[3]
    local nx,ny,nz = f*k-g*i,g*h-e*k,e*i-f*h
    local size = nx*nx+ny*ny+nz*nz
    local length = math.sqrt(size)
    local from = ((p[1]-t[1])*nx+(p[2]-t[2])*ny+(p[3]-t[3])*nz)/length
    local to = ((q[1]-t[1])*nx+(q[2]-t[2])*ny+(q[3]-t[3])*nz)/length
    if from*to>=0 or math.min(math.abs(from),math.abs(to))<1e-5 then return false end
    local r = from/(from-to)
    local x,y,z = p[1]+r*(q[1]-p[1])-t[1],p[2]+r*(q[2]-p[2])-t[2],p[3]+r*(q[3]-p[3])-t[3]
    local u = ((y*k-z*i)*nx+(z*h-x*k)*ny+(x*i-y*h)*nz)/size
    local v = ((f*z-g*y)*nx+(g*x-e*z)*ny+(e*y-f*x)*nz)/size
    return u>1e-6 and v>1e-6 and u+v<1-1e-6
end

-- The first pair of faces from two lists that cut each other.
function Mesh.cut(first,second)
    local boxes = {}
    for i,t in ipairs(second) do
        local lo,hi = Mesh.bounds({t})
        boxes[i] = {t=t,lo=lo,hi=hi}
    end
    for _,s in ipairs(first) do
        local lo,hi = Mesh.bounds({s})
        for _,b in ipairs(boxes) do
            if lo[1]<=b.hi[1] and hi[1]>=b.lo[1] and lo[2]<=b.hi[2] and hi[2]>=b.lo[2] and lo[3]<=b.hi[3] and hi[3]>=b.lo[3] then
                for j=1,7,3 do
                    if pierces(s,j,b.t) or pierces(b.t,j,s) then return s,b.t end
                end
            end
        end
    end
end

return Mesh
