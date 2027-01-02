-- Collect the triangles which the game really draws in one spot, so that a test can feel what lies under a hand.
-- Stands in for Geometry. Primitives follow native/graphics/geometry.cpp, ovals are left out.
local Surface = {}
Surface.__index = Surface
local floor,min,max,abs = math.floor,math.min,math.max,math.abs
local size = 0.02

-- Keep what lies within "range" metres of a point in the world. The game draws relative to "cell".
function Surface.new(x,z,range,cell)
    return setmetatable({x=x,z=z,range=range,cell=cell,all={},grid={}},Surface)
end

local function add(self,ax,ay,az,bx,by,bz,cx,cy,cz)
    local left,right,back,front = min(ax,bx,cx),max(ax,bx,cx),min(az,bz,cz),max(az,bz,cz)
    if right<self.x-self.range or left>self.x+self.range or front<self.z-self.range or back>self.z+self.range then return end
    local up = (bz-az)*(cx-ax)-(bx-ax)*(cz-az)
    local t = {ax,ay,az,bx,by,bz,cx,cy,cz,left=left,right=right,back=back,front=front,up=up,
        low=min(ay,by,cy),high=max(ay,by,cy)}
    self.all[#self.all+1] = t
    if up<1e-10 then return end
    for i=floor(max(left,self.x-self.range)/size),floor(min(right,self.x+self.range)/size) do
        for j=floor(max(back,self.z-self.range)/size),floor(min(front,self.z+self.range)/size) do
            local key = i*2^24+j
            local bucket = self.grid[key] or {}
            self.grid[key],bucket[#bucket+1] = bucket,t
        end
    end
end

function Surface:triangle(ax,ay,az,bx,by,bz,cx,cy,cz)
    local x,z = self.cell.x,self.cell.z
    add(self,ax+x,ay,az+z,bx+x,by,bz+z,cx+x,cy,cz+z)
end

-- Boxes on a desk turn about the upright axis only.
function Surface:box(x,y,z,w,h,d,_,yaw,pitch,roll)
    if (pitch or 0)~=0 or (roll or 0)~=0 then return end
    local c,s,at = math.cos(yaw or 0),math.sin(yaw or 0),{}
    for i,p in ipairs({{-1,-1},{-1,1},{1,1},{1,-1}}) do
        local u,v = p[1]*w/2,p[2]*d/2
        at[i] = {x+u*c+v*s,z+v*c-u*s}
    end
    for i=1,4 do
        local a,b = at[i],at[i%4+1]
        self:triangle(a[1],y-h/2,a[2],b[1],y-h/2,b[2],b[1],y+h/2,b[2])
        self:triangle(a[1],y-h/2,a[2],b[1],y+h/2,b[2],a[1],y+h/2,a[2])
    end
    for i=2,3 do
        local a,b,e = at[1],at[i],at[i+1]
        self:triangle(a[1],y+h/2,a[2],b[1],y+h/2,b[2],e[1],y+h/2,e[2])
    end
end

-- Only upright posts carry a level cap to press. Lying rods are left out as well.
function Surface:tube(x,y,z,u,v,w,base,tip,sides)
    if abs(x-u)>1e-6 or abs(z-w)>1e-6 then return end
    if v<y then y,v,base,tip = v,y,tip,base end
    for i=1,sides do
        local a,b = 2*math.pi*(i-1)/sides,2*math.pi*i/sides
        local p,q,r,s = math.cos(a),math.sin(a),math.cos(b),math.sin(b)
        self:triangle(x,v,z,x+tip*r,v,z+tip*s,x+tip*p,v,z+tip*q)
        self:triangle(x+base*p,y,z+base*q,x+tip*p,v,z+tip*q,x+tip*r,v,z+tip*s)
        self:triangle(x+base*p,y,z+base*q,x+tip*r,v,z+tip*s,x+base*r,y,z+base*s)
    end
end

function Surface:oval() end
function Surface:hem() end
function Surface:flag() end
function Surface:joint() end
function Surface:smooth() end
function Surface:wallUV() end
function Surface:vertexCount() return 0 end
Surface.triangles = Surface.vertexCount

-- Add one placed object at a level of detail. Only this needs the packed assets and with them a full LuaJIT.
function Surface:object(item,level)
    local Double = require("tests.skinned_double")
    local c,s,k = math.cos(item.yaw),math.sin(item.yaw),item.scale
    local points,indices = Double.mesh(item.shape.file,"LOD"..level)
    local function at(i)
        local x,y,z = points[3*i+1]*k,points[3*i+2]*k,points[3*i+3]*k
        return item.x+x*c+z*s,item.y+y,item.z+z*c-x*s
    end
    for i=1,#indices,3 do
        local ax,ay,az = at(indices[i])
        local bx,by,bz = at(indices[i+1])
        add(self,ax,ay,az,bx,by,bz,at(indices[i+2]))
    end
end

-- Highest triangle facing up at a spot, not above "top". Return its height there.
function Surface:under(x,z,top)
    local best,found
    for _,t in ipairs(self.grid[floor(x/size)*2^24+floor(z/size)] or {}) do
        local u = ((t[6]-z)*(t[7]-x)-(t[4]-x)*(t[9]-z))/t.up
        local v = ((t[9]-z)*(t[1]-x)-(t[7]-x)*(t[3]-z))/t.up
        local w = 1-u-v
        if u>-1e-6 and v>-1e-6 and w>-1e-6 then
            local y = u*t[2]+v*t[5]+w*t[8]
            if y<=top and (not best or y>best) then best,found = y,t end
        end
    end
    return best,found
end

-- Grow a level patch from one triangle over all neighbours at its height, such as the paint on a knob.
function Surface:patch(seed)
    local y,p,grown = seed.high,{left=seed.left,right=seed.right,back=seed.back,front=seed.front},nil
    repeat
        grown = false
        for _,t in ipairs(self.all) do
            if t.up>1e-10 and abs(t.low-y)<0.0012 and abs(t.high-y)<0.0012 and t.left<=p.right and t.right>=p.left
                and t.back<=p.front and t.front>=p.back
                and (t.left<p.left-1e-6 or t.right>p.right+1e-6 or t.back<p.back-1e-6 or t.front>p.front+1e-6) then
                p.left,p.right = min(p.left,t.left),max(p.right,t.right)
                p.back,p.front = min(p.back,t.back),max(p.front,t.front)
                grown = true
            end
        end
    until not grown
    p.y,p.x,p.z,p.w,p.d = y,(p.left+p.right)/2,(p.back+p.front)/2,p.right-p.left,p.front-p.back
    return p
end

return Surface
