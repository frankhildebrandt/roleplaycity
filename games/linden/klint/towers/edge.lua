-- One side of a tower. Places run along the wall from left to right as seen from outside, and out of it.
local M = require("games.linden.scenery.materials")
local Edge = {}
Edge.__index = Edge

function Edge.new(k,side)
    local a,b = side.a,side.b
    local dx,dz = b[1]-a[1],b[2]-a[2]
    local length = math.sqrt(dx*dx+dz*dz)
    return setmetatable({k=k,x=a[1],z=a[2],tx=dx/length,tz=dz/length,length=length,
        first=side.first,last=side.last},Edge)
end

function Edge:at(u,out)
    return self.x+u*self.tx-out*self.tz,self.z+u*self.tz+out*self.tx
end

-- The ends of the wall at this distance out of it, where it meets its neighbours.
function Edge:span(out)
    return -out*self.first,self.length+out*self.last
end

local function quad(self,a,b,c,d,low,high,color,upper)
    local x,z = self:at(a[1],a[2])
    local u,w = self:at(b[1],b[2])
    local p,q = self:at(c[1],c[2])
    local r,s = self:at(d[1],d[2])
    self.k:tri(x,low,z,u,low,w,p,high,q,color)
    self.k:tri(x,low,z,p,high,q,r,high,s,upper or color)
end

function Edge:wall(u,v,low,high,out,color)
    quad(self,{u,out},{v,out},{v,out},{u,out},low,high,color)
end

-- A pane that leans out at its lower edge, seen from both sides.
function Edge:flap(u,v,low,high,lower,upper,color)
    quad(self,{u,lower},{v,lower},{v,upper},{u,upper},low,high,color)
    quad(self,{v,lower},{u,lower},{u,upper},{v,upper},low,high,color)
end

-- Panes carry the corners that the painted rooms and frames need. Plain glass on lower levels has none.
function Edge:pane(u,v,low,high,out,color,framed)
    local upper = color
    if (self.k.detail<3 or self.k.b.fine) and M.isPane(color) then
        color,upper = M.window(framed and M.framed(color) or color)
    end
    quad(self,{u,out},{v,out},{v,out},{u,out},low,high,color,upper)
end

-- The upright flank between two distances out of the wall, seen from the right or from the left.
function Edge:flank(u,low,high,inner,outer,color,right)
    local near,far = right and outer or inner,right and inner or outer
    quad(self,{u,near},{u,far},{u,far},{u,near},low,high,color)
end

-- A level strip between two distances out of the wall, seen from above or from below.
function Edge:shelf(y,inner,outer,color,below,u,v)
    local a,b = self:span(inner)
    local c,d = self:span(outer)
    if u then a,b,c,d = u,v,u,v end
    if below then quad(self,{a,inner},{b,inner},{d,outer},{c,outer},y,y,color)
    else quad(self,{c,outer},{d,outer},{b,inner},{a,inner},y,y,color) end
end

-- A course that runs around the corners and stands out of the wall. Its narrow underside would break up into dashes
-- across town.
function Edge:course(low,high,out,color)
    local u,v = self:span(out)
    self:wall(u,v,low,high,out,color)
    self:shelf(high,0,out,color)
    if self.k.detail==0 then self:shelf(low,0,out,color,true) end
end

return Edge
