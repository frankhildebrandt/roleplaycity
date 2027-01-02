local Mount = {}
Mount.__index = Mount

-- The free wall of a room. Positive offsets run to the right of someone facing it, lifts start at the floor.
function Mount.new(b,x,z,yaw)
    local a = math.rad(yaw)
    return setmetatable({b=b,x=x,z=z,yaw=yaw,c=math.cos(a),s=math.sin(a)},Mount)
end

function Mount:at(u,depth)
    depth = depth or 0
    return self.x+u*self.c+depth*self.s,self.z-u*self.s+depth*self.c
end

function Mount:part(draw,u,data,depth,y)
    local x,z = self:at(u,depth)
    self.b:part(draw,x,y or 0,z,self.yaw,data)
end

function Mount:prop(id,u,lift,depth)
    local x,z = self:at(u,depth)
    self.b:prop(id,x,z,self.yaw,lift)
end

-- Something that stands in front of the wall and blocks the way.
function Mount:block(u,depth,w,h,d)
    local x,z = self:at(u,depth)
    if math.abs(self.s)>0.5 then w,d = d,w end
    self.b:solid(x,h/2,z,w,h,d)
end

return Mount
