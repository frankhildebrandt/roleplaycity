local Camera = {}
Camera.__index = Camera

function Camera.new()
    return setmetatable({yaw = 0, pitch = 0.115, zoom = 3.45, first = false}, Camera)
end

function Camera:look(turn, tilt, zoom)
    self.yaw = (self.yaw + turn) % (2 * math.pi)
    self.pitch = math.max(-0.4, math.min(0.72, self.pitch + tilt))
    self.zoom = math.max(1.7, math.min(5.5, self.zoom - zoom * 0.35))
end

function Camera:place(world, player)
    local dx, dz = math.sin(self.yaw), -math.cos(self.yaw)
    local target = {x = player.x, y = 1.42, z = player.z}
    local distance = self.zoom * math.cos(self.pitch)
    local eye = {x = player.x - dx * distance, z = player.z - dz * distance,
                 y = target.y + self.zoom * math.sin(self.pitch)}
    local fraction = world:trace(target, eye, 0.19)
    self.inside = self.first or fraction * self.zoom < 0.96
    if self.inside then
        eye = {x = player.x, y = 1.64, z = player.z}
        target = {x = eye.x + dx, y = eye.y - math.tan(self.pitch), z = eye.z + dz}
    else
        fraction = math.min(fraction, 1.95 / math.max(0.01, eye.y - target.y))
        eye.x = target.x + (eye.x - target.x) * fraction
        eye.y = target.y + (eye.y - target.y) * fraction
        eye.z = target.z + (eye.z - target.z) * fraction
    end
    self.eye, self.target = eye, target
end

return Camera
