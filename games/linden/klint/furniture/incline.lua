local Walk = require("games.linden.klint.sidewalk")
local Incline = {}
Incline.__index = Incline

-- Turn a point around the world X axis through the anchor of the group.
local function tilt(self,y,z)
    local v,w = y-self.y,z-self.z
    return self.y+v*self.c-w*self.s,self.z+v*self.s+w*self.c
end

function Incline:triangle(x,y,z,u,v,w,a,b,c,color)
    y,z = tilt(self,y,z)
    v,w = tilt(self,v,w)
    b,c = tilt(self,b,c)
    self.g:triangle(x,y,z,u,v,w,a,b,c,color)
end

function Incline:box(x,y,z,w,h,d,color,yaw)
    y,z = tilt(self,y,z)
    self.g:box(x,y,z,w,h,d,color,yaw,self.pitch)
end

function Incline:tube(x,y,z,u,v,w,...)
    y,z = tilt(self,y,z)
    v,w = tilt(self,v,w)
    self.g:tube(x,y,z,u,v,w,...)
end

-- Let a group of props stand on the forecourt, which falls towards the facade along world Z. The group keeps its
-- anchor and its layout, and only the plane below it follows the paving.
return function(k,item)
    local reach = item.d/2
    local rise = (Walk.lift(item.x,item.z+reach)-Walk.lift(item.x,item.z-reach))/item.d
    local pitch = -math.atan(rise)
    local g = setmetatable({g=k.g,y=k.y,z=k.z,pitch=pitch,c=math.cos(pitch),s=math.sin(pitch)},Incline)
    local frame = k:at(0,0,0)
    frame.g = g
    return frame
end
