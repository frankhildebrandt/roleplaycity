local Optics = require("games.linden.photos.optics")
local Water = require("games.linden.island.water")
local Camera = {}
Camera.__index = Camera
local max, min, sin, cos, sqrt = math.max, math.min, math.sin, math.cos, math.sqrt
local pitchLimit, radius = math.rad(89.5), 10

local function clamp(value, lo, hi)
    return max(lo, min(hi, value))
end

local function axis(positive, negative)
    return (input.down(positive) and 1 or 0) - (input.down(negative) and 1 or 0)
end

-- Start at the actual lens, including the position chosen by a wall or a vehicle.
function Camera.new(source, fov)
    local eye, at = source.eye, source.target
    local x, y, z = at.x-eye.x, at.y-eye.y, at.z-eye.z
    return setmetatable({
        eye = {x=eye.x, y=eye.y, z=eye.z}, target = {x=at.x, y=at.y, z=at.z},
        yaw = math.atan2(x, -z), pitch = math.atan2(-y, sqrt(x*x+z*z)), roll = 0,
        fov = fov, inside = source.inside, floor = source.floor, free = true,
    }, Camera)
end

-- Keep the direction independent of the distance to the subject.
function Camera:aim()
    local eye, yaw, pitch = self.eye, self.yaw, self.pitch
    self.target = {x=eye.x + sin(yaw)*cos(pitch), y=eye.y - sin(pitch), z=eye.z - cos(yaw)*cos(pitch)}
end

-- Every step of the wheel changes the focal length by the same factor. A busy wheel belongs to something else.
function Camera:control(source, dt, busy)
    dt = min(dt, 0.1)
    local fine = input.down(string.byte("C"))
    local drag = source:drag()
    local dx, dy = input.delta()
    local step = (fine and 0.22 or 1) * min(1.3, self.fov/58)
    local sensitivity = drag and (source.sensitivity or 0.004) or 0
    self.yaw = (self.yaw + step * (dx*sensitivity + axis(key.right,key.left)*dt*1.65)) % (2*math.pi)
    local tilt = dy*sensitivity*(source.inverted and -1 or 1) + axis(key.down,key.up)*dt*1.2
    self.pitch = clamp(self.pitch + tilt*step, -pitchLimit, pitchLimit)
    local bank = axis(string.byte("E"), string.byte("Q"))
    self.roll = self.roll + math.rad(fine and 8 or 48)*bank*dt
    if input.pressed(string.byte("X")) then self.roll = 0 end
    if math.abs(self.roll) > math.pi then self.roll = (self.roll+math.pi) % (2*math.pi)-math.pi end
    local turned = busy and 0 or input.wheel()
    if turned ~= 0 then
        local share = Optics.crop(window.size())
        local focal = Optics.focal(self.fov, share) * (fine and 1.01 or 1.07)^turned
        self.fov = Optics.fov(clamp(focal, 10, 200), share)
    end

    local forward = axis(string.byte("W"),string.byte("S"))
    local right = axis(string.byte("D"),string.byte("A"))
    local raise = axis(key.space,key.ctrl)
    local speed = fine and 0.45 or input.down(key.shift) and 18 or 3.5
    local stride = speed*dt / max(1, sqrt(forward*forward+right*right+raise*raise))
    local x, z = sin(self.yaw), -cos(self.yaw)
    self.move = {x=(x*cos(self.pitch)*forward-z*right)*stride,
                 y=(raise-sin(self.pitch)*forward)*stride,
                 z=(z*cos(self.pitch)*forward+x*right)*stride}
end

local function constrain(world, origin, point, padding, limit)
    local x, y, z = point.x-origin.x, point.y-origin.y, point.z-origin.z
    local distance = sqrt(x*x + y*y + z*z)
    if distance < 1e-6 then return end
    if limit and distance > limit then
        local factor = limit/distance
        x, y, z, distance = x*factor, y*factor, z*factor, limit
        point.x, point.y, point.z = origin.x+x, origin.y+y, origin.z+z
    end
    local t = world:trace(origin, point, padding)
    if t < 1 then t = max(0, t-0.002/distance) end
    point.x, point.y, point.z = origin.x+x*t, origin.y+y*t, origin.z+z*t
end

-- Keep even the corners of the 12 cm near plane in front of a wall at full tilt or zoom.
local function clearance(fov, aspect)
    local span = math.tan(math.rad(fov)*0.5)
    return max(0.16, 0.12*sqrt(1 + span*span*(1 + max(aspect or 0, 16/9)^2)))
end

-- Check the path and the sight line separately. A rising floor cannot lift the lens through a ceiling.
function Camera:place(world, player, unrestricted, motion, aspect)
    local start, delta = self.eye, self.move
    self.move = nil
    local point = {x=start.x, y=start.y, z=start.z}
    if delta then
        point.x, point.y, point.z = point.x+delta.x, point.y+delta.y, point.z+delta.z
    end
    local floor = motion and motion.ground or player.ground or world:height(player.x,player.z)
    local head = {x=player.x, y=floor+(motion and motion.eyeY or 1.55), z=player.z}
    if not unrestricted then
        local padding = clearance(self.fov, aspect)
        local ground = world:height(point.x,point.z)
        if world.terrain and world.terrain.bed then ground = world.terrain.bed(point.x,point.z,ground) end
        point.y = max(point.y, ground+padding)
        constrain(world, start, point, padding)
        constrain(world, head, point, padding, radius)
    end
    self.inside = (point.x-head.x)^2 + (point.z-head.z)^2 < 0.32^2 and math.abs(point.y-head.y)<0.6
    self.eye, self.floor = point, world:height(point.x,point.z)
    local depth = Water.level(point.x, point.z) - point.y
    self.submerged = depth > 0 and depth or nil
    self.sight = self.submerged and -max(4, (player.state and player.state.tank and 23 or 10)-depth*0.25) or nil
    self:aim()
end

return Camera
