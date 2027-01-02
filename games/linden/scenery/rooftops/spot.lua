-- A place on a roof in quarter turns. It draws through the kit of a street house as well as through the turned frame of
-- an old town house, so every piece of this folder works on both.
local Spot = {}
Spot.__index = Spot
local turns = {[0]={1,0},{0,1},{-1,0},{0,-1}}

function Spot.new(k,x,y,z,quarter)
    local turn = turns[(quarter or 0)%4]
    return setmetatable({k=k,x=x,y=y,z=z,c=turn[1],s=turn[2],detail=k.detail},Spot)
end

function Spot:place(x,z)
    return self.x+x*self.c+z*self.s,self.z+z*self.c-x*self.s
end

function Spot:at(x,y,z)
    local u,w = self:place(x,z)
    return setmetatable({k=self.k,x=u,y=self.y+y,z=w,c=self.c,s=self.s,detail=self.detail},Spot)
end

local function sides(self,w,d)
    if self.s~=0 then return d,w end
    return w,d
end

function Spot:box(x,y,z,w,h,d,color)
    local u,v = self:place(x,z)
    w,d = sides(self,w,d)
    self.k:box(u,self.y+y,v,w,h,d,color)
end

function Spot:tri(x,y,z,u,v,w,a,b,c,color)
    local x1,z1 = self:place(x,z)
    local x2,z2 = self:place(u,w)
    local x3,z3 = self:place(a,c)
    self.k:tri(x1,self.y+y,z1,x2,self.y+v,z2,x3,self.y+b,z3,color)
end

function Spot:tube(x,y,z,u,v,w,r,tip,count,color)
    local x1,z1 = self:place(x,z)
    local x2,z2 = self:place(u,w)
    self.k:tube(x1,self.y+y,z1,x2,self.y+v,z2,r,tip,count,color)
end

function Spot:joint(x,y,z,w,d,darkness)
    local u,v = self:place(x,z)
    w,d = sides(self,w,d)
    self.k:joint(u,self.y+y,v,w,d,darkness)
end

-- Four corners, counterclockwise as seen from the front.
function Spot:quad(a,b,c,d,color)
    self:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],color)
    self:tri(a[1],a[2],a[3],c[1],c[2],c[3],d[1],d[2],d[3],color)
end

-- A level sheet seen from above.
function Spot:flat(x,y,z,w,d,color)
    local u,v = w/2,d/2
    self:quad({x-u,y,z+v},{x+u,y,z+v},{x+u,y,z-v},{x-u,y,z-v},color)
end

-- An upright sheet seen from the front of the piece.
function Spot:face(x,y,z,w,h,color)
    local u,v = w/2,h/2
    self:quad({x-u,y-v,z},{x+u,y-v,z},{x+u,y+v,z},{x-u,y+v,z},color)
end

-- The place in the mesh, for plants that grow into it directly.
function Spot:world(x,y,z)
    local k = self.k
    local u,v = self:place(x,z)
    if k.c then return k.x+u*k.c+v*k.s,k.y+self.y+y,k.z+v*k.c-u*k.s end
    return k.b.x+k.b.facing*u,k.b.y+self.y+y,k.b.z+k.b.facing*v
end

return Spot
