local Glide = require("engine.client.glide")
local Camera = {}
Camera.__index = Camera
-- Below the first distance the view moves into the head. Close behind a person it rises by up to "over" to see past the hair.
local near, clear, over = 0.42, 0.65, 0.42

function Camera.new()
    return setmetatable({yaw = 0, pitch = 0.115, zoom = 3.45, first = false, height = 1.64}, Camera)
end

-- A blur and a refocus can share one frame. Drop its delta before looking around.
function Camera:drag()
    if self.captured and input.captured and not input.captured() then
        self.captured, self.skipDelta = false, true
    end
    local drag = (self.captured or input.mouse(1)) and not self.skipDelta
    self.skipDelta = nil
    return drag
end

-- Retry rejected grabs and ignore the first delta after an OS warp.
function Camera:capture(playing)
    local enabled = playing and self.locked or false
    if enabled == (self.captured or false) then return end
    if input.capture(enabled) ~= false then self.captured = enabled end
    self.skipDelta = true
end

function Camera:look(turn, tilt, zoom)
    self.yaw = (self.yaw + turn) % (2 * math.pi)
    self.pitch = math.max(-0.4, math.min(0.72, self.pitch + tilt))
    self.zoom = math.max(2, math.min(5.5, self.zoom - zoom * 0.35))
end

-- Use the same orbit and zoom when a modal view owns the other actions.
function Camera:orbit(dt)
    local drag, speed = self:drag(), self.sensitivity or 0.004
    local dx, dy = input.delta()
    local function axis(positive, negative)
        return (input.down(positive) and 1 or 0) - (input.down(negative) and 1 or 0)
    end
    self:look(axis(key.right, key.left) * dt * 2.2 + (drag and dx * speed or 0),
              axis(key.down, key.up) * dt * 1.2 + (drag and dy * speed * (self.inverted and -1 or 1) or 0),
              input.wheel())
end

-- Move the view aside as far as the next wall.
local function aside(world, target, x, z)
    local spot = {x = target.x + x, y = target.y, z = target.z + z}
    local free = world:trace(target, spot, 0.19)
    target.x, target.z = target.x + x * free, target.z + z * free
end

-- Lift the view up to the next ceiling without tilting it.
local function raise(world, eye, target, height)
    local lift = height * world:trace(eye, {x = eye.x, y = eye.y + height, z = eye.z}, 0.19)
    eye.y, target.y = eye.y + lift, target.y + lift
end

-- Return the share of a climb or descent that stays between both heights.
local function within(rise, low, high)
    if rise < low then return low / rise end
    return rise > high and high / rise or 1
end

-- Pull the eye towards its target until only this share of their distance is left.
local function toward(eye, target, share)
    eye.x = target.x + (eye.x - target.x) * share
    eye.y = target.y + (eye.y - target.y) * share
    eye.z = target.z + (eye.z - target.z) * share
end

-- Return the distance below which the view stays in the head. Leaving takes some room to spare,
-- but never more than the chosen zoom allows.
function Camera:threshold(full)
    if not self.inside or self.glide.cut then return near end
    return math.min(clear, (near + math.max(near, full)) / 2)
end

function Camera:place(world, player)
    local dx, dz = math.sin(self.yaw), -math.cos(self.yaw)
    local ground = player.ground or world:height(player.x, player.z)
    self.floor = ground
    self.glide = self.glide or Glide.new()
    self.glide:advance(clock.now(), player.x, player.z, ground, self.car or player.orbit)
    ground = self.glide.height
    local target = {x = player.x, y = ground + math.max(1.3, self.height - 0.22), z = player.z}
    if self.side and not self.first then aside(world, target, math.cos(self.yaw) * self.side, math.sin(self.yaw) * self.side) end
    local zoom = self.car and self.zoom + (self.extra or 2.8) or self.zoom
    local distance = zoom * math.cos(self.pitch)
    local eye = {x = target.x - dx * distance, z = target.z - dz * distance,
                 y = target.y + zoom * math.sin(self.pitch)}
    if player.orbit then player:orbit(world, target, eye) end
    local reach = within(eye.y - target.y, -1.12, self.rise or 1.95)
    toward(eye, target, reach)
    local free = self.glide:reach(world:trace(target, eye, 0.19))
    self.inside = self.first or free * reach * zoom < self:threshold(reach * zoom)
    if self.inside then
        eye = {x = player.x, y = ground + self.height, z = player.z}
        target = {x = eye.x + dx, y = eye.y - math.tan(self.pitch), z = eye.z + dz}
    else
        toward(eye, target, free)
        if free < 1 and not self.car and not player.orbit then raise(world, eye, target, over * (1 - free)) end
    end
    self.eye, self.target = eye, target
end

return Camera
