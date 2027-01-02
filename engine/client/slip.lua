local Slip = {}
Slip.__index = Slip
local pace, hidden = 14, 0.2

-- Carry the view between the head and the place behind the figure instead of cutting over.
function Slip.new()
    return setmetatable({x = 0, y = 0, z = 0}, Slip)
end

-- Start with the distance to where the view stood in the last frame, so that it only has to fade.
function Slip:begin(head, eye)
    local last = self.last
    self.x, self.y, self.z = head.x + last.x - eye.x, head.y + last.y - eye.y, head.z + last.z - eye.z
end

-- Shift the eye and its target by what is left of the way, but not past a wall. Returns whether the view is still too
-- close to the head to show the figure.
function Slip:apply(world, head, eye, target, crossed, dt, margin)
    if not self.last or not dt then self.x, self.y, self.z = 0, 0, 0
    elseif crossed then self:begin(head, eye) end
    local decay = math.exp(-pace * (dt or 0))
    local x, y, z = self.x * decay, self.y * decay, self.z * decay
    local left = math.sqrt(x * x + y * y + z * z)
    if left < 0.001 then x, y, z = 0, 0, 0 end
    self.x, self.y, self.z = x, y, z
    if left >= 0.001 then
        local way = {x = eye.x + x, y = eye.y + y, z = eye.z + z}
        local free = world:trace(head, way, margin)
        x, y, z = head.x + (way.x - head.x) * free - eye.x, head.y + (way.y - head.y) * free - eye.y,
            head.z + (way.z - head.z) * free - eye.z
        eye.x, eye.y, eye.z = eye.x + x, eye.y + y, eye.z + z
        target.x, target.y, target.z = target.x + x, target.y + y, target.z + z
    end
    self.last = {x = eye.x - head.x, y = eye.y - head.y, z = eye.z - head.z}
    return left > hidden
end

return Slip
