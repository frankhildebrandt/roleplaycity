local clearance = require("engine.client.clearance")
local Feeler = require("engine.client.feeler")
local Glide = require("engine.client.glide")
local Slip = require("engine.client.slip")
local Camera = {}
Camera.__index = Camera
-- Below the first distance the view moves into the head. Close behind a person it rises by up to "over" to see past the hair.
local near, clear, over = 0.42, 0.65, 0.42
-- Room between the lens and a wall, the most a figure at a wall can offer, and how much may get lost to rounding.
local room, widest, slack = 0.19, 0.3, 0.005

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
function Camera:aside(world, target, margin)
    local x, z = math.cos(self.yaw) * self.side, math.sin(self.yaw) * self.side
    local spot = {x = target.x + x, y = target.y, z = target.z + z}
    local free = self.glide:reach("side", world:trace(target, spot, margin + slack))
    target.x, target.z = target.x + x * free, target.z + z * free
end

-- Lift the view up to the next ceiling without tilting it.
function Camera:raise(world, eye, target, height, margin)
    local free = world:trace(eye, {x = eye.x, y = eye.y + height, z = eye.z}, margin - slack)
    local lift = height * self.glide:reach("lift", free)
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

-- Keep the corners of the picture out of the walls for a wide field of view as well.
function Camera:fit(fov, aspect)
    self.margin = math.max(room, math.min(widest, clearance(fov, aspect)))
end

-- Return the distance below which the view stays in the head. Leaving takes some room to spare,
-- but never more than the chosen zoom allows.
function Camera:threshold(full)
    if not self.within or self.glide.cut then return near end
    return math.min(clear, (near + math.max(near, full)) / 2)
end

-- Return the free share of the way to the eye. On foot the view also comes closer early for obstacles beside that way,
-- measured from the figure itself, so that a raised weapon does not shorten it.
function Camera:unobstructed(world, target, eye, margin, player, direct)
    local free = world:trace(target, eye, margin)
    if not direct then
        local body = {x = player.x, y = target.y, z = player.z}
        local behind = {x = eye.x + body.x - target.x, y = eye.y, z = eye.z + body.z - target.z}
        free = math.min(free, math.max(clear / self.zoom, Feeler.reach(world, body, behind, margin)))
    end
    return self.glide:reach("free", free)
end

function Camera:place(world, player)
    local margin, direct = self.margin or room, self.car or player.orbit
    local dx, dz = math.sin(self.yaw), -math.cos(self.yaw)
    local ground = player.ground or world:height(player.x, player.z)
    self.floor = ground
    self.glide, self.slip = self.glide or Glide.new(), self.slip or Slip.new()
    self.glide:advance(clock.now(), player.x, player.z, ground, direct, self.flying)
    ground = self.glide.height
    local target = {x = player.x, y = ground + math.max(1.3, self.height - 0.22), z = player.z}
    if self.side and not self.first then self:aside(world, target, margin) end
    local zoom = self.car and self.zoom + (self.extra or 2.8) or self.zoom
    local distance = zoom * math.cos(self.pitch)
    local eye = {x = target.x - dx * distance, z = target.z - dz * distance,
                 y = target.y + zoom * math.sin(self.pitch)}
    if player.orbit then player:orbit(world, target, eye) end
    local reach = within(eye.y - target.y, -1.12, self.rise or 1.95)
    toward(eye, target, reach)
    local free = self:unobstructed(world, target, eye, margin, player, direct)
    local inside = self.first or free * reach * zoom < self:threshold(reach * zoom)
    local head = {x = player.x, y = ground + self.height, z = player.z}
    if inside then
        eye = {x = head.x, y = head.y, z = head.z}
        target = {x = eye.x + dx, y = eye.y - math.tan(self.pitch), z = eye.z + dz}
    else
        toward(eye, target, free)
        if free < 1 and not direct then self:raise(world, eye, target, over * (1 - free), margin) end
    end
    local still = self.first or self.side or direct or self.glide.cut
    local close = self.slip:apply(world, head, eye, target, inside ~= self.within, not still and self.glide.dt, margin)
    self.within, self.inside = inside, inside or close
    self.eye, self.target = eye, target
end

return Camera
