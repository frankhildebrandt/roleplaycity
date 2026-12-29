local Camera = {}
Camera.__index = Camera
local zoom = {1, 1.5, 2}
local reach = 0.73

function Camera.new(photos)
    return setmetatable({photos = photos, preview = overlay.Photo.new(), level = 1, turn = 0, tilt = 0}, Camera)
end

function Camera:flip()
    self.selfie, self.level, self.turn, self.tilt = not self.selfie, 1, 0, 0
end

function Camera:zoom()
    return zoom[self.level]
end

local function axis(positive, negative)
    return (input.down(positive) and 1 or 0) - (input.down(negative) and 1 or 0)
end

function Camera:control(dt)
    local x, y = 0, 0
    if input.mouse(1) then x, y = input.delta() end
    local speed = (self.sensitivity or 0.004) / self:zoom()
    local turn = axis(key.right, key.left) * dt * 1.5 + x * speed
    local tilt = axis(key.down, key.up) * dt + (self.inverted and -y or y) * speed
    local limit = self.selfie and 0.42 or 0.85
    self.turn = self.turn + turn
    if self.selfie then self.turn = math.max(-0.92, math.min(0.92, self.turn)) end
    self.tilt = math.max(-limit, math.min(limit, self.tilt + tilt))
    local wheel = input.wheel()
    if wheel ~= 0 then self.level = math.min(#zoom, math.max(1, self.level + (wheel > 0 and 1 or -1))) end
    if input.pressed(key.enter) then self.trigger = true end
end

-- Keep the lens at arm's length and stop it at walls.
local function selfie(self, world, motion, eye)
    local yaw, pitch = math.pi - motion.yaw + self.turn, 0.11 + self.tilt
    local dx, dz = math.sin(yaw) * math.cos(pitch), -math.cos(yaw) * math.cos(pitch)
    local target = {x = eye.x, y = eye.y - 0.08, z = eye.z}
    local lens = {x = target.x - dx * reach, y = target.y + math.sin(pitch) * reach, z = target.z - dz * reach}
    local distance = world:trace(target, lens, 0.14) * reach
    if distance < 0.49 then return end
    lens.x, lens.z = target.x - dx * distance, target.z - dz * distance
    lens.y = target.y + math.sin(pitch) * distance
    return {eye = lens, target = target, yaw = yaw, floor = motion.ground, inside = false}
end

-- Derive a separate camera so opening and closing the phone never changes the player's view.
function Camera:place(world, camera, avatar)
    local motion = avatar.motion
    self.stamp = world.environment and world.environment.stamp
    self.sensitivity, self.inverted = camera.sensitivity, camera.inverted
    local eye = {x = motion.eyeX or motion.x, y = motion.ground + motion.eyeY, z = motion.eyeZ or motion.z}
    self.blocked = false
    if self.selfie then
        local view = selfie(self, world, motion, eye)
        self.blocked = not view
        return view
    end
    local yaw = camera.yaw + self.turn
    local pitch = math.max(-1.2, math.min(1.2, camera.pitch + self.tilt))
    local target = {x = eye.x + math.sin(yaw), y = eye.y - math.tan(pitch), z = eye.z - math.cos(yaw)}
    return {eye = eye, target = target, yaw = yaw, floor = motion.ground, inside = true}
end

function Camera:expose()
    self.ready = not self.blocked and self.preview:frame(self:zoom())
    if not self.trigger then return end
    self.trigger = nil
    local photos = self.photos
    if not self.ready then return photos:notice("Kein Kamerabild") end
    if #photos.album.items >= photos.album.limit then return photos:notice("Album voll · Lösche zuerst ein Foto") end
    if not photos.album:add(self.preview:capture(), self.stamp) then return photos:notice("Foto nicht gespeichert") end
    photos.camera, photos.mode, photos.index = nil, "album", 1
    photos:notice("Privat im Album gespeichert")
end

return Camera
