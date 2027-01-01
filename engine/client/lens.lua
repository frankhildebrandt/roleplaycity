local Collision = require("engine.world.collision")
local shader = require("engine.client.shader")
local Lens = {}
Lens.__index = Lens

function Lens.new(renderer, refresh)
    local ok, source = pcall(shader, "post.fs")
    if not ok or not renderer:effects(source, refresh) then return end
    return setmetatable({renderer = renderer}, Lens)
end

-- Autofocus of a camera that looks through someone's eyes or flies freely. Take the first surface or person ahead.
local function ahead(world, camera, avatars, id)
    local eye, at = camera.eye, camera.target
    local x, y, z = at.x - eye.x, at.y - eye.y, at.z - eye.z
    local length = math.max(0.001, math.sqrt(x*x+y*y+z*z))
    local range = 32
    local far = {x = eye.x+x*range/length, y = eye.y+y*range/length, z = eye.z+z*range/length}
    local t = world:trace(eye, far)
    for actor, avatar in pairs(avatars) do
        local motion = avatar.motion
        if motion and actor ~= id then
            local body = {x = motion.x, y = motion.ground, z = motion.z,
                          w = 0.53, d = 0.44, h = motion.eyeY + 0.16}
            t = math.min(t, Collision.trace(body, eye, far, 0))
        end
    end
    return t * range
end

-- Behind the camera owner the focus rests on their figure, whatever wall or street lies beyond.
function Lens.focus(world, camera, avatars, id)
    local own, eye = avatars[id] and avatars[id].motion, camera.eye
    if camera.inside or camera.free or not own then return math.max(0.4, ahead(world, camera, avatars, id)) end
    local x, y, z = own.x - eye.x, own.ground + own.eyeY - eye.y, own.z - eye.z
    return math.max(0.4, math.sqrt(x*x + y*y + z*z))
end

-- A camera with "optics" has a real lens: the distance it is set to and the disc of a point at infinity.
-- A jump of the camera is a cut and does not blur. At 130 metres per second it is still a drive.
function Lens:begin(scene, camera, id, now)
    local graphics, eye = scene.graphics, camera.eye
    local dt = self.last and now - self.last or 0
    local cut = not self.eye or dt <= 0 or dt > 0.15 or self.inside ~= camera.inside
        or (eye.x-self.eye.x)^2 + (eye.y-self.eye.y)^2 + (eye.z-self.eye.z)^2 > math.max(2, 130 * dt)^2
    self.last, self.eye, self.inside = now, eye, camera.inside
    local optics = camera.optics
    if optics then
        self.focus = optics.focus
        self.renderer:aperture(optics.disc)
        return self.renderer:beginEffects(0, 1, optics.focus, graphics.rays, cut and 0 or dt)
    end
    local desired = graphics.focus > 0 and Lens.focus(scene.world, camera, scene.avatars, id) or 8
    if cut or not self.focus then self.focus = desired end
    self.focus = self.focus + (desired - self.focus) * (1 - math.exp(-dt * 9))
    self.renderer:beginEffects(graphics.motion, graphics.focus, self.focus, graphics.rays, cut and 0 or dt)
end

return Lens
