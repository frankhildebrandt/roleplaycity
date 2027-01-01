-- Lets the meshes of a vehicle stand anywhere in a room. Pitch lifts the front wheel, both angles in degrees.
local Mount = {}
Mount.__index = Mount

function Mount.new(k,x,y,z,yaw,pitch)
    local p = math.rad(pitch or 0)
    return setmetatable({k=k:at(x,y,z,yaw),pitch=p,c=math.cos(p),s=math.sin(p)},Mount)
end

-- Move the origin within the tilted frame, for example to a wheel axle.
function Mount:at(x,y,z)
    local part = setmetatable({pitch=self.pitch,c=self.c,s=self.s},Mount)
    part.k = self.k:at(self:turn(x,y,z))
    return part
end

function Mount:turn(x,y,z)
    return x,y*self.c-z*self.s,y*self.s+z*self.c
end

function Mount:box(x,y,z,w,h,d,color,yaw,pitch,roll)
    local k = self.k
    x,y,z = self:turn(x,y,z)
    k.g:box(k.x+k.c*x+k.s*z,k.y+y,k.z-k.s*x+k.c*z,w,h,d,color,k.yaw+(yaw or 0),self.pitch+(pitch or 0),roll)
end

function Mount:tube(x,y,z,u,v,w,r,tip,sides,color)
    x,y,z = self:turn(x,y,z)
    u,v,w = self:turn(u,v,w)
    self.k:tube(x,y,z,u,v,w,r,tip,sides,color)
end

function Mount:triangle(x,y,z,u,v,w,a,b,c,color)
    x,y,z = self:turn(x,y,z)
    u,v,w = self:turn(u,v,w)
    a,b,c = self:turn(a,b,c)
    self.k:tri(x,y,z,u,v,w,a,b,c,color)
end

function Mount:oval(x,y,z,rx,ry,rz,sides,color)
    x,y,z = self:turn(x,y,z)
    self.k:oval(x,y,z,rx,ry,rz,sides,color)
end

return Mount
