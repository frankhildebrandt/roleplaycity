-- Single faces on a wall, given by their edges along it, their heights and their distance in front of it.
local Surface = {}
Surface.__index = Surface

function Surface.new(face)
    return setmetatable({face=face,k=face.kit,half=face.half,s=face.offset>0 and 1 or -1},Surface)
end

local function thin(from,to) return to-from<1e-6 end

function Surface:at(out) return self.face.offset+self.s*(out or 0) end

function Surface:panel(from,to,low,high,color,out)
    if thin(from,to) or thin(low,high) then return end
    self.k:panel((from+to)/2,(low+high)/2,self:at(out),to-from,high-low,color)
end

-- The upright side of something deep that faces along the wall, to the right for a positive direction.
function Surface:flank(x,low,high,inner,outer,color,direction)
    local a,b = self:at(inner),self:at(outer)
    local near,far = math.max(a,b),math.min(a,b)
    if direction<0 then near,far = far,near end
    self.k:tri(x,low,near,x,low,far,x,high,far,color)
    self.k:tri(x,low,near,x,high,far,x,high,near,color)
end

-- A level side, seen from above or from below.
function Surface:shelf(from,to,y,inner,outer,color,below)
    local a,b = self:at(inner),self:at(outer)
    local near,far = math.max(a,b),math.min(a,b)
    if below then near,far = far,near end
    self.k:tri(from,y,near,to,y,near,to,y,far,color)
    self.k:tri(from,y,near,to,y,far,from,y,far,color)
end

function Surface:box(x,y,out,w,h,d,color)
    self.k:box(x,y,self:at(out),w,h,d,color)
end

return Surface
