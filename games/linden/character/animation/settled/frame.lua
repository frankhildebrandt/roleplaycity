-- The displayed position and axes of a joint. It converts points and directions between the bind pose of the
-- joint and the space of the figure.
local Frame = {}
Frame.__index = Frame

function Frame.new()
    return setmetatable({}, Frame)
end

function Frame:read(pose, joint)
    local bx, by, bz = pose:pivot(joint)
    local px, py, pz = pose:point(joint, bx, by, bz)
    self.bx, self.by, self.bz, self.px, self.py, self.pz = bx, by, bz, px, py, pz
    local x, y, z = pose:point(joint, bx + 1, by, bz)
    self.xx, self.xy, self.xz = x - px, y - py, z - pz
    x, y, z = pose:point(joint, bx, by + 1, bz)
    self.yx, self.yy, self.yz = x - px, y - py, z - pz
    x, y, z = pose:point(joint, bx, by, bz + 1)
    self.zx, self.zy, self.zz = x - px, y - py, z - pz
    return self
end

-- Carry a direction out of the bind pose.
function Frame:turn(x, y, z)
    return self.xx * x + self.yx * y + self.zx * z, self.xy * x + self.yy * y + self.zy * z,
           self.xz * x + self.yz * y + self.zz * z
end

-- Carry an offset from the joint out of the bind pose.
function Frame:point(x, y, z)
    x, y, z = self:turn(x, y, z)
    return self.px + x, self.py + y, self.pz + z
end

-- Bring a displayed direction back into the bind pose.
function Frame:back(x, y, z)
    return self.xx * x + self.xy * y + self.xz * z, self.yx * x + self.yy * y + self.yz * z,
           self.zx * x + self.zy * y + self.zz * z
end

-- Bring a displayed point back into the bind pose.
function Frame:rest(x, y, z)
    x, y, z = self:back(x - self.px, y - self.py, z - self.pz)
    return self.bx + x, self.by + y, self.bz + z
end

return Frame
